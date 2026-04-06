import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'main_shell.dart'; // 🔥 IMPORTANT

class PostLoginLoadingScreen extends StatefulWidget {
  const PostLoginLoadingScreen({super.key});

  @override
  State<PostLoginLoadingScreen> createState() =>
      _PostLoginLoadingScreenState();
}

class _PostLoginLoadingScreenState extends State<PostLoginLoadingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _dotTimer;
  Timer? _navigationTimer;
  int _dotCount = 3;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1700),
    )..repeat(reverse: true);

    _dotTimer = Timer.periodic(const Duration(milliseconds: 420), (_) {
      if (!mounted) return;

      setState(() {
        _dotCount = _dotCount == 3 ? 1 : _dotCount + 1;
      });
    });

    _navigationTimer = Timer(const Duration(seconds: 5), () {
      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => const MainShell(), // ✅ FIXED
        ),
      );
    });
  }

  @override
  void dispose() {
    _dotTimer?.cancel();
    _navigationTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const background = Color(0xFF020416);
    const foreground = Color(0xFFF7F7FA);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: background,
        body: SafeArea(
          child: Center(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                final t = Curves.easeInOut.transform(_controller.value);
                final scale = 1 + (t * 0.06);
                final glow = 0.12 + (t * 0.18);

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 360,
                      height: 270,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.white.withValues(alpha: glow),
                            blurRadius: 50,
                          ),
                        ],
                      ),
                      child: Transform.scale(
                        scale: scale * 1.5,
                        child: Image.asset(
                          'assets/images/WhiteTransparent.png',
                          width: 250,
                        ),
                      ),
                    ),
                    const Text(
                      'Vaultify',
                      style: TextStyle(
                        color: foreground,
                        fontSize: 46,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Lock Smart',
                      style: TextStyle(
                        color: foreground,
                        fontSize: 22,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(height: 60),
                    Text(
                      'Loading${'.' * _dotCount}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}