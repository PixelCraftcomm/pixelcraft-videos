import 'dart:math' as math;

import 'package:flutter/material.dart';

const Color kBg = Color(0xFF08080F);
const Color kViolet = Color(0xFF7C4DFF);
const Color kCyan = Color(0xFF00E5FF);
const Color kPanel = Color(0xFF12121C);
const Color kLine = Color(0xFF26263A);
const Color kMuted = Color(0xFF8C8CA6);
const Color kGreen = Color(0xFF2BE08A);

void main() => runApp(const CheckoutApp());

class CheckoutApp extends StatelessWidget {
  const CheckoutApp({super.key});

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: kViolet,
      brightness: Brightness.dark,
    ).copyWith(primary: kViolet, secondary: kCyan, surface: kBg);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Checkout',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: kBg,
        colorScheme: scheme,
        fontFamily: 'Roboto',
      ),
      home: const CheckoutScreen(),
    );
  }
}

class _Item {
  const _Item(this.name, this.tag, this.qty, this.price);
  final String name;
  final String tag;
  final int qty;
  final int price;
}

class _Card {
  const _Card(this.brand, this.last4, this.expiry, this.tint);
  final String brand;
  final String last4;
  final String expiry;
  final Color tint;
}

const List<_Item> kItems = <_Item>[
  _Item('Nebula Runner', 'Size 42 · Black', 1, 890),
  _Item('Crew Socks 3-pack', 'White', 2, 240),
];

const List<_Card> kCards = <_Card>[
  _Card('VISA', '4242', '09 / 28', kViolet),
  _Card('MASTERCARD', '8810', '03 / 27', kCyan),
];

