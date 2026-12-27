import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

// Peela "CRIME SCENE" tape, tirchha, aur ek taraf se sarakta hua aata hai
class CrimeTape extends StatelessWidget {
  final double angle;
  final bool fromLeft;

  const CrimeTape({super.key, this.angle = -0.06, this.fromLeft = true});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1000),
      curve: Curves.easeOutCubic,
      builder: (context, v, child) => Transform.translate(
        offset: Offset((fromLeft ? -1 : 1) * width * (1 - v), 0),
        child: child,
      ),
      child: SizedBox(
        height: 40,
        child: OverflowBox(
          maxWidth: width * 1.5,
          child: Transform.rotate(
            angle: angle,
            child: Container(
              width: width * 1.5,
              height: 34,
              color: AppColors.gold,
              alignment: Alignment.center,
              child: const Text(
                'CRIME SCENE  •  DO NOT CROSS  •  CRIME SCENE  •  DO NOT CROSS  •  CRIME SCENE  •  DO NOT CROSS',
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.clip,
                style: TextStyle(
                  color: AppColors.darkBlue,
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}