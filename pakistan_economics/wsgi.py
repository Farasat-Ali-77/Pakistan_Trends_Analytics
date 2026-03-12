"""
WSGI config for Pakistan Economics project.
"""

import os

from django.core.wsgi import get_wsgi_application

os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'pakistan_economics.settings')

application = get_wsgi_application()
