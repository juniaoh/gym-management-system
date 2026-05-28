import logging
from celery import shared_task
from django.utils import timezone
from django.db import transaction
from datetime import date, timedelta, datetime
import calendar

from .models import Subscription, TrainerProfile, PayrollReport, Payment, GymClass

logger = logging.getLogger(__name__)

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