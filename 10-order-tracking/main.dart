import 'package:flutter/material.dart';

void main() => runApp(const TrackApp());

const Color kAccent = Color(0xFF7C4DFF);
const Color kCyan = Color(0xFF00E5FF);
const Color kLine = Color(0xFF23233A);
const Color kCard = Color(0xFF101018);

class TrackApp extends StatelessWidget {
  const TrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        scaffoldBackgroundColor: const Color(0xFF08080F),
      ),
      home: const TrackScreen(),
    );
  }
}

class _Step {
  final String title;
  final String time;
  final String note;
  final IconData icon;

  const _Step(this.title, this.time, this.note, this.icon);
}

const List<_Step> kSteps = [
  _Step('Order placed', 'Today, 2:12 PM', 'Payment confirmed', Icons.receipt_long_rounded),
  _Step('Packed', 'Today, 3:05 PM', 'Dark store, Zamalek', Icons.inventory_2_rounded),
  _Step('Out for delivery', 'Today, 5:48 PM', 'Courier is 4 stops away', Icons.electric_moped_rounded),
  _Step('Delivered', 'Expected 6:40 PM', 'Leave at the door', Icons.home_rounded),
];

const int kActiveStep = 2;

class TrackScreen extends StatefulWidget {
  const TrackScreen({super.key});

  @override
  State<TrackScreen> createState() => _TrackScreenState();
}

class _TrackScreenState extends State<TrackScreen> with TickerProviderStateMixin {
  late final AnimationController _fill;
  late final AnimationController _pulse;
  late final AnimationController _courier;

  @override
  void initState() {
    super.initState();
    _fill = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1900),
    )..forward();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    // Started after the first frame so the pulse never fights the entrance
    // animation for the same tick.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _pulse.repeat(reverse: true);
    });
    _courier = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _fill.addStatusListener((status) {
      if (status == AnimationStatus.completed) _courier.forward();
    });
  }

  @override
  void dispose() {
    _fill.dispose();
    _pulse.dispose();
    _courier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _TopBar(),
              const SizedBox(height: 22),
              _EtaCard(pulse: _pulse),
              const SizedBox(height: 26),
              const Text(
                'Tracking',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              _Timeline(fill: _fill, pulse: _pulse),
              const SizedBox(height: 18),
              AnimatedBuilder(
                animation: _courier,
                builder: (context, child) {
                  final double t = Curves.easeOutCubic.transform(_courier.value);
                  return Opacity(
                    opacity: t,
                    child: Transform.translate(
                      offset: Offset(0, 28 * (1 - t)),
                      child: child,
                    ),
                  );
                },
                child: const _CourierCard(),
              ),
              const SizedBox(height: 22),
              const _MapButton(),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: const Color(0xFF12121C),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: kLine),
          ),
          child: const Icon(Icons.arrow_back_rounded, size: 20, color: Colors.white),
        ),
        const SizedBox(width: 14),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Order #PC-4821',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
            ),
            const SizedBox(height: 3),
            Text(
              '4 items · 312 EGP',
              style: TextStyle(fontSize: 12.5, color: Colors.white.withValues(alpha: 0.45)),
            ),
          ],
        ),
        const Spacer(),
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: const Color(0xFF12121C),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: kLine),
          ),
          child: const Icon(Icons.support_agent_rounded, size: 20, color: Colors.white),
        ),
      ],
    );
  }
}

class _EtaCard extends StatelessWidget {
  final AnimationController pulse;

