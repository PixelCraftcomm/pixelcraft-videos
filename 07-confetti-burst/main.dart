import 'dart:math' as math;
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
      home: const Scaffold(body: ConfettiBurst()),
    );
  }
}

class Piece {
  Piece(this.angle, this.speed, this.size, this.spin, this.color);
  final double angle, speed, size, spin;
  final Color color;
}

class ConfettiBurst extends StatefulWidget {
  const ConfettiBurst({super.key});

  @override
  State<ConfettiBurst> createState() => _ConfettiBurstState();
}

class _ConfettiBurstState extends State<ConfettiBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );
  List<Piece> _pieces = [];

  void _burst() {
    final rnd = math.Random();
    const colors = [
      Color(0xFF7C4DFF),
      Color(0xFF00E5FF),
      Color(0xFFFFFFFF),
      Color(0xFFFF4081),
    ];
    _pieces = List.generate(90, (i) {
      return Piece(
        -math.pi / 2 + (rnd.nextDouble() - 0.5) * 2.2,
        300 + rnd.nextDouble() * 500,
        6 + rnd.nextDouble() * 8,
        (rnd.nextDouble() - 0.5) * 20,
        colors[rnd.nextInt(colors.length)],
      );
    });
    _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        AnimatedBuilder(
          animation: _c,
          builder: (context, _) => CustomPaint(
            size: Size.infinite,
            painter: ConfettiPainter(_pieces, _c.value),
          ),
        ),
        Center(
          child: FilledButton(
            onPressed: _burst,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF7C4DFF),
              padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 20),
            ),
            child: const Text('Celebrate', style: TextStyle(fontSize: 20)),
          ),
        ),
      ],
    );
  }
}

class ConfettiPainter extends CustomPainter {
  ConfettiPainter(this.pieces, this.progress);
  final List<Piece> pieces;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final origin = size.center(Offset.zero);
    final t = progress * 2.4; // seconds
    for (final p in pieces) {
      // the secret: position = velocity * t + gravity * t * t
      final dx = math.cos(p.angle) * p.speed * t;
      final dy = math.sin(p.angle) * p.speed * t + 0.5 * 900 * t * t;
      final paint = Paint()
        ..color = p.color.withOpacity((1 - progress).clamp(0.0, 1.0));
      canvas.save();
      canvas.translate(origin.dx + dx, origin.dy + dy);
      canvas.rotate(p.spin * t);
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * 0.5),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(ConfettiPainter old) => old.progress != progress;
}
