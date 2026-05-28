from django.core.management.base import BaseCommand
from gym.models import User, MemberProfile, TrainerProfile, MembershipPlan, Subscription, Payment, GymClass, Booking, PayrollReport
from datetime import date, timedelta
from django.utils import timezone

class Command(BaseCommand):
    help = 'Seed database with initial dummy data'

    def handle(self, *args, **kwargs):
        User.objects.all().delete()
        MembershipPlan.objects.all().delete()
        
        manager = User.objects.create_user(email='manager@gym.com', password='password123', name='Gym Manager', role='manager')
        
        trainer1_user = User.objects.create_user(email='trainer1@gym.com', password='password123', name='John Smith', role='trainer')
        trainer2_user = User.objects.create_user(email='trainer2@gym.com', password='password123', name='Sarah Connor', role='trainer')
        
        t1 = TrainerProfile.objects.create(user=trainer1_user, specialization='Yoga & Pilates')
        t2 = TrainerProfile.objects.create(user=trainer2_user, specialization='HIIT & Strength')

        members = []
        for i in range(1, 4):
            user = User.objects.create_user(email=f'member{i}@gym.com', password='password123', name=f'Member {i}', role='member')
            profile = MemberProfile.objects.create(user=user, contact=f'123456789{i}', date_of_birth=date(1990+i, 1, 1))
            members.append(profile)

        plan1 = MembershipPlan.objects.create(plan_name='Basic', description='Standard access', price=30.00, duration=30)
        plan2 = MembershipPlan.objects.create(plan_name='Gold', description='Full access', price=50.00, duration=30)
        plan3 = MembershipPlan.objects.create(plan_name='Platinum', description='VIP access', price=80.00, duration=30)

        for i, member in enumerate(members):
            plan = plan1 if i == 0 else (plan2 if i == 1 else plan3)
            sub = Subscription.objects.create(
                member=member, plan=plan, start_date=date.today(), end_date=date.today() + timedelta(days=plan.duration), status='Active'
            )
            Payment.objects.create(subscription=sub, amount=plan.price, payment_status='Completed')

        c1 = GymClass.objects.create(trainer=t1, class_name='Yoga Basics', description='Beginner yoga.', schedule_date=date.today() + timedelta(days=1), start_time='09:00:00', end_time='10:00:00', capacity=20, location='Room A')
        c2 = GymClass.objects.create(trainer=t2, class_name='HIIT Training', description='High intensity.', schedule_date=date.today() + timedelta(days=1), start_time='18:00:00', end_time='19:00:00', capacity=15, location='Room B')
        c3 = GymClass.objects.create(trainer=t1, class_name='Pilates', description='Core strength.', schedule_date=date.today() + timedelta(days=2), start_time='10:00:00', end_time='11:00:00', capacity=20, location='Room A')
        c4 = GymClass.objects.create(trainer=t2, class_name='Weight Lifting', description='Strength building.', schedule_date=date.today() + timedelta(days=2), start_time='19:00:00', end_time='20:00:00', capacity=10, location='Gym Floor')
        c5 = GymClass.objects.create(trainer=t1, class_name='Advanced Yoga', description='Advanced poses.', schedule_date=date.today() + timedelta(days=3), start_time='08:00:00', end_time='09:30:00', capacity=15, location='Room A')

        Booking.objects.create(member=members[0], gym_class=c1)
        Booking.objects.create(member=members[0], gym_class=c2)
        Booking.objects.create(member=members[1], gym_class=c1)

        PayrollReport.objects.create(trainer=t1, report_month='2023-10', total_hours=45.5, total_pay=1365.00, notes='Paid on time.')

        self.stdout.write(self.style.SUCCESS('Successfully seeded database.'))