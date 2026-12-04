import 'package:flutter/material.dart';

void main() => runApp(const ParallaxScrollApp());

class ParallaxScrollApp extends StatelessWidget {
  const ParallaxScrollApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        scaffoldBackgroundColor: const Color(0xFF08080F),
      ),
      home: const ParallaxGalleryPage(),
    );
  }
}

class GalleryItem {
  final String title;
  final String subtitle;
  final List<Color> colors;

  const GalleryItem(this.title, this.subtitle, this.colors);
}

const items = <GalleryItem>[
  GalleryItem('Violet Dunes', 'Layer 1', [Color(0xFF7C4DFF), Color(0xFF311B92)]),
  GalleryItem('Neon Lagoon', 'Layer 2', [Color(0xFF00E5FF), Color(0xFF006064)]),
  GalleryItem('Sunset Wave', 'Layer 3', [Color(0xFFFF6D00), Color(0xFF7C4DFF)]),
  GalleryItem('Midnight City', 'Layer 4', [Color(0xFF536DFE), Color(0xFF08080F)]),
  GalleryItem('Aurora Sky', 'Layer 5', [Color(0xFF00E5FF), Color(0xFF7C4DFF)]),
  GalleryItem('Crimson Peak', 'Layer 6', [Color(0xFFFF5252), Color(0xFF311B92)]),
];

class ParallaxGalleryPage extends StatefulWidget {
  const ParallaxGalleryPage({super.key});

  @override
  State<ParallaxGalleryPage> createState() => _ParallaxGalleryPageState();
}

class _ParallaxGalleryPageState extends State<ParallaxGalleryPage> {
  final ScrollController _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView.builder(
          controller: _controller,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          itemCount: items.length,
          itemBuilder: (context, index) {
            return AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return ParallaxCard(
                  item: items[index],
                  scrollableContext: context,
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class ParallaxCard extends StatelessWidget {
  final GalleryItem item;
  final BuildContext scrollableContext;

  const ParallaxCard({
    super.key,
    required this.item,
    required this.scrollableContext,
  });

  double _parallaxAlignment(BuildContext context) {
    final box = context.findRenderObject() as RenderBox?;
    final scrollBox = Scrollable.of(scrollableContext).context.findRenderObject() as RenderBox?;
    if (box == null || scrollBox == null || !box.attached) return 0;

    final cardCenter = box.localToGlobal(box.size.center(Offset.zero), ancestor: scrollBox).dy;
    final viewportHeight = scrollBox.size.height;
    final progress = (cardCenter / viewportHeight) * 2 - 1;
    return progress.clamp(-1.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final alignment = _parallaxAlignment(context);

    return Container(
      height: 240,
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: item.colors.first.withOpacity(0.35),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // The background layer is taller than the card and
            // slides inside it while scrolling: the parallax trick.
            Align(
              alignment: Alignment(0, alignment),
              child: FractionallySizedBox(
                heightFactor: 1.4,
                widthFactor: 1.0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: item.colors,
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.subtitle,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
