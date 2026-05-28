# Gym Management System — Academic Report

**Course Project: Database-Driven Web Application Development**
**Technology Stack: Django · MySQL · Celery · Redis**

---

## 1. Implementation Overview

### 1.1 Summary of the Completed Application

The Gym Management System is a fully functional, database-driven web application built using the Django web framework. The system provides a centralised platform for managing gym operations, including member registration, class scheduling, subscription management, class booking, and automated payroll generation. All data is persisted in a MySQL relational database, with background task processing handled by Celery and Redis.

The application is structured around a single Django app named `gym`, with configuration housed in the `config` package. The project follows Django's Model-View-Template (MVT) architectural pattern, separating data logic (models), business logic (views), and presentation (HTML templates).

### 1.2 Architecture Overview

The system employs a four-tier architecture:

| Layer | Technology | Purpose |
|---|---|---|
| Web Framework | Django 5.x | Routing, views, ORM, authentication |
| Database | MySQL 8.x | Relational data persistence |
| Message Broker | Redis | Task queue broker for Celery |
| Task Worker | Celery 5.x | Asynchronous background processing |

All sensitive configuration (database credentials, secret key) is loaded from a `.env` file using `python-dotenv`, keeping credentials out of the source code.

### 1.3 User Roles

The application implements a Role-Based Access Control (RBAC) system with two active user roles:

- **Manager**: Has full administrative access. Can add, edit, and delete members; manage gym classes; view system reports; and trigger payroll generation.
- **Member**: Has self-service access. Can register an account, book gym classes, manage subscriptions, and view personal booking history.

