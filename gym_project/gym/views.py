import logging
from functools import wraps
from django.shortcuts import render, redirect, get_object_or_404
from django.contrib.auth import login, logout
from django.contrib.auth.decorators import login_required, user_passes_test
from django.contrib import messages
from django.db import transaction
from django.db.models import Sum, Count
from datetime import date
from .forms import CustomUserCreationForm, CustomAuthenticationForm, SubscriptionUpdateForm
from .models import User, MemberProfile, GymClass, Booking, Subscription, MembershipPlan, Payment, PayrollReport
from .tasks import generate_payroll_reports_task
from datetime import timedelta
from .forms import GymClassForm

logger = logging.getLogger(__name__)

def is_manager(user):
    return user.is_authenticated and user.role == 'manager'

def is_member(user):
    return user.is_authenticated and user.role == 'member'

def manager_required(view_func):
    """
    Decorator for manager-only views.
    - Unauthenticated users are redirected to login.
    - Authenticated non-managers (e.g. regular members) see a 403 error page.
    """
    @wraps(view_func)
    @login_required
    def _wrapped(request, *args, **kwargs):
        if request.user.role != 'manager':
            return render(request, 'errors/permission_denied.html', {
                'error_message': 'Regular members cannot access Manager pages',
            }, status=403)
        return view_func(request, *args, **kwargs)
    return _wrapped

def register_view(request):
    if request.method == 'POST':
        form = CustomUserCreationForm(request.POST)
        if form.is_valid():
            user = form.save(commit=False)
            user.role = 'member'
            user.save()
            MemberProfile.objects.create(user=user)
            login(request, user)
            logger.info(f"New user registered: {user.email}")
            return redirect('dashboard_redirect')
    else:
        form = CustomUserCreationForm()
    return render(request, 'auth/register.html', {'form': form})

def login_view(request):
    if request.method == 'POST':
        form = CustomAuthenticationForm(request, data=request.POST)
        if form.is_valid():
            user = form.get_user()
            login(request, user)
            logger.info(f"User logged in: {user.email}")
            return redirect('dashboard_redirect')
    else:
        form = CustomAuthenticationForm()
    return render(request, 'auth/login.html', {'form': form})

@login_required
def logout_view(request):
    logger.info(f"User logged out: {request.user.email}")
    logout(request)
    return redirect('login')

@login_required
def dashboard_redirect(request):
    if request.user.role == 'manager':
        return redirect('manager_dashboard')
    elif request.user.role == 'member':
        return redirect('member_dashboard')
    return redirect('login')

@login_required
@user_passes_test(is_member)
def member_dashboard(request):
    profile = request.user.member_profile
    upcoming_classes = Booking.objects.filter(member=profile, gym_class__schedule_date__gte=date.today(), booking_status='Confirmed').order_by('gym_class__schedule_date')[:5]
    subscription = Subscription.objects.filter(member=profile).order_by('-start_date').first()
    return render(request, 'member/dashboard.html', {'upcoming_classes': upcoming_classes, 'subscription': subscription})

@login_required
@user_passes_test(is_member)
def book_class_list(request):
    classes = GymClass.objects.filter(
        is_active=True, 
        schedule_date__gte=date.today()
    ).annotate(
        booked_count=Count('booking')
    ).order_by('schedule_date')
    
    return render(request, 'member/book_class.html', {'classes': classes})

@login_required
@user_passes_test(is_member)
def book_class_action(request, class_id):
    profile = request.user.member_profile
    with transaction.atomic():
        gym_class = get_object_or_404(GymClass.objects.select_for_update(), pk=class_id)
        existing_booking = Booking.objects.filter(member=profile, gym_class=gym_class, booking_status='Confirmed').exists()
        if existing_booking:
            messages.error(request, 'You are already booked for this class.')
            return redirect('book_class_list')
        
        current_bookings = Booking.objects.filter(gym_class=gym_class, booking_status='Confirmed').count()
        if current_bookings >= gym_class.capacity:
            messages.error(request, 'Class is fully booked.')
            return redirect('book_class_list')
        
        Booking.objects.create(member=profile, gym_class=gym_class)
        logger.info(f"Booking created: User {request.user.email} for Class {gym_class.class_name}")
        messages.success(request, 'Class booked successfully.')
        
    return redirect('my_bookings')

@login_required
@user_passes_test(is_member)
def my_bookings(request):
    profile = request.user.member_profile
    bookings = Booking.objects.filter(member=profile).order_by('-booking_date')
    return render(request, 'member/my_bookings.html', {'bookings': bookings})

@login_required
@user_passes_test(is_member)
def cancel_booking(request, booking_id):
    profile = request.user.member_profile
    booking = get_object_or_404(Booking, pk=booking_id, member=profile)
    booking.booking_status = 'Cancelled'
    booking.save()
    logger.info(f"Booking cancelled: User {request.user.email} for Booking {booking_id}")
    messages.success(request, 'Booking cancelled successfully.')
    return redirect('my_bookings')

@login_required
@user_passes_test(is_member)
def member_subscription(request):
    profile = request.user.member_profile
    subscriptions = Subscription.objects.filter(member=profile).order_by('-start_date')
    plans = MembershipPlan.objects.filter(is_active=True)
    return render(request, 'member/subscription.html', {'subscriptions': subscriptions, 'plans': plans})

@login_required
@user_passes_test(is_member)
def member_profile(request):
    return render(request, 'member/profile.html', {'user': request.user})

