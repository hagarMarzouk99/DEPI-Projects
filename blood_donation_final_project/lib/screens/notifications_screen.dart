import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drop1/core/app_color.dart';
import 'package:drop1/services/auth_service.dart';
import 'package:drop1/services/notification_service.dart';
import 'package:flutter/material.dart';
  

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  IconData _icon(String type) {
    switch (type) {
      case 'request':
        return Icons.bloodtype;
      case 'response':
        return Icons.check_circle_outline;
      case 'drive':
        return Icons.add_box_outlined;
      default:
        return Icons.favorite_border;
    }
  }

  Color _iconColor(String type) {
    return type == 'response' ? const Color(0xFF1B6B4A) : AppColors.primary;
  }

  String _timeAgo(Timestamp? ts) {
    if (ts == null) return 'just now';
    final diff = DateTime.now().difference(ts.toDate());
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} mins ago';
    if (diff.inHours < 24) return '${diff.inHours} hrs ago';
    if (diff.inDays == 1) return 'Yesterday';
    return '${diff.inDays} days ago';
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService().getCurrentUser();
    final service = NotificationService();

    if (user == null) {
      return const Scaffold(body: Center(child: Text('Please log in')));
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: StreamBuilder<QuerySnapshot>(
          stream: service.getNotifications(user.uid),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                  child: CircularProgressIndicator(color: AppColors.primary));
            }
            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }

            final docs = snapshot.data?.docs.toList() ?? [];
          
            docs.sort((a, b) {
              final ta = (a.data() as Map)['createdAt'] as Timestamp?;
              final tb = (b.data() as Map)['createdAt'] as Timestamp?;
              if (ta == null) return -1;
              if (tb == null) return 1;
              return tb.compareTo(ta);
            });

            final unread = docs
                .where((d) => (d.data() as Map)['isRead'] == false)
                .length;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
           
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Notifications',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textDark,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '$unread unread alerts',
                              style: const TextStyle(
                                  fontSize: 11, color: AppColors.textGrey),
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () => service.markAllAsRead(user.uid),
                        child: const Text(
                          'Mark all read',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Ø§Ù„Ù‚Ø§Ø¦Ù…Ø©
                Expanded(
                  child: docs.isEmpty
                      ? const Center(
                          child: Text('No notifications yet',
                              style: TextStyle(color: AppColors.textGrey)),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: docs.length,
                          itemBuilder: (context, index) {
                            final doc = docs[index];
                            final data = doc.data() as Map<String, dynamic>;
                            final type = (data['type'] ?? '') as String;
                            final isRead = (data['isRead'] ?? false) as bool;

                            return GestureDetector(
                              onTap: () {
                                if (!isRead) service.markAsRead(doc.id);
                              },
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: isRead
                                        ? AppColors.border
                                        : AppColors.primary,
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        color: _iconColor(type)
                                            .withValues(alpha: 0.12),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(_icon(type),
                                          color: _iconColor(type), size: 18),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            data['title'] ?? '',
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.textDark,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            data['body'] ?? '',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: AppColors.textGrey,
                                              height: 1.4,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            _timeAgo(
                                                data['createdAt'] as Timestamp?),
                                            style: const TextStyle(
                                              fontSize: 10,
                                              color: AppColors.textGrey,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (!isRead)
                                      Container(
                                        margin: const EdgeInsets.only(top: 4),
                                        width: 8,
                                        height: 8,
                                        decoration: const BoxDecoration(
                                          color: AppColors.primary,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
