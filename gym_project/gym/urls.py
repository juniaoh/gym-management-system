from django.urls import path
from . import views

urlpatterns = [
    path('', views.dashboard_redirect, name='index'),
    path('login/', views.login_view, name='login'),
    path('register/', views.register_view, name='register'),
    path('logout/', views.logout_view, name='logout'),
    path('dashboard/', views.dashboard_redirect, name='dashboard_redirect'),
    
    path('member/dashboard/', views.member_dashboard, name='member_dashboard'),
    path('member/book/', views.book_class_list, name='book_class_list'),
    path('member/book/<int:class_id>/', views.book_class_action, name='book_class_action'),
    path('member/bookings/', views.my_bookings, name='my_bookings'),
    path('member/cancel/<int:booking_id>/', views.cancel_booking, name='cancel_booking'),
    path('member/subscription/', views.member_subscription, name='member_subscription'),
    path('member/profile/', views.member_profile, name='member_profile'),
    path('member/subscription/buy/<int:plan_id>/', views.purchase_subscription, name='purchase_subscription'),
    
    path('manager/dashboard/', views.manager_dashboard, name='manager_dashboard'),
    path('manager/members/', views.manager_members, name='manager_members'),
    path('manager/member/add/', views.add_member, name='add_member'),
    path('manager/member/delete/<int:member_id>/', views.delete_member, name='delete_member'),
    path('manager/member/edit/<int:member_id>/', views.edit_member, name='edit_member'),
    path('manager/reports/', views.manager_reports, name='manager_reports'),
    path('manager/payroll/', views.manager_payroll, name='manager_payroll'),
    path('manager/classes/', views.manager_classes, name='manager_classes'),
    path('manager/classes/add/', views.manage_class, name='add_class'),
    path('manager/classes/edit/<int:class_id>/', views.manage_class, name='edit_class'),
]