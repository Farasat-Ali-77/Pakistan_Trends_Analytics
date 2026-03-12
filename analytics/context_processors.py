"""
Context Processors for templates
"""

from .db_helper import ApprovalRepository


def user_context(request):
    """Add user information to all templates"""
    context = {
        'user_id': request.session.get('user_id'),
        'username': request.session.get('username'),
        'user_role': request.session.get('role'),
        'can_edit': request.session.get('can_edit', False),
        'can_delete': request.session.get('can_delete', False),
        'can_approve': request.session.get('can_approve', False),
        'full_name': request.session.get('full_name', ''),
        'is_authenticated': bool(request.session.get('user_id')),
        'is_admin': request.session.get('role') == 'admin',
        'is_editor': request.session.get('role') == 'data_editor',
        'is_viewer': request.session.get('role') == 'viewer',
    }
    
    # Add pending approvals count for admin
    if context['can_approve']:
        try:
            context['pending_approvals_count'] = ApprovalRepository.get_pending_count()
        except:
            context['pending_approvals_count'] = 0
    
    return context
