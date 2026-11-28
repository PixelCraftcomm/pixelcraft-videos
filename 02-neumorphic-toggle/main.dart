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
      home: const Scaffold(body: Center(child: NeuToggle())),
    );
  }
}

class NeuToggle extends StatefulWidget {
  const NeuToggle({super.key});

  @override
  State<NeuToggle> createState() => _NeuToggleState();
}

class _NeuToggleState extends State<NeuToggle> {
  bool on = false;

  @override
  Widget build(BuildContext context) {
    const base = Color(0xFF12121C);
    return GestureDetector(
      onTap: () => setState(() => on = !on),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
        width: 220,
        height: 110,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: base,
          borderRadius: BorderRadius.circular(55),
          // two opposite shadows = the neumorphic secret
          boxShadow: const [
            BoxShadow(
                color: Color(0xFF000000),
                offset: Offset(8, 8),
                blurRadius: 18),
            BoxShadow(
                color: Color(0xFF242436),
                offset: Offset(-8, -8),
                blurRadius: 18),
          ],
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOutBack,
          alignment: on ? Alignment.centerRight : Alignment.centerLeft,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: on
                    ? const [Color(0xFF00E5FF), Color(0xFF7C4DFF)]
                    : const [Color(0xFF2A2A3E), Color(0xFF14141F)],
              ),
              boxShadow: [
                BoxShadow(
                  color: on
                      ? const Color(0xFF7C4DFF).withOpacity(0.7)
                      : Colors.black54,
                  blurRadius: on ? 28 : 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(Icons.power_settings_new,
                color: on ? Colors.white : Colors.white38, size: 40),
          ),
        ),
      ),
    );
  }
}
