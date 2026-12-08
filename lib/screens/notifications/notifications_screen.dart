import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../core/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shimmer_box.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_widget.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _loading = true;
  List<dynamic> _notifications = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final data = await ApiService().getNotifications();
      if (mounted) setState(() { _notifications = data; _loading = false; });
    } catch (e) {
      if (mounted) setState(() { _error = e.toString(); _loading = false; });
    }
  }

  Future<void> _markAllRead() async {
    try {
      await ApiService().markAllNotificationsRead();
      await _load();
    } catch (_) {}
  }

  Future<void> _markRead(String id) async {
    try {
      await ApiService().markNotificationRead(id);
      setState(() {
        final idx = _notifications.indexWhere((n) => n['id']?.toString() == id);
        if (idx != -1) _notifications[idx]['is_read'] = true;
      });
    } catch (_) {}
  }

  String _relTime(String? dateStr) {
    if (dateStr == null) return '';
    final dt = DateTime.tryParse(dateStr);
    if (dt == null) return '';
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return DateFormat.yMMMd().format(dt);
  }

  @override
  Widget build(BuildContext context) {
    final unread = _notifications.where((n) => n['is_read'] == false).length;

    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: AppBar(
        backgroundColor: AppColors.pageBg,
        surfaceTintColor: Colors.transparent,
        title: Text(unread > 0 ? 'Notifications ($unread)' : 'Notifications',
            style: GoogleFonts.outfit(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        actions: [
          if (unread > 0)
            TextButton(
              onPressed: _markAllRead,
              child: Text('Mark all read',
                  style: GoogleFonts.inter(
                      fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary)),
            ),
        ],
      ),
      body: _loading
          ? const Padding(
              padding: EdgeInsets.all(16),
              child: ShimmerList(count: 6))
          : _error != null
              ? AppErrorWidget(message: _error!, onRetry: _load)
              : _notifications.isEmpty
                  ? const EmptyState(
                      icon: Icons.notifications_none_rounded,
                      title: 'No notifications',
                      subtitle: 'You\'re all caught up!',
                    )
                  : RefreshIndicator(
                      onRefresh: _load,
                      color: AppColors.accent,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        itemCount: _notifications.length,
                        separatorBuilder: (_, __) =>
                            const Divider(height: 1, indent: 72),
                        itemBuilder: (_, i) => _buildItem(_notifications[i]),
                      ),
                    ),
    );
  }

  Widget _buildItem(Map<String, dynamic> n) {
    final isRead = n['is_read'] == true;
    final id = n['id']?.toString() ?? '';
    final type = n['notification_type']?.toString() ?? 'info';

    IconData icon;
    Color iconColor;
    switch (type) {
      case 'prediction':
        icon = Icons.track_changes_rounded;
        iconColor = AppColors.accent;
        break;
      case 'alert':
        icon = Icons.warning_amber_rounded;
        iconColor = AppColors.warning;
        break;
      case 'system':
        icon = Icons.info_outline_rounded;
        iconColor = AppColors.info;
        break;
      default:
        icon = Icons.circle_notifications_rounded;
        iconColor = AppColors.secondaryText;
    }

    return Dismissible(
      key: Key(id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: AppColors.danger,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      onDismissed: (_) async {
        setState(() => _notifications.removeWhere((x) => x['id']?.toString() == id));
        try { await ApiService().deleteNotification(id); } catch (_) {}
      },
      child: InkWell(
        onTap: isRead ? null : () => _markRead(id),
        child: Container(
          color: isRead ? null : AppColors.accentLight.withValues(alpha: 0.3),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  n['title']?.toString() ?? 'Notification',
                  style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: isRead ? FontWeight.w400 : FontWeight.w600,
                      color: AppColors.primaryText),
                ),
                if (n['message'] != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    n['message'].toString(),
                    style: GoogleFonts.inter(
                        fontSize: 12, color: AppColors.secondaryText),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  _relTime(n['created_at']?.toString()),
                  style: GoogleFonts.inter(
                      fontSize: 11, color: AppColors.mutedText),
                ),
              ]),
            ),
            if (!isRead)
              Container(
                width: 8, height: 8,
                margin: const EdgeInsets.only(left: 8),
                decoration: const BoxDecoration(
                    color: AppColors.primary, shape: BoxShape.circle),
              ),
          ]),
        ),
      ),
    );
  }
}
