import 'package:flutter/material.dart';

const green = Color(0xFF139A5B);
const dark = Color(0xFF0D2A24);

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  )..forward();

  late final pulse = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  )..repeat(reverse: true);

  double step(double from, double to) => Curves.easeOut.transform(
    ((c.value - from) / (to - from)).clamp(0.0, 1.0),
  );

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
                    border: Border.all(color: green.withAlpha(alpha), width: 2),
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
                                  width: 110,
                                  height: 110,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(28),
                                    border: Border.all(color: green, width: 3),
                                  ),
                                  child: const Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      Icon(Icons.eco, size: 62, color: green),
                                      Icon(
                                        Icons.bolt,
                                        size: 28,
                                        color: Colors.orange,
                                      ),
                                    ],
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
                  bottom: 130,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: SizedBox(
                      width: 110,
                      child: LinearProgressIndicator(
                        minHeight: 4,
                        color: green,
                        backgroundColor: green.withAlpha(38),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 50,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: ElevatedButton(
                      onPressed: () {
                        c.reset();
                        c.forward();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0F7A5A),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 14,
                        ),
                        shape: const StadiumBorder(),
                      ),
                      child: const Text(
                        'Replay',
                        style: TextStyle(fontWeight: FontWeight.w700),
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