const int kSubtotal = 1130;
const int kDelivery = 60;
const int kPromo = 40;
const int kTotal = kSubtotal + kDelivery - kPromo;

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen>
    with SingleTickerProviderStateMixin {
  int _selected = 0;
  bool _promoApplied = false;
  bool _paying = false;
  bool _paid = false;
  late final AnimationController _intro;

  @override
  void initState() {
    super.initState();
    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
  }

  @override
  void dispose() {
    _intro.dispose();
    super.dispose();
  }

  int get _payable => kSubtotal + kDelivery - (_promoApplied ? kPromo : 0);

  void _applyPromo() {
    if (_promoApplied || _paying || _paid) return;
    setState(() => _promoApplied = true);
  }

  Future<void> _pay() async {
    if (_paying || _paid) return;
    setState(() => _paying = true);
    await Future<void>.delayed(const Duration(milliseconds: 1400));
    if (!mounted) return;
    setState(() {
      _paying = false;
      _paid = true;
    });
  }

  void _reset() {
    setState(() {
      _paid = false;
      _paying = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: Stack(
          children: <Widget>[
            _body(),
            if (_paid)
              Positioned(left: 16, right: 16, bottom: 12, child: _successSheet()),
          ],
        ),
      ),
    );
  }

  Widget _body() {
    return Column(
          children: <Widget>[
            _topBar(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _summaryCard(),
                    const SizedBox(height: 16),
                    _promoRow(),
                    const SizedBox(height: 18),
                    _sectionLabel('PAYMENT'),
                    const SizedBox(height: 10),
                    for (int i = 0; i < kCards.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _cardRow(i),
                      ),
                    const SizedBox(height: 6),
                    _addCardRow(),
                    const SizedBox(height: 18),
                    _totalsCard(),
                  ],
                ),
              ),
            ),
            _payBar(),
          ],
        );
  }

  Widget _successSheet() {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeOutCubic,
      builder: (BuildContext context, double k, Widget? child) {
        return Opacity(
          opacity: k,
          child: Transform.translate(
            offset: Offset(0, 60 * (1 - k)),
            child: child,
          ),
        );
      },
      child: GestureDetector(
        onTap: _reset,
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
          decoration: BoxDecoration(
            color: const Color(0xFF0E1A16),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: kGreen, width: 1.6),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: kGreen.withValues(alpha: 0.24),
                blurRadius: 26,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 46,
                height: 46,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFF123326),
                ),
                child: const Icon(Icons.check, size: 26, color: kGreen),
              ),
              const SizedBox(height: 12),
              const Text(
                'Payment successful',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'EGP $_payable paid with •••• ${kCards[_selected].last4}',
                style: const TextStyle(color: kMuted, fontSize: 12.5),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _topBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: Row(
        children: <Widget>[
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () {},
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: kPanel,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: kLine),
              ),
              child: const Icon(Icons.arrow_back_ios_new, size: 15,
                  color: Colors.white),
            ),
          ),
          const SizedBox(width: 12),
          const Text(
            'Checkout',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF10202A),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF1C3A48)),
            ),
            child: const Row(
              children: <Widget>[
                Icon(Icons.lock_outline, size: 12, color: kCyan),
                SizedBox(width: 5),
                Text(
                  'SECURE',
                  style: TextStyle(
                    color: kCyan,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: kMuted,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.6,
      ),
    );
  }

  Widget _summaryCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
      decoration: BoxDecoration(
        color: kPanel,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: kLine),
      ),
      child: Column(
        children: <Widget>[
          for (int i = 0; i < kItems.length; i++) _itemRow(kItems[i]),
        ],
      ),
    );
  }

  Widget _itemRow(_Item item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFF1B1430),
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: const Color(0xFF2E2350)),
            ),
            child: Center(
              child: Text(
                item.name.substring(0, 1),
                style: const TextStyle(
                  color: kViolet,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${item.tag}  ·  x${item.qty}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: kMuted, fontSize: 11.5),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'EGP ${item.price}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _promoRow() {
    return GestureDetector(
      onTap: _applyPromo,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
        padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
        decoration: BoxDecoration(
          color: _promoApplied ? const Color(0xFF1A1330) : kPanel,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _promoApplied ? kViolet : kLine,
            width: _promoApplied ? 1.6 : 1,
          ),
        ),
        child: Row(
          children: <Widget>[
            Icon(Icons.local_offer_outlined,
                size: 16, color: _promoApplied ? kViolet : kMuted),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                _promoApplied ? 'PIXEL20 applied' : 'Add a promo code',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: _promoApplied ? Colors.white : kMuted,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              _promoApplied ? '- EGP $kPromo' : 'APPLY',
              style: TextStyle(
                color: _promoApplied ? kGreen : kViolet,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cardRow(int i) {
    final _Card card = kCards[i];
    final bool on = _selected == i;
    return GestureDetector(
      onTap: () => setState(() => _selected = i),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: on ? const Color(0xFF171233) : kPanel,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: on ? kViolet : kLine, width: on ? 1.6 : 1),
          boxShadow: on
              ? <BoxShadow>[
                  BoxShadow(
                    color: kViolet.withValues(alpha: 0.28),
                    blurRadius: 18,
                    spreadRadius: 1,
                  ),
                ]
              : const <BoxShadow>[],
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 42,
              height: 30,
              decoration: BoxDecoration(
                color: card.tint.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(7),
                border: Border.all(color: card.tint.withValues(alpha: 0.5)),
              ),
              child: Center(
                child: Text(
                  card.brand == 'VISA' ? 'VISA' : 'MC',
                  style: TextStyle(
                    color: card.tint,
                    fontSize: card.brand == 'VISA' ? 11 : 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    '•••• ${card.last4}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Expires ${card.expiry}',
                    style: const TextStyle(color: kMuted, fontSize: 11.5),
                  ),
                ],
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 260),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: on ? kViolet : Colors.transparent,
                border: Border.all(color: on ? kViolet : kLine, width: 1.8),
              ),
              child: on
                  ? const Icon(Icons.check, size: 14, color: Colors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _addCardRow() {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {},
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: kLine),
        ),
        child: const Row(
          children: <Widget>[
            Icon(Icons.add, size: 16, color: kCyan),
            SizedBox(width: 10),
            Text(
              'Add a new card',
              style: TextStyle(
                color: kCyan,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _totalsCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: kPanel,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: kLine),
      ),
      child: Column(
        children: <Widget>[
          _totalRow('Subtotal', 'EGP $kSubtotal', false),
          const SizedBox(height: 8),
          _totalRow('Delivery', 'EGP $kDelivery', false),
          AnimatedSize(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOut,
            child: _promoApplied
                ? Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: _totalRow('PIXEL20', '- EGP $kPromo', true),
                  )
                : const SizedBox(width: double.infinity),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Container(height: 1, color: kLine),
          ),
          Row(
            children: <Widget>[
              const Text(
                'Total',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              if (_promoApplied)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Text(
                    'EGP ${kSubtotal + kDelivery}',
                    style: const TextStyle(
                      color: kMuted,
                      fontSize: 12.5,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                ),
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: _payable.toDouble()),
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOutCubic,
                builder: (BuildContext context, double v, Widget? child) {
                  return Text(
                    'EGP ${v.round()}',
                    style: const TextStyle(
                      color: kCyan,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.4,
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _totalRow(String label, String value, bool discount) {
    return Row(
      children: <Widget>[
        Text(
          label,
          style: TextStyle(
            color: discount ? kGreen : kMuted,
            fontSize: 12.5,
            fontWeight: discount ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            color: discount ? kGreen : const Color(0xFFD8D8E8),
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _payBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: const BoxDecoration(
        color: kBg,
        border: Border(top: BorderSide(color: kLine)),
      ),
      child: GestureDetector(
        onTap: _paid ? _reset : _pay,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          height: 56,
          decoration: BoxDecoration(
            color: _paid ? const Color(0xFF10241C) : kViolet,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: _paid ? kGreen : kViolet),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: (_paid ? kGreen : kViolet).withValues(alpha: 0.32),
                blurRadius: 22,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Center(child: _payChild()),
        ),
      ),
    );
  }

  Widget _payChild() {
    if (_paid) {
      return const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(Icons.check_circle, size: 20, color: kGreen),
          SizedBox(width: 8),
          Text(
            'Paid · tap to reset',
            style: TextStyle(
              color: kGreen,
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      );
    }
    if (_paying) {
      return const SizedBox(
        width: 22,
        height: 22,
        child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
      );
    }
    return Text(
      'Pay EGP $_payable',
      style: const TextStyle(
        color: Colors.white,
        fontSize: 15.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.3,
      ),
    );
  }
}

/// Small helper used by the header lock chip animation in later builds.
double pulseValue(double t, double period) =>
    0.5 + 0.5 * math.sin(t * 2 * math.pi / period);