@manager_required
def manager_dashboard(request):
    total_members = MemberProfile.objects.count()
    active_subscriptions = Subscription.objects.filter(status='Active').count()
    total_classes = GymClass.objects.count()
    revenue = Payment.objects.filter(payment_status='Completed').aggregate(Sum('amount'))['amount__sum'] or 0
    return render(request, 'manager/dashboard.html', {
        'total_members': total_members,
        'active_subscriptions': active_subscriptions,
        'total_classes': total_classes,
        'revenue': revenue
    })

@manager_required
def manager_members(request):
    members = MemberProfile.objects.select_related('user').all()
    member_data = []
    for member in members:
        sub = Subscription.objects.filter(member=member).order_by('-start_date').first()
        member_data.append({'member': member, 'subscription': sub})
    return render(request, 'manager/members.html', {'member_data': member_data})

@manager_required
def edit_member(request, member_id):
    if request.method == 'POST':
        member = get_object_or_404(MemberProfile, pk=member_id)
        user = member.user
        
        user.name = request.POST.get('name')
        user.save()
        
        member.contact = request.POST.get('contact')
        dob = request.POST.get('date_of_birth')
        if dob:
            member.date_of_birth = dob
        member.save()
        
        sub_status = request.POST.get('status')
        if sub_status:
            sub = Subscription.objects.filter(member=member).order_by('-start_date').first()
            if sub:
                sub.status = sub_status
                sub.save()
                
        messages.success(request, f'Member {user.name} updated successfully.')
    return redirect('manager_members')

@manager_required
def add_member(request):
    if request.method == 'POST':
        name = request.POST.get('name', '').strip()
        email = request.POST.get('email', '').strip()
        password = request.POST.get('password', '')
        contact = request.POST.get('contact', '').strip()
        dob = request.POST.get('date_of_birth', '')

        if not name or not email or not password:
            messages.error(request, 'Name, email, and password are required.')
            return redirect('manager_members')

        if User.objects.filter(email=email).exists():
            messages.error(request, f'A user with email {email} already exists.')
            return redirect('manager_members')

        with transaction.atomic():
            user = User.objects.create_user(email=email, password=password, name=name, role='member')
            profile = MemberProfile.objects.create(user=user)
            if contact:
                profile.contact = contact
            if dob:
                profile.date_of_birth = dob
            profile.save()

        logger.info(f"Manager added new member: {email}")
        messages.success(request, f'Member {name} added successfully.')
    return redirect('manager_members')

@manager_required
def delete_member(request, member_id):
    member = get_object_or_404(MemberProfile, pk=member_id)
    user = member.user
    user.delete()
    logger.info(f"Member deleted by manager: {user.email}")
    messages.success(request, 'Member deleted successfully.')
    return redirect('manager_members')

@manager_required
def manager_reports(request):
    if request.method == 'POST' and 'generate_payroll' in request.POST:
        generate_payroll_reports_task.delay()
        messages.success(request, 'Payroll generation started in background.')
        return redirect('manager_reports')

    payrolls = PayrollReport.objects.all().order_by('-date')
    return render(request, 'manager/reports.html', {'payrolls': payrolls})

@manager_required
def manager_payroll(request):
    if request.method == 'POST' and 'generate_payroll' in request.POST:
        generate_payroll_reports_task.delay()
        logger.info("Payroll generation task dispatched to Celery.")
        messages.success(request, 'Payroll generation started in the background. Check the Celery terminal for progress.')
        return redirect('manager_payroll')

    payrolls = PayrollReport.objects.all().order_by('-date')
    return render(request, 'manager/payroll.html', {'payrolls': payrolls})


@login_required
@user_passes_test(is_member)
def purchase_subscription(request, plan_id):
    profile = request.user.member_profile
    plan = get_object_or_404(MembershipPlan, pk=plan_id)
    today = date.today()
    
    active_sub = Subscription.objects.filter(member=profile, status='Active').exists()
    if active_sub:
        messages.error(request, "You already have an active subscription. You cannot buy another until it expires.")
        return redirect('member_subscription')
        
    already_started_this_month = Subscription.objects.filter(
        member=profile, 
        start_date__month=today.month, 
        start_date__year=today.year
    ).exists()
    
    if already_started_this_month:
        messages.error(request, "Limit Reached: You are only allowed one subscription purchase per month.")
        return redirect('member_subscription')
    
    with transaction.atomic():
        end_date = today + timedelta(days=plan.duration)
        
        sub = Subscription.objects.create(
            member=profile,
            plan=plan,
            start_date=today,
            end_date=end_date,
            status='Active'
        )
        
        Payment.objects.create(
            subscription=sub,
            amount=plan.price,
            payment_status='Completed'
        )
        
        messages.success(request, f"Welcome to the team! You are now on the {plan.plan_name} plan.")
        
    return redirect('member_subscription')

@manager_required
def manager_classes(request):
    classes = GymClass.objects.all().order_by('-schedule_date', 'start_time')
    return render(request, 'manager/classes.html', {'classes': classes})

@manager_required
def manage_class(request, class_id=None):
    if class_id:
        gym_class = get_object_or_404(GymClass, pk=class_id)
        action = "Edit"
    else:
        gym_class = None
        action = "Add"

    if request.method == 'POST':
        form = GymClassForm(request.POST, instance=gym_class)
        if form.is_valid():
            form.save()
            messages.success(request, f"Class {action}ed successfully.")
            return redirect('manager_classes')
    else:
        form = GymClassForm(instance=gym_class)

    return render(request, 'manager/class_form.html', {'form': form, 'action': action})