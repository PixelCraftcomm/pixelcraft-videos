import 'package:flutter/material.dart';

const Color kBg = Color(0xFF08080F);
const Color kViolet = Color(0xFF7C4DFF);
const Color kCyan = Color(0xFF00E5FF);
const Color kPanel = Color(0xFF12121C);
const Color kLine = Color(0xFF26263A);
const Color kMuted = Color(0xFF8C8CA6);

void main() => runApp(const OnboardingApp());

class OnboardingApp extends StatelessWidget {
  const OnboardingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Onboarding',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: kBg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: kViolet,
          brightness: Brightness.dark,
        ).copyWith(primary: kViolet, secondary: kCyan),
        fontFamily: 'Roboto',
      ),
      home: const OnboardingScreen(),
    );
  }
}

class _Page {
  const _Page(this.icon, this.title, this.body, this.tint);
  final IconData icon;
  final String title;
  final String body;
  final Color tint;
}

const List<_Page> kPages = <_Page>[
  _Page(Icons.bolt, 'Fast by default',
      'Open the app and everything is ready in under a second.', kViolet),
  _Page(Icons.notifications_active_outlined, 'Stay in the loop',
      'Smart alerts tell you what matters and stay quiet otherwise.', kCyan),
  _Page(Icons.lock_outline, 'Private always',
      'Your data stays on your device, protected and yours alone.', kViolet),
];

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _index = 0;
  bool _done = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _last => _index == kPages.length - 1;

  void _next() {
    if (_last) {
      // Local demo: no account is created and nothing is saved or sent.
      setState(() => _done = true);
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  void _skip() {
    _controller.animateToPage(
      kPages.length - 1,
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeOutCubic,
    );
  }

  void _restart() {
    setState(() => _done = false);
    _controller.jumpToPage(0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: _done ? _welcome() : _flow(),
      ),
    );
  }

  Widget _flow() {
    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 12, 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: <Widget>[
              AnimatedOpacity(
                duration: const Duration(milliseconds: 250),
                opacity: _last ? 0 : 1,
                child: TextButton(
                  onPressed: _last ? null : _skip,
                  child: const Text('Skip',
                      style: TextStyle(color: kMuted, fontSize: 14)),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: PageView.builder(
            controller: _controller,
            itemCount: kPages.length,
            onPageChanged: (int i) => setState(() => _index = i),
            itemBuilder: (BuildContext context, int i) => _pageView(kPages[i]),
          ),
        ),
        _dots(),
        const SizedBox(height: 22),
        _button(),
        const SizedBox(height: 22),
      ],
    );
  }

  Widget _pageView(_Page p) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Container(
            width: 150,
            height: 150,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: p.tint.withValues(alpha: 0.12),
              border: Border.all(color: p.tint.withValues(alpha: 0.6), width: 2),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: p.tint.withValues(alpha: 0.25),
                  blurRadius: 36,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Icon(p.icon, size: 64, color: p.tint),
          ),
          const SizedBox(height: 34),
          Text(
            p.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            p.body,
            textAlign: TextAlign.center,
            style: const TextStyle(color: kMuted, fontSize: 14, height: 1.45),
          ),
        ],
      ),
    );
  }

  Widget _dots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        for (int i = 0; i < kPages.length; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOut,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: i == _index ? 28 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: i == _index ? kViolet : kLine,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
      ],
    );
  }

  Widget _button() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: GestureDetector(
        onTap: _next,
        child: Container(
          height: 54,
          decoration: BoxDecoration(
            color: kViolet,
            borderRadius: BorderRadius.circular(18),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: kViolet.withValues(alpha: 0.35),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: Text(
                _last ? 'Get started' : 'Next',
                key: ValueKey<bool>(_last),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _welcome() {
    return GestureDetector(
      onTap: _restart,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(Icons.check_circle, size: 64, color: kCyan),
            const SizedBox(height: 16),
            const Text('You are all set',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            const Text('Tap to replay the tour',
                style: TextStyle(color: kMuted, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
