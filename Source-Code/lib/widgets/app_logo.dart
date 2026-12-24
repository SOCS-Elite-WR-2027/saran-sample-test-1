import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';

class AppLogo extends StatelessWidget {
  final double size;
  final bool inverted;

  const AppLogo({
    super.key,
    this.size = 76,
    this.inverted = false,
  });

  @override
  Widget build(BuildContext context) {
    final bg = inverted ? Colors.white : AppTheme.primaryTeal;
    final fg = inverted ? AppTheme.primaryTeal : Colors.white;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryTeal.withValues(alpha: 0.25),
            blurRadius: size * 0.25,
            offset: Offset(0, size * 0.08),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            Icons.location_on_rounded,
            size: size * 0.62,
            color: fg,
          ),
          Positioned(
            right: size * 0.17,
            top: size * 0.18,
            child: Container(
              width: size * 0.26,
              height: size * 0.26,
              decoration: BoxDecoration(
                color: AppTheme.accentCoral,
                shape: BoxShape.circle,
                border: Border.all(color: bg, width: 2),
              ),
              child: Icon(
                Icons.notifications_active_rounded,
                size: size * 0.14,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
