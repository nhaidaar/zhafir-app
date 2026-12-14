import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_layout.dart';

abstract final class AppTheme {
  static const pressDuration = Duration(milliseconds: 100);
  static const swapDuration = Duration(milliseconds: 180);
  static const progressDuration = Duration(milliseconds: 240);
  static const rewardDuration = Duration(milliseconds: 400);
  static const lift = BoxShadow(
    color: AppColors.actionShadow,
    offset: Offset(0, 8),
    blurRadius: 20,
  );
  static const bubble = BoxShadow(
    color: AppColors.cardShadow,
    offset: Offset(0, 2),
    blurRadius: 8,
  );

  static TextStyle _type(
    double size,
    double line,
    FontWeight weight, [
    double spacing = 0,
  ]) => TextStyle(
    fontFamily: 'DM Sans',
    fontVariations: const [FontVariation.opticalSize(14)],
    fontWeight: weight,
    fontSize: size,
    height: line / size,
    letterSpacing: size * spacing / 100,
    color: AppColors.textPrimary,
  );

  static final text = TextTheme(
    displaySmall: _type(34, 42, FontWeight.w700, -2),
    headlineMedium: _type(26, 34, FontWeight.w700, -1.5),
    headlineSmall: _type(22, 32, FontWeight.w600, -.6),
    titleLarge: _type(20, 28, FontWeight.w700, -1),
    titleMedium: _type(18, 26, FontWeight.w500, -.4),
    titleSmall: _type(15, 20, FontWeight.w500),
    bodyLarge: _type(16, 24, FontWeight.w400),
    bodyMedium: _type(14, 20, FontWeight.w400),
    bodySmall: _type(12, 16, FontWeight.w500),
    labelLarge: _type(17, 24, FontWeight.w700),
    labelMedium: _type(14, 20, FontWeight.w600),
    labelSmall: _type(12, 16, FontWeight.w700, 7),
  );
  static final promptEmphasis = text.headlineSmall!.copyWith(
    fontStyle: FontStyle.italic,
  );

  static Widget _focusRing(
    BuildContext context,
    Set<WidgetState> states,
    Widget? child,
  ) {
    if (!states.contains(WidgetState.focused)) return child!;
    // Figma places a 3 px ring outside a 4 px gap.
    return Stack(
      fit: StackFit.passthrough,
      clipBehavior: Clip.none,
      children: [
        child!,
        const Positioned.fill(
          left: -7,
          top: -7,
          right: -7,
          bottom: -7,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              shape: StadiumBorder(
                side: BorderSide(color: AppColors.reward, width: 3),
              ),
            ),
          ),
        ),
      ],
    );
  }

  static final _button = ButtonStyle(
    shape: const WidgetStatePropertyAll(StadiumBorder()),
    minimumSize: const WidgetStatePropertyAll(
      Size(AppLayout.target, AppLayout.target),
    ),
    padding: const WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: 20, vertical: 14),
    ),
    textStyle: WidgetStatePropertyAll(text.labelLarge),
    animationDuration: pressDuration,
    overlayColor: const WidgetStatePropertyAll(Colors.transparent),
    backgroundBuilder: _focusRing,
  );

  static final light = ThemeData(
    fontFamily: 'DM Sans',
    pageTransitionsTheme: PageTransitionsTheme(
      builders: const PageTransitionsTheme().builders.map(
        (platform, builder) => MapEntry(platform, _AppTransitions(builder)),
      ),
    ),
    textTheme: text,
    colorScheme: const ColorScheme.light(
      primary: AppColors.primary,
      onPrimary: AppColors.surface,
      secondary: AppColors.reward,
      tertiary: AppColors.success,
      error: AppColors.retry,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      onSurfaceVariant: AppColors.textSecondary,
      outline: AppColors.divider,
      surfaceContainer: AppColors.lesson,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: _button.copyWith(
        backgroundBuilder: (context, states, child) {
          if (!states.contains(WidgetState.pressed) &&
              !states.contains(WidgetState.disabled)) {
            child = DecoratedBox(
              decoration: const ShapeDecoration(
                shape: StadiumBorder(),
                color: AppColors.primary,
                shadows: [lift],
              ),
              child: child,
            );
          }
          return _focusRing(context, states, child);
        },
        backgroundColor: const WidgetStateProperty.fromMap({
          WidgetState.disabled: AppColors.divider,
          WidgetState.pressed: AppColors.primaryPressed,
          WidgetState.any: AppColors.primary,
        }),
        foregroundColor: const WidgetStateProperty.fromMap({
          WidgetState.disabled: AppColors.textSecondary,
          WidgetState.any: AppColors.surface,
        }),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: _button.copyWith(
        side: const WidgetStateProperty.fromMap({
          WidgetState.disabled: BorderSide(
            color: AppColors.disabledBorder,
            width: 2,
          ),
          WidgetState.pressed: BorderSide(
            color: AppColors.primaryPressed,
            width: 2,
          ),
          WidgetState.any: BorderSide(color: AppColors.primary, width: 2),
        }),
        backgroundColor: const WidgetStateProperty.fromMap({
          WidgetState.pressed: AppColors.outlinePressed,
          WidgetState.any: AppColors.surface,
        }),
        foregroundColor: const WidgetStateProperty.fromMap({
          WidgetState.disabled: AppColors.textSecondary,
          WidgetState.pressed: AppColors.primaryPressed,
          WidgetState.any: AppColors.primary,
        }),
      ),
    ),
  );
}

class _AppTransitions extends PageTransitionsBuilder {
  const _AppTransitions(this.platform);

  final PageTransitionsBuilder platform;

  @override
  DelegatedTransitionBuilder? get delegatedTransition =>
      platform.delegatedTransition;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 320);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 260);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    // Leave the native edge swipe and Android predictive back gesture in place.
    final instant =
        MediaQuery.disableAnimationsOf(context) && !route.popGestureInProgress;
    return platform.buildTransitions(
      route,
      context,
      instant ? kAlwaysCompleteAnimation : animation,
      instant ? kAlwaysDismissedAnimation : secondaryAnimation,
      child,
    );
  }
}
