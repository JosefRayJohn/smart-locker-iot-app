import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_colors.dart';
import '../utils/user_profile_display.dart';

class ProfileScreenContent extends StatelessWidget {
  final VoidCallback? onMenuTap;

  const ProfileScreenContent({super.key, this.onMenuTap});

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
                _buildUserInfo(context),
                const SizedBox(height: 28),

                /// 🔐 MY LOCKER (FIREBASE)
                _buildMyLockerSection(),

                const SizedBox(height: 28),

                /// ⚙️ SETTINGS (RFID ADDED)
                _buildAdditionalSettings(context),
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
      padding: const EdgeInsets.fromLTRB(16, 12, 20, 16),
      decoration: const BoxDecoration(color: AppColors.headerBlue),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            const SizedBox(width: 22),
            Text(
              'Profile',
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

  // ================= USER INFO =================
  Widget _buildUserInfo(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.userChanges(),
      builder: (context, snapshot) {
        final user = snapshot.data ?? FirebaseAuth.instance.currentUser;
        final name = userDisplayName(user);
        final email = userEmail(user);
        final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';

        return Row(
          children: [
            CircleAvatar(
              radius: 36,
              backgroundColor: Colors.white,
              child: Text(
                initial,
                style: GoogleFonts.poppins(
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                  color: AppColors.bodyDark,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    email.isNotEmpty ? email : '—',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.white70,
                    ),
                  ),
                  Text(
                    'Student',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: Colors.white54,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  // ================= MY LOCKER =================
  Widget _buildMyLockerSection() {
    final user = FirebaseAuth.instance.currentUser;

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

        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('lockers')
              .where('ownerId', isEqualTo: user?.uid)
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const CircularProgressIndicator();
            }

            final docs = snapshot.data!.docs;

            if (docs.isEmpty) {
              return const Text(
                "No locker assigned",
                style: TextStyle(color: Colors.white70),
              );
            }

            return Column(
              children: docs.map((doc) {
                final data = doc.data() as Map<String, dynamic>;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildLockerCard(
                    data['lockerId'],
                    data['status'],
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildLockerCard(String lockerId, String status) {
    Color color;
    String text;

    if (status == 'available') {
      color = Colors.green;
      text = 'Available';
    } else if (status == 'locked') {
      color = Colors.red;
      text = 'Locked';
    } else {
      color = Colors.blue;
      text = 'Reserved';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color,
              borderRadius: const BorderRadius.all(Radius.circular(8)),
            ),
            child: const Icon(Icons.lock, color: Colors.white),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Locker $lockerId',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Secured',
                  style: GoogleFonts.poppins(color: Colors.white70),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    text,
                    style: TextStyle(color: color),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ================= SETTINGS =================
  Widget _buildAdditionalSettings(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Additional Settings',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 12),

        Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              _buildSettingItem(
                icon: Icons.nfc,
                label: 'Register RFID Tag',
                onTap: () => _registerRFID(context),
              ),
              _divider(),
              _buildSettingItem(
                icon: Icons.person,
                label: 'View My RFID',
                onTap: () => _viewRFID(context),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _divider() {
    return Divider(color: Colors.white.withValues(alpha: 0.1));
  }

  Widget _buildSettingItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.white),
      title: Text(label, style: const TextStyle(color: Colors.white)),
      trailing: const Icon(Icons.chevron_right, color: Colors.white54),
      onTap: onTap,
    );
  }

  // ================= RFID REGISTER =================
  Future<void> _registerRFID(BuildContext context) async {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Enter RFID UID"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: "e.g. A1B2C3D4"),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              final uid = FirebaseAuth.instance.currentUser!.uid;

              await FirebaseFirestore.instance
                  .collection('users')
                  .doc(uid)
                  .set({
                'rfidUid': controller.text.trim(),
              }, SetOptions(merge: true));

              Navigator.pop(context);

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("RFID Registered")),
              );
            },
            child: const Text("Save"),
          )
        ],
      ),
    );
  }

  // ================= VIEW RFID =================
  Future<void> _viewRFID(BuildContext context) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .get();

    final rfid = doc.data()?['rfidUid'] ?? "No RFID";

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Your RFID"),
        content: Text(rfid),
      ),
    );
  }
}