import 'package:flutter/material.dart';

import '../../core/motion/app_motion.dart';
import 'app_animated.dart';

enum AppButtonVariant { primary, secondary, outlined }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
    this.variant = AppButtonVariant.primary,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;
  final AppButtonVariant variant;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isOutlined =
        variant == AppButtonVariant.outlined ||
        variant == AppButtonVariant.secondary;

    final Widget? leading = isLoading
        ? SizedBox(
            key: const ValueKey('loading'),
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              color: isOutlined ? theme.colorScheme.primary : Colors.white,
            ),
          )
        : (icon != null
              ? Icon(icon, key: const ValueKey('icon'), size: 20)
              : null);

    final duration = AppMotion.of(context, AppMotion.fast);

    // El ícono y el spinner se intercambian con fundido + escala, y el
    // espacio que ocupan se anima para que el texto no salte.
    final content = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AnimatedSize(
          duration: duration,
          curve: AppMotion.standard,
          child: AnimatedSwitcher(
            duration: duration,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: ScaleTransition(scale: animation, child: child),
            ),
            child: leading == null
                ? const SizedBox.shrink(key: ValueKey('none'))
                : Padding(
                    key: leading.key,
                    padding: const EdgeInsets.only(right: 10),
                    child: leading,
                  ),
          ),
        ),
        Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
      ],
    );

    final enabled = !isLoading && onPressed != null;
    final button = isOutlined
        ? OutlinedButton(
            onPressed: isLoading ? null : onPressed,
            child: content,
          )
        : FilledButton(onPressed: isLoading ? null : onPressed, child: content);

    return AppPressScale(enabled: enabled, child: button);
  }
}
