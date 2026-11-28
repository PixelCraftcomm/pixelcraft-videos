// lib/main.dart
// Glass Player — كارت زجاجي متحرك بـ Flutter
// من غير أي باكدج خارجية: Flutter بس (material + dart:ui)

import 'dart:ui';
import 'package:flutter/material.dart';

void main() => runApp(const GlassApp());

class GlassApp extends StatelessWidget {
  const GlassApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF08080F),
      ),
      home: const GlassPlayerPage(),
    );
  }
}

class GlassPlayerPage extends StatefulWidget {
  const GlassPlayerPage({super.key});

  @override
  State<GlassPlayerPage> createState() => _GlassPlayerPageState();
}

class _GlassPlayerPageState extends State<GlassPlayerPage>
    with SingleTickerProviderStateMixin {
  // أنيميشن واحد بس: ماشي من 0 لـ 1 ويرجع، كل 6 ثواني
  late final AnimationController _breath;

  @override
  void initState() {
    super.initState();
    _breath = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 1) الخلفية الغامقة
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF08080F),
                    Color(0xFF161029),
                    Color(0xFF08080F),
                  ],
                ),
              ),
            ),
          ),

          // 2) بقعتين نور بيتحركوا مع الأنيميشن
          AnimatedBuilder(
            animation: _breath,
            builder: (context, _) {
              final t = _breath.value;
              return Stack(
                children: [
                  Positioned(
                    top: -80 + 90 * t,
                    left: -60 + 50 * t,
                    child: const _Glow(color: Color(0xFF7C4DFF), size: 340),
                  ),
                  Positioned(
                    bottom: -90 + 70 * (1 - t),
                    right: -70 + 40 * t,
                    child: const _Glow(color: Color(0xFF00E5FF), size: 300),
                  ),
                ],
              );
            },
          ),

          // 3) الكارت الزجاجي
          Center(
            child: AnimatedBuilder(
              animation: _breath,
              builder: (context, child) {
                final t = Curves.easeInOut.transform(_breath.value);
                return Transform.translate(
                  offset: Offset(0, -6 + 12 * t),
                  child: Transform.rotate(
                    angle: -0.02 + 0.02 * t,
                    child: child,
                  ),
                );
              },
              child: const GlassCard(),
            ),
          ),
        ],
      ),
    );
  }
}

// بقعة نور ناعمة (تدرج دائري بيخف للشفافية)
class _Glow extends StatelessWidget {
  const _Glow({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color.withOpacity(0.55), color.withOpacity(0.0)],
        ),
      ),
    );
  }
}

// الكارت نفسه
class GlassCard extends StatelessWidget {
  const GlassCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      // ClipRRect مهم: بيخلي البلور يفضل جوه حواف الكارت
      child: ClipRRect(
        borderRadius: BorderRadius.circular(36),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 26, sigmaY: 26),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(36),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withOpacity(0.18),
                  Colors.white.withOpacity(0.04),
                ],
              ),
              border: Border.all(color: Colors.white.withOpacity(0.28)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.45),
                  blurRadius: 40,
                  offset: const Offset(0, 24),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // غلاف الأغنية: تدرج بنفس ألوان الخلفية
                Container(
                  height: 180,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF7C4DFF), Color(0xFF00E5FF)],
                    ),
                  ),
                  child: const Center(
                    child: Icon(Icons.graphic_eq, size: 64, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Midnight Drive',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Neon Waves',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.6),
                  ),
                ),
                const SizedBox(height: 20),
                // شريط التقدم
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: const LinearProgressIndicator(
                    value: 0.42,
                    minHeight: 6,
                    backgroundColor: Color(0x33FFFFFF),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Color(0xFF00E5FF),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [_time('1:24'), _time('3:18')],
                ),
                const SizedBox(height: 8),
                // أزرار التحكم
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Icon(
                      Icons.skip_previous_rounded,
                      color: Colors.white70,
                      size: 32,
                    ),
                    _PlayButton(),
                    Icon(
                      Icons.skip_next_rounded,
                      color: Colors.white70,
                      size: 32,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _time(String text) => Text(
        text,
        style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.5)),
      );
}

class _PlayButton extends StatelessWidget {
  const _PlayButton();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Color(0x6600E5FF), blurRadius: 24, spreadRadius: 2),
        ],
      ),
      child: const Icon(
        Icons.play_arrow_rounded,
        size: 36,
        color: Color(0xFF0B0B12),
      ),
    );
  }
}
