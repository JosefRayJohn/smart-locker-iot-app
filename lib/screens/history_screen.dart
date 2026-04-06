import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';

class HistoryScreenContent extends StatelessWidget {
  final VoidCallback? onMenuTap;

  const HistoryScreenContent({super.key, this.onMenuTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildHeader(context),

        /// 🔥 FIREBASE CONNECTED (UI UNCHANGED)
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('history')
                .orderBy('timestamp', descending: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final docs = snapshot.data!.docs;

              List<_NotificationItem> unread = [];
              List<_NotificationItem> today = [];
              List<_NotificationItem> last7days = [];

              final now = DateTime.now();

              for (var doc in docs) {
                final data = doc.data() as Map<String, dynamic>;

                final timestamp = (data['timestamp'] as Timestamp).toDate();
                final diff = now.difference(timestamp).inDays;

                final item = _NotificationItem(
                  title: data['title'] ?? '',
                  detail: data['detail'] ?? '',
                  isLocker: data['type'] == 'locker',
                );

                if (diff == 0) {
                  today.add(item);
                } else if (diff <= 7) {
                  last7days.add(item);
                } else {
                  unread.add(item);
                }
              }

              return ListView(
                padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                children: [
                  if (unread.isNotEmpty)
                    _buildSection(context, 'Unread', unread),

                  if (today.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    _buildSection(context, 'Today', today),
                  ],

                  if (last7days.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    _buildSection(context, 'Last 7 days', last7days),
                  ],

                  if (docs.isEmpty)
                    const Center(
                      child: Text(
                        "No history yet",
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  // ================= HEADER =================
  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 20, 16),
      decoration: const BoxDecoration(color: AppColors.headerBlue),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            const SizedBox(width: 22),
            Text(
              'Notifications',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.bodyDark,
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: onMenuTap ?? () {},
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.6),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.menu, color: AppColors.bodyDark),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= SECTION =================
  Widget _buildSection(
      BuildContext context,
      String title,
      List<_NotificationItem> items,
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.white70,
          ),
        ),
        const SizedBox(height: 12),
        ...items.map((item) => _buildNotificationCard(context, item)),
      ],
    );
  }

  // ================= CARD =================
  Widget _buildNotificationCard(BuildContext context, _NotificationItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.notificationCard,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: item.isLocker
                  ? AppColors.lockerOccupied.withValues(alpha: 0.2)
                  : AppColors.secondaryBlue.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              item.isLocker
                  ? Icons.grid_view_rounded
                  : Icons.person_outline,
              color: item.isLocker
                  ? AppColors.lockerOccupied
                  : AppColors.secondaryBlue,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.bodyDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.detail,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.grey[700],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ================= MODEL =================
class _NotificationItem {
  final String title;
  final String detail;
  final bool isLocker;

  _NotificationItem({
    required this.title,
    required this.detail,
    required this.isLocker,

  });
}