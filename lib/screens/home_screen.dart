import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../utils/user_profile_display.dart';
import 'lockers_overview_screen.dart';

class HomeScreenContent extends StatelessWidget {
  final VoidCallback? onMenuTap;

  const HomeScreenContent({super.key, this.onMenuTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildHeader(context),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildMyLockerSection(),
                const SizedBox(height: 24),
                _buildLockersSummarySection(context),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ================= HEADER =================
  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      decoration: const BoxDecoration(color: AppColors.headerBlue),
      child: SafeArea(
        bottom: false,
        child: StreamBuilder<User?>(
          stream: FirebaseAuth.instance.userChanges(),
          builder: (context, snapshot) {
            final user = snapshot.data ?? FirebaseAuth.instance.currentUser;
            final name = userDisplayName(user);
            final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';

            return Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Text(
                        'Hello,',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          color: AppColors.bodyDark,
                        ),
                      ),
                      const SizedBox(width: 8),
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: Colors.white,
                        child: Text(
                          initial,
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: AppColors.bodyDark,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: AppColors.bodyDark,
                              ),
                            ),
                            Text(
                              'Student',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: AppColors.bodyDark.withValues(alpha: 0.8),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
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
            );
          },
        ),
      ),
    );
  }

  // ================= MY LOCKER =================
  Widget _buildMyLockerSection() {
    final user = FirebaseAuth.instance.currentUser;

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('lockers')
          .where('ownerId', isEqualTo: user?.uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const CircularProgressIndicator();
        }

        final docs = snapshot.data!.docs;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'My Locker',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 110,
              child: docs.isEmpty
                  ? const Text(
                "No locker assigned",
                style: TextStyle(color: Colors.white70),
              )
                  : ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: docs.length,
                itemBuilder: (context, index) {
                  final data = docs[index];
                  return Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: _buildMyLockerCard(
                      data['lockerId'],
                      data['status'],
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMyLockerCard(String lockerId, String status) {
    final isLocked = status == 'locked';

    return Container(
      width: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isLocked
                  ? AppColors.lockerOccupied
                  : AppColors.lockerAvailable,
              shape: BoxShape.circle,
            ),
            child: Icon(
              isLocked ? Icons.lock : Icons.lock_open,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Locker $lockerId'),
                Text(status),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    isLocked ? 'Locked' : 'Unlocked',
                    style: TextStyle(
                      color: isLocked
                          ? AppColors.lockerOccupied
                          : AppColors.lockerAvailable,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ================= SUMMARY =================
  Widget _buildLockersSummarySection(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('lockers').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const CircularProgressIndicator();
        }

        final docs = snapshot.data!.docs;

        int total = docs.length;
        int available = 0;
        int occupied = 0;
        int reserved = 0;

        for (var doc in docs) {
          final status = doc['status'];

          if (status == 'available') available++;
          if (status == 'locked') occupied++;
          if (status == 'reserved') reserved++;
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Lockers Summary',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const LockersOverviewScreen(),
                      ),
                    );
                  },
                  child: Text(
                    'See All →',
                    style: GoogleFonts.poppins(
                      color: AppColors.headerBlue,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text('Total Lockers: $total',
                      style: const TextStyle(color: Colors.white)),
                  const SizedBox(height: 12),
                  Text('Available: $available',
                      style: const TextStyle(color: Colors.green)),
                  Text('Occupied: $occupied',
                      style: const TextStyle(color: Colors.red)),
                  Text('Reserved: $reserved',
                      style: const TextStyle(color: Colors.orange)),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}