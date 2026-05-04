from django.urls import path
from .views import UserRegistrationView, UserProfileView, CustomTokenObtainPairView, user_dashboard

urlpatterns = [
    path('register/', UserRegistrationView.as_view(), name='register'),
    path('login/', CustomTokenObtainPairView.as_view(), name='login'),
    path('profile/', UserProfileView.as_view(), name='profile'),
    path('dashboard/', user_dashboard, name='dashboard'),
]
