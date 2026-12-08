import 'package:flutter/material.dart';

const Color kViolet = Color(0xFF7C4DFF);
const Color kCyan = Color(0xFF00E5FF);
const Color kDanger = Color(0xFFFF5C7A);

void main() => runApp(const SettingsApp());

class SettingsApp extends StatelessWidget {
  const SettingsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Settings',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF08080F),
        colorScheme: ColorScheme.fromSeed(
          seedColor: kViolet,
          brightness: Brightness.dark,
        ).copyWith(primary: kViolet, secondary: kCyan),
        fontFamily: 'Roboto',
      ),
      home: const SettingsScreen(),
    );
  }
}

/// Two palettes, lerped every frame by the dark mode switch.
class Skin {
  const Skin(this.bg, this.panel, this.line, this.text, this.muted, this.icon);
  final Color bg, panel, line, text, muted, icon;

  static const Skin dark = Skin(
    Color(0xFF08080F), Color(0xFF12121C), Color(0xFF26263A),
    Color(0xFFFFFFFF), Color(0xFF8C8CA6), Color(0xFF9C9CB8),
  );
  static const Skin light = Skin(
    Color(0xFFF4F4F8), Color(0xFFFFFFFF), Color(0xFFE3E3ED),
    Color(0xFF12121A), Color(0xFF71718A), Color(0xFF5A5A72),
  );

  static Skin lerp(double t) {
    return Skin(
      Color.lerp(dark.bg, light.bg, t)!,
      Color.lerp(dark.panel, light.panel, t)!,
      Color.lerp(dark.line, light.line, t)!,
      Color.lerp(dark.text, light.text, t)!,
      Color.lerp(dark.muted, light.muted, t)!,
      Color.lerp(dark.icon, light.icon, t)!,
    );
  }
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with SingleTickerProviderStateMixin {
  // 1.0 = dark, 0.0 = light. Every colour on the screen is lerped from this,
  // so flipping the switch repaints the whole page in one smooth move.
  late final AnimationController _theme;
  bool _dark = true;
  bool _notifications = false;
  bool _faceId = true;

  @override
  void initState() {
    super.initState();
    _theme = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
      value: 1,
    );
  }

  @override
  void dispose() {
    _theme.dispose();
    super.dispose();
  }

