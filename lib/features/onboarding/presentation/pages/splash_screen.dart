import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import 'package:optilife_app/core/router/app_router.dart';

const green = Color(0xFF139A5B);
const dark = Color(0xFF0D2A24);

class Splash extends StatefulWidget {
  const Splash({super.key});

  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> with TickerProviderStateMixin {
  late final c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  );

  late final pulse = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  )..repeat(reverse: true);

  double step(double from, double to) => Curves.decelerate.transform(
    ((c.value - from) / (to - from)).clamp(0.0, 1.0),
  );

  @override
  void initState() {
    super.initState();
    _continueToDestination();
  }

  Future<void> _continueToDestination() async {
    await c.forward();
    final user = await FirebaseAuth.instance.authStateChanges().first;
    if (!mounted) return;
    context.go(user == null ? AppRouter.onboarding : AppRouter.home);
  }

  @override
  void dispose() {
    c.dispose();
    pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFE3F7F3), Color(0xFFF6F8FF), Color(0xFFD9F6EE)],
          ),
        ),
        child: AnimatedBuilder(
          animation: Listenable.merge([c, pulse]),
          builder: (context, _) {
            final icon = step(0, 0.25);
            final rings = step(0.1, 0.3);
            final text = step(0.25, 0.45);

            final p = 1 + 0.05 * pulse.value;

            Widget ring(double size, double radius, int alpha) => Opacity(
              opacity: rings,
              child: Transform.scale(
                scale: p,
                child: Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(radius),
                    border: Border.all(
                      color: green.withAlpha(alpha),
                      width: 10,
                    ),
                  ),
                ),
              ),
            );

            return Stack(
              fit: StackFit.expand,
              children: [
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 220,
                        height: 220,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            ring(220, 56, 40),
                            ring(150, 40, 70),
                            Opacity(
                              opacity: icon,
                              child: Transform.scale(
                                scale: 0.5 + 0.5 * icon,
                                child: Container(
                                  width: 160,
                                  height: 160,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(40),
                                    border: Border.all(color: green, width: 0),
                                    boxShadow: [
                                      BoxShadow(
                                        color: green.withAlpha(50),
                                        blurRadius: 30,
                                        spreadRadius: 20,
                                      ),
                                    ],
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: Image.asset(
                                    'assets/images/app_logo.jpg',
                                    fit: BoxFit.fill,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 40),
                      Opacity(
                        opacity: text,
                        child: Transform.translate(
                          offset: Offset(0, 14 * (1 - text)),
                          child: const Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: 'Opti',
                                  style: TextStyle(color: dark),
                                ),
                                TextSpan(
                                  text: 'Life',
                                  style: TextStyle(color: green),
                                ),
                              ],
                            ),
                            style: TextStyle(
                              fontSize: 38,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  bottom: 160,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: SizedBox(
                      width: 180,
                      child: LinearProgressIndicator(
                        minHeight: 4,
                        color: green,
                        backgroundColor: green.withAlpha(38),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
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
