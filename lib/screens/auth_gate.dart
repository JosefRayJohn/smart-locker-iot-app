import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'login_screen.dart';
import 'post_login_loading_screen.dart'; // 🔥 ADD THIS

/// Shows loading screen first, then MainShell
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // 🔄 Loading state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Color(0xFF0D1B2A),
            body: Center(
              child: CircularProgressIndicator(
                color: AppColors.secondaryBlue,
              ),
            ),
          );
        }

        // ✅ USER LOGGED IN → GO TO POST LOADING SCREEN
        if (snapshot.hasData) {
          return const PostLoginLoadingScreen(); // 🔥 FIX
        }

        // ❌ NOT LOGGED IN
        return const LoginScreen();
      },
    );
  }
}