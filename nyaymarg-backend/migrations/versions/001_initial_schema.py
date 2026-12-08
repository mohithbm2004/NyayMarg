"""Initial schema migration for NyayMarg backend.

Revision ID: 001_initial_schema
Revises: 
Create Date: 2026-08-01 00:00:00.000000

"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa
from sqlalchemy.dialects import postgresql

# revision identifiers, used by Alembic.
revision: str = '001_initial_schema'
down_revision: Union[str, None] = None
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    # ── Create userrole Enum ───────────────────────────────────────────────────
    user_role_enum = postgresql.ENUM('citizen', 'lawyer', 'researcher', 'admin', name='userrole', create_type=False)
    user_role_enum.create(op.get_bind(), checkfirst=True)

    # ── 1. users table ─────────────────────────────────────────────────────────
    op.create_table(
        'users',
        sa.Column('id', postgresql.UUID(as_uuid=True), primary_key=True),
        sa.Column('email', sa.String(length=255), nullable=False),
        sa.Column('username', sa.String(length=100), nullable=False),
        sa.Column('full_name', sa.String(length=200), nullable=False),
        sa.Column('hashed_password', sa.String(length=255), nullable=False),
        sa.Column('role', user_role_enum, nullable=False, server_default='citizen'),
        sa.Column('is_active', sa.Boolean(), nullable=False, server_default='true'),
        sa.Column('avatar_url', sa.String(length=500), nullable=True),
        sa.Column('created_at', sa.DateTime(), nullable=False),
        sa.Column('last_login', sa.DateTime(), nullable=True),
    )
    op.create_index(op.f('ix_users_email'), 'users', ['email'], unique=True)
    op.create_index(op.f('ix_users_username'), 'users', ['username'], unique=True)

    # ── 2. courts table ────────────────────────────────────────────────────────
    op.create_table(
        'courts',
        sa.Column('id', postgresql.UUID(as_uuid=True), primary_key=True),
        sa.Column('court_id', sa.String(length=20), nullable=False),
        sa.Column('court_name', sa.String(length=200), nullable=False),
        sa.Column('city', sa.String(length=100), nullable=False),
        sa.Column('state', sa.String(length=100), nullable=False),
        sa.Column('court_type', sa.String(length=50), nullable=False),
        sa.Column('judge_strength', sa.Integer(), nullable=False),
        sa.Column('pending_cases', sa.Integer(), nullable=False),
        sa.Column('monthly_filing_rate', sa.Integer(), nullable=False),
        sa.Column('monthly_disposal_rate', sa.Integer(), nullable=False),
        sa.Column('avg_disposal_time_days', sa.Integer(), nullable=False),
        sa.Column('infrastructure_score', sa.Float(), nullable=False),
        sa.Column('digitization_level', sa.Float(), nullable=False),
        sa.Column('backlog_rate', sa.Float(), nullable=True),
        sa.Column('utilization_rate', sa.Float(), nullable=True),
        sa.Column('efficiency_score', sa.Float(), nullable=True),
        sa.Column('backlog_risk_score', sa.Float(), nullable=True),
        sa.Column('risk_category', sa.String(length=20), nullable=True),
    )
    op.create_index(op.f('ix_courts_court_id'), 'courts', ['court_id'], unique=True)
    op.create_index(op.f('ix_courts_court_type'), 'courts', ['court_type'], unique=False)
    op.create_index(op.f('ix_courts_state'), 'courts', ['state'], unique=False)

    # ── 3. judges table ────────────────────────────────────────────────────────
    op.create_table(
        'judges',
        sa.Column('id', postgresql.UUID(as_uuid=True), primary_key=True),
        sa.Column('judge_id', sa.String(length=20), nullable=False),
        sa.Column('judge_name', sa.String(length=200), nullable=False),
        sa.Column('court_id', sa.String(length=20), sa.ForeignKey('courts.court_id'), nullable=False),
        sa.Column('court_name', sa.String(length=200), nullable=False),
        sa.Column('state', sa.String(length=100), nullable=False),
        sa.Column('specialization', sa.String(length=50), nullable=False),
        sa.Column('experience_years', sa.Integer(), nullable=False),
        sa.Column('cases_handled', sa.Integer(), nullable=False),
        sa.Column('avg_judgment_time_days', sa.Integer(), nullable=False),
        sa.Column('reversal_rate', sa.Float(), nullable=False),
        sa.Column('bias_index', sa.Float(), nullable=False),
        sa.Column('rating_score', sa.Float(), nullable=False),
    )
    op.create_index(op.f('ix_judges_court_id'), 'judges', ['court_id'], unique=False)
    op.create_index(op.f('ix_judges_judge_id'), 'judges', ['judge_id'], unique=True)
    op.create_index(op.f('ix_judges_specialization'), 'judges', ['specialization'], unique=False)
    op.create_index(op.f('ix_judges_state'), 'judges', ['state'], unique=False)

    # ── 4. cases table ─────────────────────────────────────────────────────────
    op.create_table(
        'cases',
        sa.Column('id', postgresql.UUID(as_uuid=True), primary_key=True),
        sa.Column('case_id', sa.String(length=20), nullable=False),
        sa.Column('case_title', sa.String(length=500), nullable=False),
        sa.Column('case_number', sa.String(length=50), nullable=False),
        sa.Column('court_id', sa.String(length=20), sa.ForeignKey('courts.court_id'), nullable=False),
        sa.Column('court_name', sa.String(length=200), nullable=False),
        sa.Column('state', sa.String(length=100), nullable=False),
        sa.Column('judge_id', sa.String(length=20), sa.ForeignKey('judges.judge_id'), nullable=False),
        sa.Column('case_type', sa.String(length=50), nullable=False),
        sa.Column('status', sa.String(length=30), nullable=False),
        sa.Column('filing_date', sa.Date(), nullable=True),
        sa.Column('hearing_count', sa.Integer(), nullable=False),
        sa.Column('complexity_score', sa.Float(), nullable=False),
        sa.Column('case_value_lakhs', sa.Float(), nullable=False),
        sa.Column('days_pending', sa.Integer(), nullable=False),
        sa.Column('public_interest', sa.Boolean(), nullable=False, server_default='false'),
        sa.Column('law_id', sa.String(length=20), nullable=False),
        sa.Column('outcome', sa.Integer(), nullable=False),
        sa.Column('judgment_text', sa.Text(), nullable=True),
        sa.Column('created_at', sa.DateTime(), nullable=False),
    )
    op.create_index(op.f('ix_cases_case_id'), 'cases', ['case_id'], unique=True)
    op.create_index(op.f('ix_cases_case_type'), 'cases', ['case_type'], unique=False)
    op.create_index(op.f('ix_cases_court_id'), 'cases', ['court_id'], unique=False)
    op.create_index(op.f('ix_cases_judge_id'), 'cases', ['judge_id'], unique=False)
    op.create_index(op.f('ix_cases_law_id'), 'cases', ['law_id'], unique=False)
    op.create_index(op.f('ix_cases_state'), 'cases', ['state'], unique=False)
    op.create_index(op.f('ix_cases_status'), 'cases', ['status'], unique=False)

    # ── 5. predictions table ──────────────────────────────────────────────────
    op.create_table(
        'predictions',
        sa.Column('id', postgresql.UUID(as_uuid=True), primary_key=True),
        sa.Column('user_id', postgresql.UUID(as_uuid=True), sa.ForeignKey('users.id'), nullable=True),
        sa.Column('case_type', sa.String(length=50), nullable=False),
        sa.Column('court_level', sa.String(length=50), nullable=False),
        sa.Column('hearing_count', sa.Integer(), nullable=False),
        sa.Column('duration_days', sa.Integer(), nullable=False),
        sa.Column('judgment_text', sa.Text(), nullable=False),
        sa.Column('predicted_outcome', sa.String(length=20), nullable=False),
        sa.Column('rfc_confidence', sa.Float(), nullable=False),
        sa.Column('logreg_confidence', sa.Float(), nullable=False),
        sa.Column('ensemble_confidence', sa.Float(), nullable=False),
        sa.Column('top_features', sa.JSON(), nullable=True),
        sa.Column('input_snapshot', sa.JSON(), nullable=True),
        sa.Column('created_at', sa.DateTime(), nullable=False),
    )
    op.create_index(op.f('ix_predictions_user_id'), 'predictions', ['user_id'], unique=False)

    # ── 6. bookmarks table ────────────────────────────────────────────────────
    op.create_table(
        'bookmarks',
        sa.Column('id', postgresql.UUID(as_uuid=True), primary_key=True),
        sa.Column('user_id', postgresql.UUID(as_uuid=True), sa.ForeignKey('users.id'), nullable=False),
        sa.Column('entity_type', sa.String(length=20), nullable=False),
        sa.Column('entity_id', sa.String(length=100), nullable=False),
        sa.Column('label', sa.String(length=200), nullable=True),
        sa.Column('notes', sa.Text(), nullable=True),
        sa.Column('meta', sa.JSON(), nullable=True),
        sa.Column('created_at', sa.DateTime(), nullable=False),
    )
    op.create_index(op.f('ix_bookmarks_user_id'), 'bookmarks', ['user_id'], unique=False)

    # ── 7. notifications table ────────────────────────────────────────────────
    op.create_table(
        'notifications',
        sa.Column('id', postgresql.UUID(as_uuid=True), primary_key=True),
        sa.Column('user_id', postgresql.UUID(as_uuid=True), sa.ForeignKey('users.id'), nullable=False),
        sa.Column('type', sa.String(length=30), nullable=False),
        sa.Column('title', sa.String(length=200), nullable=False),
        sa.Column('body', sa.Text(), nullable=False),
        sa.Column('entity_id', sa.String(length=100), nullable=True),
        sa.Column('action_url', sa.String(length=300), nullable=True),
        sa.Column('is_read', sa.Boolean(), nullable=False, server_default='false'),
        sa.Column('created_at', sa.DateTime(), nullable=False),
    )
    op.create_index(op.f('ix_notifications_user_id'), 'notifications', ['user_id'], unique=False)

    # ── 8. chat_messages table ────────────────────────────────────────────────
    op.create_table(
        'chat_messages',
        sa.Column('id', postgresql.UUID(as_uuid=True), primary_key=True),
        sa.Column('user_id', postgresql.UUID(as_uuid=True), sa.ForeignKey('users.id'), nullable=False),
        sa.Column('session_id', sa.String(length=50), nullable=False),
        sa.Column('role', sa.String(length=10), nullable=False),
        sa.Column('content', sa.Text(), nullable=False),
        sa.Column('intent', sa.String(length=30), nullable=True),
        sa.Column('cta', sa.JSON(), nullable=True),
        sa.Column('created_at', sa.DateTime(), nullable=False),
    )
    op.create_index(op.f('ix_chat_messages_session_id'), 'chat_messages', ['session_id'], unique=False)
    op.create_index(op.f('ix_chat_messages_user_id'), 'chat_messages', ['user_id'], unique=False)

    # ── 9. ml_model_versions table ───────────────────────────────────────────
    op.create_table(
        'ml_model_versions',
        sa.Column('id', postgresql.UUID(as_uuid=True), primary_key=True),
        sa.Column('version_tag', sa.String(length=50), nullable=False, unique=True),
        sa.Column('rf_accuracy', sa.Float(), nullable=False),
        sa.Column('rf_cv_f1', sa.Float(), nullable=False),
        sa.Column('lr_accuracy', sa.Float(), nullable=False),
        sa.Column('lr_f1', sa.Float(), nullable=False),
        sa.Column('lr_auc_roc', sa.Float(), nullable=False),
        sa.Column('is_active', sa.Boolean(), nullable=False, server_default='false'),
        sa.Column('metrics', sa.JSON(), nullable=True),
        sa.Column('artefact_path', sa.String(length=500), nullable=True),
        sa.Column('triggered_by', sa.String(length=100), nullable=True),
        sa.Column('trained_at', sa.DateTime(), nullable=False),
    )

    # ── 10. datasets table ────────────────────────────────────────────────────
    op.create_table(
        'datasets',
        sa.Column('id', postgresql.UUID(as_uuid=True), primary_key=True),
        sa.Column('user_id', postgresql.UUID(as_uuid=True), sa.ForeignKey('users.id'), nullable=False),
        sa.Column('name', sa.String(length=200), nullable=False),
        sa.Column('filename', sa.String(length=300), nullable=False),
        sa.Column('file_path', sa.String(length=500), nullable=False),
        sa.Column('file_size', sa.Integer(), nullable=False),
        sa.Column('row_count', sa.Integer(), nullable=True),
        sa.Column('status', sa.String(length=20), nullable=False, server_default='pending'),
        sa.Column('schema_info', sa.JSON(), nullable=True),
        sa.Column('error_msg', sa.String(length=500), nullable=True),
        sa.Column('created_at', sa.DateTime(), nullable=False),
        sa.Column('processed_at', sa.DateTime(), nullable=True),
    )
    op.create_index(op.f('ix_datasets_user_id'), 'datasets', ['user_id'], unique=False)

    # ── 11. audit_logs table ──────────────────────────────────────────────────
    op.create_table(
        'audit_logs',
        sa.Column('id', postgresql.UUID(as_uuid=True), primary_key=True),
        sa.Column('user_id', sa.String(length=50), nullable=True),
        sa.Column('action', sa.String(length=100), nullable=False),
        sa.Column('resource', sa.String(length=100), nullable=True),
        sa.Column('resource_id', sa.String(length=100), nullable=True),
        sa.Column('ip_address', sa.String(length=45), nullable=True),
        sa.Column('user_agent', sa.String(length=300), nullable=True),
        sa.Column('payload', sa.JSON(), nullable=True),
        sa.Column('created_at', sa.DateTime(), nullable=False),
    )
    op.create_index(op.f('ix_audit_logs_action'), 'audit_logs', ['action'], unique=False)
    op.create_index(op.f('ix_audit_logs_user_id'), 'audit_logs', ['user_id'], unique=False)


def downgrade() -> None:
    op.drop_table('audit_logs')
    op.drop_table('datasets')
    op.drop_table('ml_model_versions')
    op.drop_table('chat_messages')
    op.drop_table('notifications')
    op.drop_table('bookmarks')
    op.drop_table('predictions')
    op.drop_table('cases')
    op.drop_table('judges')
    op.drop_table('courts')
    op.drop_table('users')
    
    user_role_enum = postgresql.ENUM('citizen', 'lawyer', 'researcher', 'admin', name='userrole')
    user_role_enum.drop(op.get_bind(), checkfirst=True)
