import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

// Poori app ke peeche ka noir background:
// manila kaghaz, police ki laal-neeli dhadakti roshni, kale kone, dhool
class NoirBackground extends StatefulWidget {
  final Widget child;

  const NoirBackground({super.key, required this.child});

  @override
  State<NoirBackground> createState() => _NoirBackgroundState();
}

class _NoirBackgroundState extends State<NoirBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Chalta hua background
        RepaintBoundary(
          child: CustomPaint(painter: _NoirPainter(_controller)),
        ),
        // Kone mein bada halka fingerprint
        const Positioned(
          right: -70,
          bottom: 30,
          child: IgnorePointer(
            child: Icon(
              Icons.fingerprint,
              size: 340,
              color: Color(0x0F000000),
            ),
          ),
        ),
        // Asli app is ke upar
        widget.child,
      ],
    );
  }
}

class _NoirPainter extends CustomPainter {
  final Animation<double> animation;

  _NoirPainter(this.animation) : super(repaint: animation);

  double _frac(double x) => x - x.floorToDouble();

  // Kone se phailti hui rangeen roshni
  void _glow(Canvas canvas, Offset center, double radius, int r, int g, int b,
      double opacity) {
    final rect = Rect.fromCircle(center: center, radius: radius);
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          Color.fromRGBO(r, g, b, opacity),
          Color.fromRGBO(r, g, b, 0),
        ],
      ).createShader(rect);
    canvas.drawCircle(center, radius, paint);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final t = animation.value;

    // 1. Manila kaghaz ka base
    canvas.drawRect(rect, Paint()..color = const Color(0xFFECE4D3));

    // 2. Halki lakeerein, jaise case board
    final grid = Paint()
      ..color = const Color(0x10000000)
      ..strokeWidth = 1;
    for (double y = 40; y < size.height; y += 40) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    // 3. Police ki laal aur neeli roshni, baari baari dhadakti hai
    final pulse = (math.sin(t * 2 * math.pi * 6) + 1) / 2;
    final radius = size.width * 1.1;
    _glow(canvas, const Offset(0, 0), radius, 214, 31, 38, 0.05 + 0.12 * pulse);
    _glow(canvas, Offset(size.width, 0), radius, 30, 80, 220,
        0.05 + 0.12 * (1 - pulse));

    // 4. Kale kone (vignette)
    final vignette = const RadialGradient(
      center: Alignment.center,
      radius: 1.0,
      colors: [Color(0x00000000), Color(0x40000000)],
      stops: [0.55, 1.0],
    ).createShader(rect);
    canvas.drawRect(rect, Paint()..shader = vignette);

    // 5. Udti hui dhool
    final dust = Paint();
    for (var i = 0; i < 22; i++) {
      final x0 = _frac(math.sin(i * 12.9898) * 43758.5453);
      final y0 = _frac(math.sin(i * 78.233) * 12345.6789);
      final r = 1.0 + _frac(math.sin(i * 3.1) * 999.0) * 1.8;
      final drift = math.sin(t * 2 * math.pi + i) * 12;
      final x = x0 * size.width + drift;
      final y = ((y0 - t) % 1.0) * size.height;
      dust.color = Color.fromRGBO(60, 45, 30, 0.10 + 0.12 * _frac(i * 0.37));
      canvas.drawCircle(Offset(x, y), r, dust);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}