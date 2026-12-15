import 'package:material_ui/material_ui.dart';

class FadeSlide extends StatelessWidget {
  final Widget child;
  final int ms; // animation kitni der chalegi

  const FadeSlide({super.key, required this.child, this.ms = 600});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: ms),
      curve: Curves.easeOut,
      child: child,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 30 * (1 - value)),
            child: child,
          ),
        );
      },
    );
  }
}