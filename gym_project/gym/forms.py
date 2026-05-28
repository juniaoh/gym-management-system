from django import forms
from django.contrib.auth.forms import UserCreationForm, AuthenticationForm
from .models import User, MemberProfile, Subscription, GymClass, TrainerProfile

class CustomUserCreationForm(UserCreationForm):
    name = forms.CharField(max_length=255)
    class Meta:
        model = User
        fields = ('email', 'name')
        
    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        for field in self.fields.values():
            field.widget.attrs['class'] = 'form-control bg-dark text-light border-secondary mb-3'

class CustomAuthenticationForm(AuthenticationForm):
    username = forms.EmailField(label='Email', widget=forms.EmailInput(attrs={'autofocus': True, 'class': 'form-control bg-dark text-light border-secondary mb-3'}))
    password = forms.CharField(label='Password', strip=False, widget=forms.PasswordInput(attrs={'autocomplete': 'current-password', 'class': 'form-control bg-dark text-light border-secondary mb-3'}))

class SubscriptionUpdateForm(forms.ModelForm):
    class Meta:
        model = Subscription
        fields = ['status']
        widgets = {
            'status': forms.Select(choices=[('Active', 'Active'), ('Expired', 'Expired'), ('Cancelled', 'Cancelled')], attrs={'class': 'form-select bg-dark text-light border-secondary'})
        }
        
class GymClassForm(forms.ModelForm):
    class Meta:
        model = GymClass
        fields = ['class_name', 'trainer', 'description', 'schedule_date', 'start_time', 'end_time', 'capacity', 'location', 'is_active']
        widgets = {
            'schedule_date': forms.DateInput(attrs={'type': 'date', 'class': 'form-control bg-dark text-light border-secondary'}),
            'start_time': forms.TimeInput(attrs={'type': 'time', 'class': 'form-control bg-dark text-light border-secondary'}),
            'end_time': forms.TimeInput(attrs={'type': 'time', 'class': 'form-control bg-dark text-light border-secondary'}),
            'trainer': forms.Select(attrs={'class': 'form-select bg-dark text-light border-secondary'}),
            'class_name': forms.TextInput(attrs={'class': 'form-control bg-dark text-light border-secondary'}),
            'location': forms.TextInput(attrs={'class': 'form-control bg-dark text-light border-secondary'}),
            'capacity': forms.NumberInput(attrs={'class': 'form-control bg-dark text-light border-secondary'}),
            'description': forms.Textarea(attrs={'class': 'form-control bg-dark text-light border-secondary', 'rows': 3}),
        }

    def clean(self):
        cleaned_data = super().clean()
        trainer = cleaned_data.get('trainer')
        date = cleaned_data.get('schedule_date')
        start = cleaned_data.get('start_time')
        end = cleaned_data.get('end_time')

        if trainer and date and start and end:
            conflicts = GymClass.objects.filter(
                trainer=trainer,
                schedule_date=date,
                start_time__lt=end,
                end_time__gt=start
            )

            if self.instance.pk:
                conflicts = conflicts.exclude(pk=self.instance.pk)

            if conflicts.exists():
                raise forms.ValidationError(f"Conflict: Trainer {trainer.user.name} is already assigned to '{conflicts.first().class_name}' during this time slot.")
        
        return cleaned_data