  const _EtaCard({required this.pulse});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A1230), Color(0xFF0D0D18)],
        ),
        border: Border.all(color: kAccent.withValues(alpha: 0.35)),
        boxShadow: [
          BoxShadow(color: kAccent.withValues(alpha: 0.22), blurRadius: 34, offset: const Offset(0, 14)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AnimatedBuilder(
                animation: pulse,
                builder: (context, _) {
                  final double glow = 0.5 + 0.5 * pulse.value;
                  return Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: kCyan,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: kCyan.withValues(alpha: 0.7 * glow), blurRadius: 12 * glow, spreadRadius: 3 * glow),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(width: 8),
              Text(
                'LIVE',
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 1.6,
                  fontWeight: FontWeight.w800,
                  color: kCyan.withValues(alpha: 0.9),
                ),
              ),
              const Spacer(),
              Text(
                '4 stops away',
                style: TextStyle(fontSize: 12.5, color: Colors.white.withValues(alpha: 0.5)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Arriving today',
            style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.55)),
          ),
          const SizedBox(height: 4),
          // Gradient numbers: the time is the loudest thing on the screen.
          ShaderMask(
            shaderCallback: (rect) => const LinearGradient(
              colors: [Colors.white, kCyan],
            ).createShader(rect),
            child: const Text(
              '6:40 PM',
              style: TextStyle(fontSize: 44, height: 1.1, fontWeight: FontWeight.w800, color: Colors.white),
            ),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: AnimatedBuilder(
              animation: pulse,
              builder: (context, _) => LinearProgressIndicator(
                value: 0.62 + 0.04 * pulse.value,
                minHeight: 5,
                backgroundColor: const Color(0xFF1A1A26),
                valueColor: const AlwaysStoppedAnimation<Color>(kAccent),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Timeline extends StatelessWidget {
  final AnimationController fill;
  final AnimationController pulse;

  const _Timeline({required this.fill, required this.pulse});

  static const double rowHeight = 88;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: rowHeight * kSteps.length,
      child: Stack(
        children: [
          // The rail: one line behind every dot. It is drawn top to bottom,
          // not per row, so the steps can never look out of line.
          Positioned(
            left: 22,
            top: 22,
            bottom: rowHeight - 22,
            child: Container(
              width: 2,
              decoration: BoxDecoration(
                color: kLine,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Positioned(
            left: 22,
            top: 22,
            bottom: rowHeight - 22,
            child: AnimatedBuilder(
              animation: fill,
              builder: (context, _) => Align(
                alignment: Alignment.topCenter,
                child: FractionallySizedBox(
                  // The fill stops at the current step, never at the end.
                  heightFactor: (0.66 * fill.value).clamp(0.0, 1.0),
                  alignment: Alignment.topCenter,
                  child: Container(
                    width: 2,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [kAccent, kCyan],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Column(
            children: [
              for (var i = 0; i < kSteps.length; i++)
                _StepRow(step: kSteps[i], index: i, pulse: pulse),
            ],
          ),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  final _Step step;
  final int index;
  final AnimationController pulse;

  const _StepRow({
    required this.step,
    required this.index,
    required this.pulse,
  });

  bool get _done => index < kActiveStep;
  bool get _active => index == kActiveStep;

  @override
  Widget build(BuildContext context) {
    final Color edge = _done ? kCyan : _active ? kAccent : kLine;

    return SizedBox(
      height: _Timeline.rowHeight,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 46,
            child: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Align(
                alignment: Alignment.topCenter,
                child: _Dot(
                  done: _done,
                  active: _active,
                  icon: step.icon,
                  pulse: pulse,
                ),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          step.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: _done || _active
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.35),
                          ),
                        ),
                      ),
                      if (_active) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: kAccent.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: kAccent.withValues(alpha: 0.5),
                            ),
                          ),
                          child: Text(
                            'NOW',
                            style: TextStyle(
                              fontSize: 9.5,
                              letterSpacing: 1,
                              fontWeight: FontWeight.w800,
                              color: edge,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    step.time,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: _active ? FontWeight.w700 : FontWeight.w500,
                      color: _active ? kCyan : Colors.white.withValues(alpha: 0.45),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    step.note,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: Colors.white.withValues(alpha: 0.3),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  final bool done;
  final bool active;
  final IconData icon;
  final AnimationController pulse;

  const _Dot({
    required this.done,
    required this.active,
    required this.icon,
    required this.pulse,
  });

  @override
  Widget build(BuildContext context) {
    final Color edge = done ? kCyan : active ? kAccent : kLine;

    return AnimatedBuilder(
      animation: pulse,
      builder: (context, _) {
        final double beat = active ? 0.5 + 0.5 * pulse.value : 0;
        return Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done
                ? kCyan.withValues(alpha: 0.16)
                : active
                    ? kAccent.withValues(alpha: 0.22)
                    : const Color(0xFF12121C),
            border: Border.all(color: edge, width: active ? 2 : 1.4),
            boxShadow: [
              if (done) BoxShadow(color: kCyan.withValues(alpha: 0.35), blurRadius: 14),
              if (active) BoxShadow(color: kAccent.withValues(alpha: 0.3 + 0.4 * beat), blurRadius: 10 + 16 * beat),
            ],
          ),
          child: Icon(
            done ? Icons.check_rounded : icon,
            size: 15,
            color: done ? kCyan : active ? Colors.white : Colors.white.withValues(alpha: 0.3),
          ),
        );
      },
    );
  }
}

class _CourierCard extends StatelessWidget {
  const _CourierCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: kLine),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(colors: [kAccent, kCyan]),
            ),
            child: const Text(
              'MH',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF08080F)),
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Mahmoud H.',
                style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: Colors.white),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.star_rounded, size: 13, color: kCyan),
                  const SizedBox(width: 4),
                  Text(
                    '4.9 · 1,284 deliveries',
                    style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.45)),
                  ),
                ],
              ),
            ],
          ),
          const Spacer(),
          _RoundAction(icon: Icons.call_rounded),
          const SizedBox(width: 10),
          _RoundAction(icon: Icons.chat_bubble_rounded),
        ],
      ),
    );
  }
}

class _RoundAction extends StatelessWidget {
  final IconData icon;

  const _RoundAction({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: const Color(0xFF171722),
        shape: BoxShape.circle,
        border: Border.all(color: kLine),
      ),
      child: Icon(icon, size: 17, color: kCyan),
    );
  }
}

class _MapButton extends StatelessWidget {
  const _MapButton();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(colors: [kAccent, kCyan]),
        boxShadow: [
          BoxShadow(color: kAccent.withValues(alpha: 0.45), blurRadius: 26, offset: const Offset(0, 10)),
        ],
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.map_rounded, size: 18, color: Colors.white),
          SizedBox(width: 8),
          Text(
            'Open live map',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: 0.3),
          ),
        ],
      ),
    );
  }
}