  void _toggleDark(bool on) {
    setState(() => _dark = on);
    on ? _theme.animateTo(1, curve: Curves.easeInOutCubic) : _theme.animateTo(0, curve: Curves.easeInOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF08080F),
      body: AnimatedBuilder(
        animation: _theme,
        builder: (BuildContext context, Widget? _) {
          final Skin skin = Skin.lerp(1 - _theme.value);
          return Container(
            color: skin.bg,
            child: SafeArea(
              child: Column(
                children: <Widget>[
                  _header(skin),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(18, 2, 18, 26),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          _profileCard(skin),
                          _sectionLabel('GENERAL', skin),
                          _group(skin, <Widget>[
                            _row(skin,
                                icon: Icons.dark_mode_outlined,
                                label: 'Dark mode',
                                trailing: _switch(skin, _dark,
                                    () => _toggleDark(!_dark))),
                            _row(skin,
                                icon: Icons.notifications_none,
                                label: 'Notifications',
                                trailing: _switch(skin, _notifications,
                                    () => setState(
                                        () => _notifications = !_notifications))),
                            _row(skin,
                                icon: Icons.language,
                                label: 'Language',
                                trailing: _value(skin, 'العربية', true)),
                          ]),
                          _sectionLabel('SECURITY', skin),
                          _group(skin, <Widget>[
                            _row(skin,
                                icon: Icons.face_outlined,
                                label: 'Face ID',
                                trailing: _switch(skin, _faceId,
                                    () => setState(() => _faceId = !_faceId))),
                            _row(skin,
                                icon: Icons.shield_outlined,
                                label: 'Two-factor',
                                trailing: _pill('ON')),
                            _row(skin,
                                icon: Icons.key_outlined,
                                label: 'Change password',
                                trailing: _value(skin, '', true)),
                          ]),
                          _sectionLabel('ABOUT', skin),
                          _group(skin, <Widget>[
                            _row(skin,
                                icon: Icons.info_outline,
                                label: 'Version',
                                trailing: _value(skin, '2.4.0', false)),
                            _row(skin,
                                icon: Icons.privacy_tip_outlined,
                                label: 'Privacy policy',
                                trailing: _value(skin, '', true)),
                          ]),
                          _signOut(skin),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _header(Skin skin) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 12),
      child: Row(
        children: <Widget>[
          GestureDetector(
            onTap: () {},
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: skin.panel,
                borderRadius: BorderRadius.circular(13),
                border: Border.all(color: skin.line),
              ),
              child: Icon(Icons.arrow_back_ios_new, size: 15, color: skin.text),
            ),
          ),
          const SizedBox(width: 14),
          Text(
            'Settings',
            style: TextStyle(
              color: skin.text,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: () {},
            child: Icon(Icons.search, size: 22, color: skin.muted),
          ),
        ],
      ),
    );
  }

  Widget _profileCard(Skin skin) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
        decoration: BoxDecoration(
          color: skin.panel,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: skin.line),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: kViolet.withValues(alpha: 0.18),
                border: Border.all(color: kViolet, width: 1.6),
              ),
              child: const Center(
                child: Text(
                  'SG',
                  style: TextStyle(
                    color: kViolet,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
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
                    'Shady Gamal',
                    style: TextStyle(
                      color: skin.text,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'shady@pixelcraft.dev',
                    style: TextStyle(color: skin.muted, fontSize: 11.5),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, size: 18, color: skin.muted),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String text, Skin skin) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
      child: Text(
        text,
        style: TextStyle(
          color: skin.muted,
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.6,
        ),
      ),
    );
  }

  Widget _group(Skin skin, List<Widget> rows) {
    return Container(
      decoration: BoxDecoration(
        color: skin.panel,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: skin.line),
      ),
      child: Column(
        children: <Widget>[
          for (int i = 0; i < rows.length; i++) ...<Widget>[
            rows[i],
            if (i < rows.length - 1)
              Padding(
                padding: const EdgeInsets.only(left: 50),
                child: Container(height: 1, color: skin.line),
              ),
          ],
        ],
      ),
    );
  }

  Widget _row(
    Skin skin, {
    required IconData icon,
    required String label,
    required Widget trailing,
  }) {
    return GestureDetector(
      onTap: () {},
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
        child: Row(
          children: <Widget>[
            Icon(icon, size: 18, color: skin.icon),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: skin.text,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }

  Widget _switch(Skin skin, bool on, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOut,
        width: 46,
        height: 26,
        decoration: BoxDecoration(
          color: on ? kCyan : skin.muted.withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(13),
          boxShadow: on
              ? <BoxShadow>[
                  BoxShadow(
                    color: kCyan.withValues(alpha: 0.35),
                    blurRadius: 12,
                    spreadRadius: 1,
                  ),
                ]
              : const <BoxShadow>[],
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutBack,
          alignment: on ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            margin: const EdgeInsets.all(3),
            width: 20,
            height: 20,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _pill(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: kViolet.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: kViolet.withValues(alpha: 0.7)),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: kViolet,
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  Widget _value(Skin skin, String text, bool chevron) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (text.isNotEmpty)
          Text(
            text,
            style: TextStyle(color: skin.muted, fontSize: 12.5),
          ),
        if (chevron) Icon(Icons.chevron_right, size: 18, color: skin.muted),
      ],
    );
  }

  Widget _signOut(Skin skin) {
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: GestureDetector(
        onTap: () {},
        child: Container(
          height: 50,
          decoration: BoxDecoration(
            color: kDanger.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: kDanger.withValues(alpha: 0.45)),
          ),
          child: const Center(
            child: Text(
              'Sign out',
              style: TextStyle(
                color: kDanger,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Everything on this screen is local UI state only: the switches change nothing
// on a server, there is no auth call and nothing is persisted between launches.
