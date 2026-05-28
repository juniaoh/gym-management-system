from django.test import TestCase, Client
from django.urls import reverse
from django.core.exceptions import ValidationError
from django.utils import timezone
from datetime import date, time, timedelta
from .models import User, MemberProfile, TrainerProfile, GymClass, Booking, MembershipPlan, Subscription, TrainerAvailability

class GymSystemEnterpriseTests(TestCase):
    def setUp(self):
        # 1. Setup Users
        self.manager_user = User.objects.create_user(email='manager@test.com', password='password123', name='Admin Manager', role='manager')
        
        self.member_user = User.objects.create_user(email='member@test.com', password='password123', name='Member User', role='member')
        self.member_profile = MemberProfile.objects.create(user=self.member_user, contact='00000000')
        
        self.trainer_user = User.objects.create_user(email='trainer@test.com', password='password123', name='Trainer John', role='trainer')
        self.trainer_profile = TrainerProfile.objects.create(user=self.trainer_user, specialization='Yoga', hourly_rate=50.00)

        # 2. Setup Trainer Availability (Only for Tomorrow Morning)
        self.availability = TrainerAvailability.objects.create(
            trainer=self.trainer_profile,
            available_date=date.today() + timedelta(days=1),
            start_time=time(8, 0),
            end_time=time(12, 0),
            is_available=True
        )

        # 3. Setup a Gym Class with capacity 1
        self.gym_class = GymClass.objects.create(
            trainer=self.trainer_profile,
            class_name='Enterprise Yoga',
            description='Test Class',
            schedule_date=date.today() + timedelta(days=1),
            start_time=time(9, 0),
            end_time=time(10, 30),
            capacity=1,
            location='Studio A'
        )

        # 4. Setup a Membership Plan
        self.plan = MembershipPlan.objects.create(
            plan_name='Gold Plan',
            description='Test Plan',
            price=100.00,
            duration=30
        )

    def test_login_and_rbac_redirection(self):
        """Test 1: Authentication and Role-Based Redirection works"""
        response = self.client.post(reverse('login'), {
            'username': 'member@test.com',
            'password': 'password123'
        }, follow=True)
        self.assertEqual(response.status_code, 200)
        self.assertContains(response, "Member Dashboard")

    def test_manager_access_protection(self):
        """Test 2: Authorization (RBAC) - Members cannot access Manager pages"""
        self.client.login(email='member@test.com', password='password123')
        response = self.client.get(reverse('manager_dashboard'))
        self.assertEqual(response.status_code, 403)

    def test_class_capacity_limit(self):
        """Test 3: Enterprise Logic - Prevent overbooking via view logic"""
        # Occupy the only seat
        Booking.objects.create(member=self.member_profile, gym_class=self.gym_class)
        
        # Create second member
        u2 = User.objects.create_user(email='m2@test.com', password='p', name='M2', role='member')
        p2 = MemberProfile.objects.create(user=u2)
        self.client.login(email='m2@test.com', password='p')
        
        response = self.client.post(reverse('book_class_action', args=[self.gym_class.class_id]), follow=True)
        self.assertContains(response, "Class is fully booked.")

    def test_trainer_availability_constraint(self):
        """Test 4: Enterprise Logic - Prevent class creation if trainer is not available"""
        # Create class on a date where NO availability exists (5 days from now)
        invalid_class = GymClass(
            trainer=self.trainer_profile,
            class_name='Impossible Class',
            schedule_date=date.today() + timedelta(days=5), 
            start_time=time(10, 0),
            end_time=time(11, 0),
            capacity=10
        )
        with self.assertRaises(ValidationError):
            invalid_class.full_clean()

    def test_subscription_purchase_constraint(self):
        """Test 5: Business Logic - Only one active subscription allowed per member"""
        Subscription.objects.create(
            member=self.member_profile,
            plan=self.plan,
            start_date=date.today(),
            end_date=date.today() + timedelta(days=30),
            status='Active'
        )
        
        self.client.login(email='member@test.com', password='password123')
        response = self.client.post(reverse('purchase_subscription', args=[self.plan.plan_id]), follow=True)
        self.assertContains(response, "You already have an active subscription")