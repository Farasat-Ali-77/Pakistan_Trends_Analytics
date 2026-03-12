"""
Authentication Middleware
Handles session-based authentication for all views
"""

from django.shortcuts import redirect
from django.urls import reverse


class AuthMiddleware:
    """Middleware to handle authentication"""
    
    # URLs that don't require authentication
    PUBLIC_URLS = [
        '/',  # Welcome page
        '/login/',
        '/register/',
        '/static/',
        '/api/',
    ]
    
    # URLs that only viewers need access to
    VIEWER_URLS = [
        '/',
        '/dashboard/',
        '/overview/',
        '/sectors/',
        '/indicators/',
        '/data/',
        '/reports/',
        '/export/',
    ]
    
    def __init__(self, get_response):
        self.get_response = get_response
    
    def __call__(self, request):
        # Check if URL is public
        path = request.path
        
        for public_url in self.PUBLIC_URLS:
            if path.startswith(public_url):
                return self.get_response(request)
        
        # Check if user is authenticated
        if not request.session.get('user_id'):
            # Allow access to login page
            if path == '/login/' or path == '/':
                return self.get_response(request)
            return redirect('login')
        
        return self.get_response(request)
