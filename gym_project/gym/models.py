from django.db import models
from django.contrib.auth.models import AbstractUser, BaseUserManager
from django.core.exceptions import ValidationError

class UserManager(BaseUserManager):
    def create_user(self, email, password=None, **extra_fields):
        if not email:
            raise ValueError('Email is required')
        email = self.normalize_email(email)
        user = self.model(email=email, **extra_fields)
        user.set_password(password)
        user.save(using=self._db)
        return user

    def create_superuser(self, email, password=None, **extra_fields):
        extra_fields.setdefault('is_staff', True)
        extra_fields.setdefault('is_superuser', True)
        return self.create_user(email, password, **extra_fields)

class User(AbstractUser):
    username = None
    user_id = models.AutoField(primary_key=True)
    email = models.EmailField(unique=True)
    name = models.CharField(max_length=255)
    ROLE_CHOICES = (
        ('member', 'Member'),
        ('manager', 'Manager'),
        ('trainer', 'Trainer'),
    )
    role = models.CharField(max_length=20, choices=ROLE_CHOICES, default='member')
    created_at = models.DateTimeField(auto_now_add=True)

    USERNAME_FIELD = 'email'
    REQUIRED_FIELDS = ['name', 'role']
    objects = UserManager()

    def __str__(self):
        return self.name if self.name else self.email

class MemberProfile(models.Model):
    member_id = models.AutoField(primary_key=True)
    user = models.OneToOneField(User, on_delete=models.CASCADE, related_name='member_profile')
    contact = models.CharField(max_length=50, blank=True, null=True)
    date_of_birth = models.DateField(blank=True, null=True)
    join_date = models.DateField(auto_now_add=True)

    def __str__(self):
        return self.user.name

class TrainerProfile(models.Model):
    trainer_id = models.AutoField(primary_key=True)
    user = models.OneToOneField(User, on_delete=models.CASCADE, related_name='trainer_profile')
    specialization = models.CharField(max_length=255)
    hourly_rate = models.DecimalField(max_digits=10, decimal_places=2, default=30.00)

    def __str__(self):
        return self.user.name

class TrainerAvailability(models.Model):
    availability_id = models.AutoField(primary_key=True)
    trainer = models.ForeignKey(TrainerProfile, on_delete=models.CASCADE)
    available_date = models.DateField()
    start_time = models.TimeField()
    end_time = models.TimeField()
    is_available = models.BooleanField(default=True)

    def __str__(self):
        return f"{self.trainer.user.name} - {self.available_date}"

class MembershipPlan(models.Model):
    plan_id = models.AutoField(primary_key=True)
    plan_name = models.CharField(max_length=100, unique=True)
    description = models.TextField()
    price = models.DecimalField(max_digits=10, decimal_places=2)
    duration = models.IntegerField()
    is_active = models.BooleanField(default=True)

    def __str__(self):
        return self.plan_name

class Subscription(models.Model):
    subscription_id = models.AutoField(primary_key=True)
    member = models.ForeignKey(MemberProfile, on_delete=models.CASCADE)
    plan = models.ForeignKey(MembershipPlan, on_delete=models.CASCADE)
    start_date = models.DateField()
    end_date = models.DateField()
    status = models.CharField(max_length=50, default='Active')

    def __str__(self):
        return f"{self.member.user.name} - {self.plan.plan_name}"

class Payment(models.Model):
    payment_id = models.AutoField(primary_key=True)
    subscription = models.ForeignKey(Subscription, on_delete=models.CASCADE)
    amount = models.DecimalField(max_digits=10, decimal_places=2)
    payment_date = models.DateTimeField(auto_now_add=True)
    payment_status = models.CharField(max_length=50, default='Completed')

class GymClass(models.Model):
    class_id = models.AutoField(primary_key=True)
    trainer = models.ForeignKey(TrainerProfile, on_delete=models.CASCADE)
    class_name = models.CharField(max_length=255)
    description = models.TextField()
    schedule_date = models.DateField()
    start_time = models.TimeField()
    end_time = models.TimeField()
    capacity = models.IntegerField()
    location = models.CharField(max_length=255)
    is_active = models.BooleanField(default=True)

    # def clean(self):
    #     super().clean()
    #     # Strictly checking the TrainerAvailability table
    #     is_available = TrainerAvailability.objects.filter(
    #         trainer=self.trainer,
    #         available_date=self.schedule_date,
    #         start_time__lte=self.start_time,
    #         end_time__gte=self.end_time,
    #         is_available=True
    #     ).exists()
        
    #     if not is_available:
    #         raise ValidationError(f"Trainer {self.trainer.user.name} is not available during this time slot.")

    def __str__(self):
        return self.class_name

class Booking(models.Model):
    booking_id = models.AutoField(primary_key=True)
    member = models.ForeignKey(MemberProfile, on_delete=models.CASCADE)
    gym_class = models.ForeignKey(GymClass, on_delete=models.CASCADE)
    booking_date = models.DateTimeField(auto_now_add=True)
    booking_status = models.CharField(max_length=50, default='Confirmed')

class PayrollReport(models.Model):
    report_id = models.AutoField(primary_key=True)
    trainer = models.ForeignKey(TrainerProfile, on_delete=models.CASCADE)
    report_month = models.CharField(max_length=50)
    total_hours = models.DecimalField(max_digits=5, decimal_places=2)
    total_pay = models.DecimalField(max_digits=10, decimal_places=2)
    date = models.DateField(auto_now_add=True)
    notes = models.TextField(blank=True, null=True)

    def __str__(self):
        return f"{self.trainer.user.name} - {self.report_month}"