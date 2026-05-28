from django.contrib import admin
from .models import User, MemberProfile, TrainerProfile, MembershipPlan, Subscription, Payment, GymClass, Booking, PayrollReport

admin.site.register(User)
admin.site.register(MemberProfile)
admin.site.register(TrainerProfile)
admin.site.register(MembershipPlan)
admin.site.register(Subscription)
admin.site.register(Payment)
admin.site.register(GymClass)
admin.site.register(Booking)
admin.site.register(PayrollReport)