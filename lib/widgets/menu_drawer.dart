import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../services/auth_service.dart';
import '../screens/login_screen.dart'; // 🔥 IMPORTANT

class MenuDrawer extends StatelessWidget {
  final Function(int)? onSelectTab;

  const MenuDrawer({super.key, this.onSelectTab});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.bodyDark,
      width: MediaQuery.of(context).size.width * 0.75,
      child: SafeArea(
        child: Column(
          children: [
            // CLOSE BUTTON
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.secondaryBlue,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close, color: Colors.white),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 8),

            const Icon(Icons.shield_outlined, size: 64, color: Colors.white),

            Text(
              'Vaultify',
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),

            Text(
              'Lock Smart',
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.white70,
              ),
            ),

            const SizedBox(height: 32),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  _section('My Account'),

                  _item(context, 'Account Settings', Icons.settings, () {
                    Navigator.pop(context);
                    onSelectTab?.call(2); // PROFILE
                  }),

                  _item(context, 'Register RFID Card', Icons.credit_card, () {
                    Navigator.pop(context);
                    onSelectTab?.call(2); // PROFILE
                  }),

                  _item(context, 'Locker Activity Log', Icons.list_alt, () {
                    Navigator.pop(context);
                    onSelectTab?.call(1); // HISTORY
                  }),

                  const Divider(color: Colors.white24, height: 32),

                  _section('Settings'),

                  _item(context, 'Notification Settings', Icons.notifications, () {
                    _comingSoon(context);
                  }),

                  _item(context, 'Security Settings', Icons.security, () {
                    _comingSoon(context);
                  }),

                  const Divider(color: Colors.white24, height: 32),

                  _section('About'),

                  _item(context, 'About System', Icons.info_outline, () {
                    _comingSoon(context);
                  }),

                  _item(context, 'Help / Support', Icons.help_outline, () {
                    _comingSoon(context);
                  }),
                ],
              ),
            ),

            // 🔥 LOGOUT BUTTON (FIXED)
            Padding(
              padding: const EdgeInsets.all(24),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(context); // close drawer

                    await AuthService.signOut();

                    // 🔥 REDIRECT TO LOGIN (IMPORTANT FIX)
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const LoginScreen(),
                      ),
                          (route) => false,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secondaryBlue,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Logout'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _section(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 12,
          color: Colors.white54,
        ),
      ),
    );
  }

  Widget _item(
      BuildContext context,
      String label,
      IconData icon,
      VoidCallback onTap,
      ) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: Colors.white70),
      title: Text(label, style: const TextStyle(color: Colors.white)),
      onTap: onTap,
    );
  }

  void _comingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Feature coming soon")),
    );
  }
}