import 'package:flutter/material.dart';

void main() => runApp(const PixelCraftApp());

class PixelCraftApp extends StatelessWidget {
  const PixelCraftApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF08080F),
      ),
      home: const Scaffold(body: Center(child: ShimmerCard())),
    );
  }
}

class ShimmerCard extends StatefulWidget {
  const ShimmerCard({super.key});

  @override
  State<ShimmerCard> createState() => _ShimmerCardState();
}

class _ShimmerCardState extends State<ShimmerCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      child: _skeleton(),
      builder: (context, child) {
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (rect) => LinearGradient(
            colors: const [
              Color(0xFF1C1C2C),
              Color(0xFF7C4DFF),
              Color(0xFF1C1C2C),
            ],
            stops: const [0.35, 0.5, 0.65],
            transform: _Slide(_c.value),
          ).createShader(rect),
          child: child,
        );
      },
    );
  }

  Widget _box(double w, double h, double r) => Container(
        width: w,
        height: h,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(r),
        ),
      );

  Widget _skeleton() {
    return SizedBox(
      width: 320,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _box(56, 56, 28),
              const SizedBox(width: 14),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _box(150, 14, 7),
                  const SizedBox(height: 10),
                  _box(100, 12, 6),
                ],
              ),
            ],
          ),
          const SizedBox(height: 22),
          _box(320, 170, 20),
          const SizedBox(height: 20),
          _box(300, 14, 7),
          const SizedBox(height: 10),
          _box(220, 14, 7),
        ],
      ),
    );
  }
}

class _Slide extends GradientTransform {
  const _Slide(this.p);
  final double p;

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(bounds.width * (p * 2 - 1), 0, 0);
  }
}