The custom `User` model (extending Django's `AbstractUser`) defines a `role` field with three possible choices: `member`, `manager`, and `trainer`. The `trainer` value is present in the data model but is not yet exposed through a dedicated frontend interface.

### 1.4 Deviations from Original Design

Two notable deviations from the original system design were implemented during development:

1. **Receptionist Role Removed**: The original design included a Receptionist role for front-desk operations. This role was removed from the final implementation to streamline the user hierarchy. All operational tasks are handled exclusively by Managers and Members.

2. **Trainer Availability Validation Disabled**: The `GymClass` model contains a `clean()` method that was designed to validate trainer availability against the `TrainerAvailability` table before allowing a class to be scheduled. This validation logic has been commented out in `models.py` (lines 111–123) to allow flexible class scheduling without requiring prior availability entries. The `TrainerAvailability` model remains in the database schema for potential future activation.

---

## 2. Environment Setup

### 2.1 Prerequisites

The following software must be installed before running the application. Package versions are sourced directly from `requirements.txt` and `config/settings.py`.

| Software | Version | Purpose |
|---|---|---|
| Python | 3.10 or higher | Runtime environment |
| Django | ≥ 5.0.0 | Web framework |
| MySQL | 8.0 or higher | Relational database server |
| Redis | 5.x or higher | Message broker for Celery task queue |
| Celery | ≥ 5.3.6 | Asynchronous task worker |
| mysqlclient | ≥ 2.2.0 | Python MySQL database adapter |
| python-dotenv | ≥ 1.0.1 | `.env` file loader for environment variables |
| eventlet | ≥ 0.35.2 | Concurrency library for Celery on Windows/Mac |
| redis (Python) | ≥ 5.0.1 | Python client for Redis server |
| Visual Studio Code | Any recent version | Recommended IDE |

All Python packages are listed in `requirements.txt`:

```
Django>=5.0.0
mysqlclient>=2.2.0
celery>=5.3.6
redis>=5.0.1
python-dotenv>=1.0.1
eventlet>=0.35.2
```

---

### 2.2 Installation Steps

Follow these steps to set up the project on a local machine.

**Step 1 — Clone the repository:**
```bash
git clone [repository_url]
```

**Step 2 — Navigate into the project folder:**
```bash
cd gym_project
```

**Step 3 — Create a Python virtual environment:**
```bash
python -m venv venv
```

**Step 4 — Activate the virtual environment:**

On Windows:
```bash
venv\Scripts\activate
```

On Mac / Linux:
```bash
source venv/bin/activate
```

**Step 5 — Install all Python dependencies:**
```bash
pip install -r requirements.txt
```

**Mac / Apple Silicon (M1/M2) Note:**
If `mysqlclient` fails to install because the MySQL C headers cannot be located, run the following commands before the `pip install`:

```bash
export MYSQLCLIENT_CFLAGS="-I/usr/local/mysql/include"
export MYSQLCLIENT_LDFLAGS="-L/usr/local/mysql/lib -lmysqlclient"
pip install mysqlclient
```

Then re-run `pip install -r requirements.txt` to install the remaining packages.

---

### 2.3 Database Configuration

#### Creating the `.env` File

The project reads all sensitive credentials from a `.env` file located in the root of the project directory (the same folder as `manage.py`). Create this file manually and populate it with the following fields:

```
DB_NAME=gym_db
DB_USER=root
DB_PASSWORD=
DB_HOST=127.0.0.1
DB_PORT=3306
SECRET_KEY=your-secret-key-goes-here
```

Replace `DB_PASSWORD` with your MySQL root password (leave blank if no password is set) and `SECRET_KEY` with a long, randomly generated string.

#### DATABASES Configuration in `settings.py`

The `DATABASES` dictionary in `config/settings.py` reads from the `.env` file as follows:

```python
DATABASES = {
    'default': {
        'ENGINE': 'django.db.backends.mysql',
        'NAME': os.getenv('DB_NAME', 'gym_db'),
        'USER': os.getenv('DB_USER', 'root'),
        'PASSWORD': os.getenv('DB_PASSWORD', ''),
        'HOST': os.getenv('DB_HOST', '127.0.0.1'),
        'PORT': os.getenv('DB_PORT', '3306'),
        'OPTIONS': {
            'init_command': "SET sql_mode='STRICT_TRANS_TABLES'",
        },
    }
}
```

The `STRICT_TRANS_TABLES` SQL mode is enabled to enforce strict data validation at the database level, preventing silent truncation or insertion of invalid data.

**Note:** No `my.cnf` MySQL configuration file is required. All database connection parameters are managed exclusively through the `.env` file and `settings.py`.

#### Creating the Database and Running Migrations

Before running migrations, create the `gym_db` database in MySQL:

```sql
CREATE DATABASE gym_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
```

Then apply Django's database migrations to create all tables:

```bash
python manage.py makemigrations
python manage.py migrate
```

To create a manager account, use the Django shell or create a superuser and update the role field:

```bash
python manage.py createsuperuser
```

---

## 3. Full CRUD Operations

This section demonstrates all four CRUD operations (Create, Read, Update, Delete) as implemented for the **Member** entity. Code is copied exactly from the project source files.

---

### 3.1 Create Operation

Members can be created in two ways: via self-registration on the public registration page, or by a Manager directly adding a member through the admin interface.

#### View Function — `register_view` (Self-Registration) — `gym/views.py`

```python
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
```

When a new user submits the registration form, the role is explicitly set to `'member'` before saving. A linked `MemberProfile` record is immediately created, and the user is automatically logged in and redirected to the dashboard.

#### View Function — `add_member` (Manager Creates Member) — `gym/views.py`

```python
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
```

The `add_member` view is wrapped with the `@manager_required` decorator, ensuring only authenticated managers can access it. The operation is wrapped in `transaction.atomic()` to ensure both the `User` and `MemberProfile` records are created together or not at all.

#### HTML Template — Registration Form — `gym/templates/auth/register.html`

```html
{% extends 'base.html' %}

{% block auth_content %}
<div class="auth-container card p-4">
    <div class="text-center mb-4">
        <h3 class="fw-bold"><i class="bi bi-activity text-accent"></i> REGISTER</h3>
    </div>
    <form method="post">
        {% csrf_token %}
        {{ form.as_p }}
        <button type="submit" class="btn btn-primary w-100 fw-bold mt-3">Register</button>
    </form>
    <div class="text-center mt-3">
        <a href="{% url 'login' %}" class="text-secondary text-decoration-none">Already have an account? Login</a>
    </div>
</div>
{% endblock %}
```

#### HTML Template — Manager "Add New Member" Modal — `gym/templates/manager/members.html` (excerpt)

```html
<!-- Add New Member Modal -->
<div class="modal fade" id="addMemberModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog">
        <div class="modal-content">
            <form method="post" action="{% url 'add_member' %}">
                {% csrf_token %}
                <div class="modal-header">
                    <h5 class="modal-title">Add New Member</h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body">
                    <div class="mb-3">
                        <label class="form-label">Full Name <span class="text-danger">*</span></label>
                        <input type="text" name="name" class="form-control bg-dark text-light border-secondary" placeholder="e.g. John Doe" required>
                    </div>
                    <div class="mb-3">
                        <label class="form-label">Email Address <span class="text-danger">*</span></label>
                        <input type="email" name="email" class="form-control bg-dark text-light border-secondary" placeholder="e.g. john@example.com" required>
                    </div>
                    <div class="mb-3">
                        <label class="form-label">Password <span class="text-danger">*</span></label>
                        <input type="password" name="password" class="form-control bg-dark text-light border-secondary" placeholder="Set a password for this member" required>
                    </div>
                    <div class="mb-3">
                        <label class="form-label">Contact Number</label>
                        <input type="text" name="contact" class="form-control bg-dark text-light border-secondary" placeholder="e.g. +1 555 000 0000">
                    </div>
                    <div class="mb-3">
                        <label class="form-label">Date of Birth</label>
                        <input type="date" name="date_of_birth" class="form-control bg-dark text-light border-secondary">
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-outline-light" data-bs-dismiss="modal">Cancel</button>
                    <button type="submit" class="btn btn-success">Save Member</button>
                </div>
            </form>
        </div>
    </div>
</div>
```

> **[INSERT SCREENSHOT HERE]** — Screenshot of the registration page or the Manager "Add New Member" modal.

---

### 3.2 Read Operation

The Manager can view a full list of all members, including their subscription status, via the Members page.

#### View Function — `manager_members` — `gym/views.py`

```python
@manager_required
def manager_members(request):
    members = MemberProfile.objects.select_related('user').all()
    member_data = []
    for member in members:
        sub = Subscription.objects.filter(member=member).order_by('-start_date').first()
        member_data.append({'member': member, 'subscription': sub})
    return render(request, 'manager/members.html', {'member_data': member_data})
```

`select_related('user')` is used to perform a SQL JOIN and retrieve each member's linked `User` record in a single database query, avoiding the N+1 query problem. Each member's most recent subscription is then fetched individually and bundled into the `member_data` context list.

#### HTML Template — Members List Table — `gym/templates/manager/members.html` (table section)

```html
<div class="card border-secondary">
    <div class="card-body p-0">
        <table class="table table-dark table-hover mb-0">
            <thead>
                <tr>
                    <th>Member Name</th>
                    <th>Email</th>
                    <th>Sub Status</th>
                    <th>Join Date</th>
                    <th>Actions</th>
                </tr>
            </thead>
            <tbody>
                {% for data in member_data %}
                <tr>
                    <td class="align-middle">{{ data.member.user.name }}</td>
                    <td class="align-middle text-muted">{{ data.member.user.email }}</td>
                    <td class="align-middle">
                        {% if data.subscription.status == 'Active' %}
                            <span class="badge bg-success">Active</span>
                        {% else %}
                            <span class="badge bg-danger">{{ data.subscription.status|default:"None" }}</span>
                        {% endif %}
                    </td>
                    <td class="align-middle">{{ data.member.join_date }}</td>
                    <td class="align-middle">
                        <button type="button" class="btn btn-sm btn-primary me-2"
                            data-bs-toggle="modal"
                            data-bs-target="#editModal{{ data.member.member_id }}">
                            Edit Member
                        </button>
                        <form method="post" action="{% url 'delete_member' data.member.member_id %}"
                            class="d-inline"
                            onsubmit="return confirm('Are you sure you want to completely delete
                                {{ data.member.user.email }}? This action cannot be undone.');">
                            {% csrf_token %}
                            <button type="submit" class="btn btn-sm btn-danger">Delete</button>
                        </form>
                    </td>
                </tr>
                {% empty %}
                <tr><td colspan="5" class="text-center text-muted py-4">No members found.</td></tr>
                {% endfor %}
            </tbody>
        </table>
    </div>
</div>
```

> **[INSERT SCREENSHOT HERE]** — Screenshot of the Manager Members list page showing the member table with subscription status badges.

---

### 3.3 Update Operation

The Manager can edit a member's name, contact number, date of birth, and subscription status via an inline Bootstrap modal on the Members page.

#### View Function — `edit_member` — `gym/views.py`

```python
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
```

`get_object_or_404` is used to safely retrieve the `MemberProfile` by primary key, automatically returning an HTTP 404 response if the record does not exist. The view updates three separate model instances (`User`, `MemberProfile`, and `Subscription`) from a single form submission.

#### HTML Template — Edit Member Modal — `gym/templates/manager/members.html` (modal section)

```html
<div class="modal fade" id="editModal{{ data.member.member_id }}" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog">
        <div class="modal-content">
            <form method="post" action="{% url 'edit_member' data.member.member_id %}">
                {% csrf_token %}
                <div class="modal-header">
                    <h5 class="modal-title">Edit Member - {{ data.member.user.email }}</h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body">
                    <div class="mb-3">
                        <label>Full Name</label>
                        <input type="text" name="name" class="form-control bg-dark text-light border-secondary"
                            value="{{ data.member.user.name }}" required>
                    </div>
                    <div class="mb-3">
                        <label>Contact Number</label>
                        <input type="text" name="contact" class="form-control bg-dark text-light border-secondary"
                            value="{{ data.member.contact|default:'' }}">
                    </div>
                    <div class="mb-3">
                        <label>Date of Birth</label>
                        <input type="date" name="date_of_birth" class="form-control bg-dark text-light border-secondary"
                            value="{{ data.member.date_of_birth|date:'Y-m-d' }}">
                    </div>
                    {% if data.subscription %}
                    <div class="mb-3">
                        <label>Subscription Status</label>
                        <select name="status" class="form-select bg-dark text-light border-secondary">
                            <option value="Active" {% if data.subscription.status == 'Active' %}selected{% endif %}>Active</option>
                            <option value="Expired" {% if data.subscription.status == 'Expired' %}selected{% endif %}>Expired</option>
                            <option value="Cancelled" {% if data.subscription.status == 'Cancelled' %}selected{% endif %}>Cancelled</option>
                        </select>
                    </div>
                    {% endif %}
                    <small class="text-muted">
                        <i class="bi bi-info-circle"></i> Email and Password cannot be modified by the manager.
                    </small>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-outline-light" data-bs-dismiss="modal">Close</button>
                    <button type="submit" class="btn btn-primary">Save Changes</button>
                </div>
            </form>
        </div>
    </div>
</div>
```

> **[INSERT SCREENSHOT HERE]** — Screenshot of the Edit Member modal with fields pre-populated from the database.

---

### 3.4 Delete Operation

A Manager can permanently delete a member record from the system. Because the `User` model has a `OneToOneField` relationship with `MemberProfile` using `on_delete=models.CASCADE`, deleting the `User` object automatically cascades and removes the linked `MemberProfile`, all `Subscription` records, `Payment` records, and `Booking` records for that user.

#### View Function — `delete_member` — `gym/views.py`

```python
@manager_required
def delete_member(request, member_id):
    member = get_object_or_404(MemberProfile, pk=member_id)
    user = member.user
    user.delete()
    logger.info(f"Member deleted by manager: {user.email}")
    messages.success(request, 'Member deleted successfully.')
    return redirect('manager_members')
```

The deletion is triggered via a POST form submission on the Members page (see the Read section template). A JavaScript `confirm()` dialog prompts the manager to confirm the irreversible action before the form is submitted. Every deletion event is recorded in the application log via the `logger.info()` call for auditability.

> **[INSERT SCREENSHOT HERE]** — Screenshot of the delete confirmation dialog and the success message after deletion.

---

## 4. Enterprise Features Implementation

### 4.1 Authentication and Authorisation

#### Custom Role-Based Access Control (RBAC)

The system implements RBAC through a combination of Django's built-in authentication decorators and a custom decorator defined in `gym/views.py`.

The two role-check functions used as test conditions:

```python
def is_manager(user):
    return user.is_authenticated and user.role == 'manager'

def is_member(user):
    return user.is_authenticated and user.role == 'member'
```

The custom `@manager_required` decorator enforces manager-only access. Unlike Django's standard `@user_passes_test`, this decorator returns an explicit HTTP 403 response with a custom error template for authenticated non-managers, rather than redirecting them silently to the login page:

```python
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
```

#### Protected View Examples

**Manager-protected views** use `@manager_required`:

```python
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
```

**Member-protected views** use `@login_required` combined with `@user_passes_test(is_member)`:

```python
@login_required
@user_passes_test(is_member)
def member_dashboard(request):
    profile = request.user.member_profile
    upcoming_classes = Booking.objects.filter(
        member=profile,
        gym_class__schedule_date__gte=date.today(),
        booking_status='Confirmed'
    ).order_by('gym_class__schedule_date')[:5]
    subscription = Subscription.objects.filter(member=profile).last()
    return render(request, 'member/dashboard.html', {
        'upcoming_classes': upcoming_classes,
        'subscription': subscription
    })
```

#### Role Routing

After login, the `dashboard_redirect` view inspects the user's role and routes them to the appropriate dashboard:

```python
@login_required
def dashboard_redirect(request):
    if request.user.role == 'manager':
        return redirect('manager_dashboard')
    elif request.user.role == 'member':
        return redirect('member_dashboard')
    return redirect('login')
```

#### Logout View

```python
@login_required
def logout_view(request):
    logger.info(f"User logged out: {request.user.email}")
    logout(request)
    return redirect('login')
```

---

### 4.2 Background Tasks (Celery)

The system uses Celery with Redis as the message broker to execute time-intensive operations asynchronously, without blocking the HTTP request-response cycle.

Three background tasks are defined in `gym/tasks.py`:

#### Primary Task — `generate_payroll_reports_task`

This is the main enterprise background task. When a Manager clicks "Generate Payroll" on the Payroll page, Django does not perform any computation during the request. Instead, it dispatches the task to the Celery worker queue via `.delay()`, returns a success message to the user immediately, and the worker processes the task independently.

```python
@shared_task
def generate_payroll_reports_task():
    trainers = TrainerProfile.objects.all()
    today = timezone.now().date()
    
    current_month_str = today.strftime('%Y-%m')
    first_day = date(today.year, today.month, 1)
    last_day = date(today.year, today.month, calendar.monthrange(today.year, today.month)[1])
    
    reports_generated = 0
    
    for trainer in trainers:
        classes_taught = GymClass.objects.filter(
            trainer=trainer,
            schedule_date__gte=first_day,
            schedule_date__lte=last_day
        )

        if not classes_taught.exists():
            logger.info(f"No classes found for {trainer} in {current_month_str}, skipping.")
            continue

        total_hours = 0.0
        for g_class in classes_taught:
            start = datetime.combine(date.min, g_class.start_time)
            end = datetime.combine(date.min, g_class.end_time)

            duration_seconds = (end - start).total_seconds()
            total_hours += (duration_seconds / 3600.0)

        total_pay = float(total_hours) * float(trainer.hourly_rate)

        PayrollReport.objects.update_or_create(
            trainer=trainer,
            report_month=current_month_str,
            defaults={
                'total_hours': total_hours,
                'total_pay': total_pay,
                'notes': f'Calculated: {classes_taught.count()} classes at ${trainer.hourly_rate}/hr rate.'
            }
        )
        reports_generated += 1
        
    result = f"Calculated precise payroll for {reports_generated} trainers."
    logger.info(result)
    return result
```

**How it works:**
1. The task fetches all `TrainerProfile` records from the database.
2. For each trainer, it queries all `GymClass` records scheduled within the current calendar month.
3. For each class, it calculates the duration in hours by computing `(end_time − start_time)` in seconds and converting to hours.
4. It multiplies total hours by the trainer's `hourly_rate` to compute `total_pay`.
5. It uses `update_or_create` to either insert a new `PayrollReport` record or update the existing one for the same trainer and month — preventing duplicate reports on repeated runs.

The task is dispatched from the view with a single non-blocking call:

```python
generate_payroll_reports_task.delay()
```

#### Supporting Task — `check_expired_memberships`

```python
@shared_task
def check_expired_memberships():
    """
    Basic cleanup task: Marks subscriptions as 'Expired' if they 
    somehow bypassed the recurring billing system.
    """
    today = timezone.now().date()
    expired_subs = Subscription.objects.filter(end_date__lt=today, status='Active')
    
    count = 0
    for sub in expired_subs:
        sub.status = 'Expired'
        sub.save()
        count += 1
        
    return f"{count} subscriptions marked as expired."
```

This task acts as a safety net, scanning for subscriptions whose `end_date` has passed but whose `status` is still `'Active'`, and correcting them. It is designed to be run periodically (e.g., via a cron schedule with Celery Beat).

#### Supporting Task — `process_recurring_billing`

```python
@shared_task
def process_recurring_billing():
    """
    Enterprise feature: Automatically charges Active members on their 
    expiration date and extends their subscription. Uses transaction.atomic()
    to ensure financial data integrity.
    """
    today = timezone.now().date()
    expiring_subs = Subscription.objects.filter(end_date__lte=today, status='Active')
    
    renewed_count = 0
    with transaction.atomic():
        for sub in expiring_subs:
            Payment.objects.create(
                subscription=sub,
                amount=sub.plan.price,
                payment_status='Completed'
            )
            
            sub.start_date = today
            sub.end_date = today + timedelta(days=sub.plan.duration)
            sub.save()
            renewed_count += 1
            
    return f"Successfully processed recurring billing for {renewed_count} subscriptions."
```

This task automatically renews active subscriptions on their expiry date. It creates a new `Payment` record and extends the subscription's `end_date` by the plan's `duration`. The entire loop is wrapped in `transaction.atomic()` to guarantee that all payment and subscription updates succeed together or are rolled back entirely.

---

### 4.3 Transactions and Data Integrity

The application uses Django's `transaction.atomic()` context manager in all views where multiple related database writes must succeed or fail together, preventing partial data corruption.

#### Class Booking with Concurrency Protection — `book_class_action`

```python
@login_required
@user_passes_test(is_member)
def book_class_action(request, class_id):
    profile = request.user.member_profile
    with transaction.atomic():
        gym_class = get_object_or_404(GymClass.objects.select_for_update(), pk=class_id)
        existing_booking = Booking.objects.filter(
            member=profile, gym_class=gym_class, booking_status='Confirmed'
        ).exists()
        if existing_booking:
            messages.error(request, 'You are already booked for this class.')
            return redirect('book_class_list')
        
        current_bookings = Booking.objects.filter(
            gym_class=gym_class, booking_status='Confirmed'
        ).count()
        if current_bookings >= gym_class.capacity:
            messages.error(request, 'Class is fully booked.')
            return redirect('book_class_list')
        
        Booking.objects.create(member=profile, gym_class=gym_class)
        logger.info(f"Booking created: User {request.user.email} for Class {gym_class.class_name}")
        messages.success(request, 'Class booked successfully.')
        
    return redirect('my_bookings')
```

This view uses `select_for_update()` inside `transaction.atomic()` to place a row-level lock on the `GymClass` record for the duration of the transaction. This prevents a race condition where two members could simultaneously pass the capacity check and both successfully book the last available spot. The lock ensures that only one booking request can proceed at a time for any given class.

#### Subscription Purchase with Atomic Payment Creation — `purchase_subscription`

```python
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
```

The `transaction.atomic()` block ensures that the `Subscription` and `Payment` records are always created together. If the `Payment.objects.create()` call fails for any reason after the `Subscription` has been inserted, the entire transaction is rolled back, preventing the scenario where a member has an active subscription with no corresponding payment record. The view also enforces business rules — one active subscription at a time and one purchase per calendar month — before entering the atomic block.

#### Manager Add Member with Atomic Profile Creation — `add_member`

```python
with transaction.atomic():
    user = User.objects.create_user(email=email, password=password, name=name, role='member')
    profile = MemberProfile.objects.create(user=user)
    if contact:
        profile.contact = contact
    if dob:
        profile.date_of_birth = dob
    profile.save()
```

Creating a member requires writing to both the `User` table and the `MemberProfile` table. The atomic block ensures that a `User` record is never created without its corresponding `MemberProfile`, maintaining referential integrity in the application layer.

---

## 5. Testing and Validation

### 5.1 Unit Tests

Django's built-in test runner is used to execute automated unit tests for the application. Tests are written in `gym/tests.py` and can be run with the following command:

```bash
python manage.py test
```

> **[INSERT SCREENSHOT HERE]** — Screenshot of the terminal output after running `python manage.py test`, showing the test results (e.g., `Ran X tests in Xs. OK`).

---

### 5.2 User Acceptance Testing (UAT)

The following scenarios were validated through manual user acceptance testing:

**Scenario 1: Manager Dashboard**
Log in with a manager account and verify the dashboard displays aggregate statistics: Total Members, Active Subscriptions, Total Classes, and Monthly Revenue figures sourced from the database.

> **[INSERT SCREENSHOT HERE]** — Screenshot of the Manager Dashboard showing the four statistics cards.

---

**Scenario 2: Member Dashboard**
Log in with a member account and verify the dashboard displays the member's upcoming confirmed bookings and their current subscription status (Plan Name, Expiry Date, Status).

> **[INSERT SCREENSHOT HERE]** — Screenshot of the Member Dashboard showing upcoming classes and membership status.

---

**Scenario 3: Payroll Report Generation via Celery**
With the Celery worker running in a separate terminal, log in as a Manager, navigate to the Payroll page, and click "Generate Payroll". Verify that:
1. The Django server immediately returns a success message: *"Payroll generation started in the background."*
2. The Celery terminal window shows the task being received and completed: `Task gym.tasks.generate_payroll_reports_task succeeded`.
3. After refreshing the Payroll page, the payroll table is populated with trainer names, total hours, and calculated pay.

> **[INSERT SCREENSHOT HERE]** — Screenshot of the Payroll page after generation, showing the populated payroll table alongside the Celery terminal confirming task completion.

---

**Scenario 4: Access Control — 403 Permission Denied**
While logged in as a Member, attempt to navigate directly to a manager-only URL such as `/manager/members/`. Verify that the application returns an HTTP 403 response and displays the custom "Access Denied" error page with the message: *"Regular members cannot access Manager pages."*

> **[INSERT SCREENSHOT HERE]** — Screenshot of the 403 Access Denied page shown when a Member attempts to access a Manager URL.

---

## 6. Running the Application

The application requires four processes to run concurrently: MySQL database server, Redis message broker, Celery task worker, and the Django development server. Open a separate terminal window for each process.

---

### For Mac / Apple Silicon (M1/M2)

**Step 1 — Start MySQL Server:**
```bash
sudo /usr/local/mysql/support-files/mysql.server start
```

**Step 2 — Start Redis:**
```bash
brew services start redis
```

**Step 3 — Start the Celery Worker** (in a new terminal window, from the project folder):
```bash
cd gym_project
source venv/bin/activate
DYLD_LIBRARY_PATH="/usr/local/mysql/lib" celery -A config worker -l info -P eventlet
```

The `DYLD_LIBRARY_PATH` environment variable is required on macOS so that the Celery process can locate the MySQL shared library (`libmysqlclient.dylib`) at runtime.

**Step 4 — Start the Django Development Server** (in another new terminal window):
```bash
cd gym_project
source venv/bin/activate
DYLD_LIBRARY_PATH="/usr/local/mysql/lib" python manage.py runserver
```

The application will be accessible at: **http://127.0.0.1:8000/**

---

### For Windows

**Step 1 — Start Redis (Memurai):**

If using Memurai (the Windows-compatible Redis distribution), open a terminal and run:
```bash
memurai-server
```

Alternatively, if Redis is installed via WSL or the official Windows port, start it via its respective method.

**Step 2 — Start the Celery Worker** (in a new terminal, with the virtual environment activated):
```bash
celery -A config worker -l info -P eventlet
```

**Step 3 — Start the Django Development Server** (in another new terminal, with the virtual environment activated):
```bash
python manage.py runserver
```

The application will be accessible at: **http://127.0.0.1:8000/**

---

*End of Report*
