// Demo UI only: this screen does not send, receive or verify any code.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const OtpApp());

const Color kAccent = Color(0xFF7C4DFF);
const Color kCyan = Color(0xFF00E5FF);
const Color kLine = Color(0xFF23233A);

class OtpApp extends StatelessWidget {
  const OtpApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        scaffoldBackgroundColor: const Color(0xFF08080F),
      ),
      home: const OtpScreen(),
    );
  }
}

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  static const int codeLength = 6;
  static const int resendSeconds = 30;

  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  Timer? _timer;
  int _secondsLeft = resendSeconds;
  bool _verified = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onCodeChanged);
    _focusNode.addListener(_onFocusChanged);
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.removeListener(_onCodeChanged);
    _focusNode.removeListener(_onFocusChanged);
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onCodeChanged() {
    setState(() => _verified = false);
  }

  void _onFocusChanged() {
    setState(() {});
  }

  void _startTimer() {
    _timer?.cancel();
    _secondsLeft = resendSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) timer.cancel();
    });
  }

  void _resend() {
    setState(() {
      _controller.clear();
      _verified = false;
      _startTimer();
    });
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final code = _controller.text;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFF12121C),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: kLine),
                    ),
                    child: const Icon(Icons.arrow_back_rounded,
                        size: 20, color: Colors.white),
                  ),
                  const Spacer(),
                  Text(
                    'Step 2 of 3',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withOpacity(0.45),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 36),
              const Text(
                'Verification',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Enter the 6-digit code we sent to +20 1•• ••• 4821',
                style: TextStyle(
                  fontSize: 14,
                  height: 1.45,
                  color: Colors.white.withOpacity(0.55),
                ),
              ),
              const SizedBox(height: 36),
              // The six boxes are only a view. One hidden TextField,
              // sitting on top of them, holds the real code.
              GestureDetector(
                onTap: () => _focusNode.requestFocus(),
                child: Stack(
                  children: [
                    Row(
                      children: [
                        for (var i = 0; i < codeLength; i++) ...[
                          if (i > 0) const SizedBox(width: 8),
                          Expanded(
                            child: _CodeBox(
                              digit: i < code.length ? code[i] : '',
                              active: !_verified &&
                                  _focusNode.hasFocus &&
                                  i == code.length,
                              verified: _verified,
                            ),
                          ),
                        ],
                      ],
                    ),
                    Positioned.fill(
                      child: TextField(
                        controller: _controller,
                        focusNode: _focusNode,
                        autofocus: true,
                        showCursor: false,
                        keyboardType: TextInputType.number,
                        maxLength: codeLength,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(codeLength),
                        ],
                        style: const TextStyle(
                          color: Colors.transparent,
                          fontSize: 1,
                        ),
                        cursorColor: Colors.transparent,
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          counterText: '',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Didn\'t get the code?  ',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withOpacity(0.45),
                    ),
                  ),
                  _secondsLeft > 0
                      ? Text(
                          'Resend in 0:${_secondsLeft.toString().padLeft(2, '0')}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: kCyan,
                          ),
                        )
                      : GestureDetector(
                          onTap: _resend,
                          child: const Text(
                            'Resend code',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: kAccent,
                            ),
                          ),
                        ),
                ],
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: _secondsLeft / resendSeconds,
                  minHeight: 4,
                  backgroundColor: const Color(0xFF1A1A26),
                  valueColor: const AlwaysStoppedAnimation<Color>(kAccent),
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: code.length == codeLength
                    ? () => setState(() => _verified = true)
                    : null,
                child: _VerifyButton(
                  enabled: code.length == codeLength,
                  verified: _verified,
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _CodeBox extends StatelessWidget {
  final String digit;
  final bool active;
  final bool verified;

  const _CodeBox({
    required this.digit,
    required this.active,
    required this.verified,
  });

  @override
  Widget build(BuildContext context) {
    final Color edge =
        verified ? kCyan : active ? kAccent : const Color(0xFF23233A);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      height: 62,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: active ? const Color(0xFF15122A) : const Color(0xFF101018),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: edge, width: active || verified ? 2 : 1.4),
        boxShadow: [
          if (active || verified)
            BoxShadow(color: edge.withOpacity(0.35), blurRadius: 18),
        ],
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 180),
        transitionBuilder: (child, animation) => ScaleTransition(
          scale: Tween<double>(begin: 0.6, end: 1).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
          ),
          child: FadeTransition(opacity: animation, child: child),
        ),
        child: Text(
          digit,
          key: ValueKey<String>('$digit-$verified'),
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w700,
            color: verified ? kCyan : Colors.white,
          ),
        ),
      ),
    );
  }
}

class _VerifyButton extends StatelessWidget {
  final bool enabled;
  final bool verified;

  const _VerifyButton({required this.enabled, required this.verified});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      height: 58,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: enabled
            ? const LinearGradient(colors: [kAccent, kCyan])
            : const LinearGradient(
                colors: [Color(0xFF1A1A26), Color(0xFF1A1A26)],
              ),
        boxShadow: [
          if (enabled)
            BoxShadow(
              color: kAccent.withOpacity(0.45),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
        ],
      ),
      child: Text(
        verified ? 'Verified' : 'Verify',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
          color: enabled ? Colors.white : const Color(0xFF5A5A70),
        ),
      ),
    );
  }
}
