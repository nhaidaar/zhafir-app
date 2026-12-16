import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/core/theme/app_theme.dart';
import 'package:zhafir/core/utils/screen_size.dart';
import 'package:zhafir/shared/widgets/app_icon.dart';

class PinIndicator extends StatelessWidget {
  const PinIndicator({
    super.key,
    required this.count,
    required this.error,
    required this.locked,
  });

  final int count;
  final bool error, locked;

  @override
  Widget build(BuildContext context) {
    final color = locked
        ? AppColors.disabledBorder
        : error
        ? AppColors.retry
        : AppColors.reward;
    final shake = error && !locked && !MediaQuery.disableAnimationsOf(context);
    return Semantics(
      label: '$count dari 6 angka terisi',
      liveRegion: true,
      child: TweenAnimationBuilder<double>(
        key: ValueKey(shake),
        duration: shake ? AppTheme.progressDuration : Duration.zero,
        tween: Tween(begin: 0, end: 1),
        builder: (_, t, child) => Transform.translate(
          offset: Offset(6 * math.sin(t * 4 * math.pi) * (1 - t), 0),
          child: child,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 16,
          children: [
            for (var i = 0; i < 6; i++)
              Container(
                height: 16,
                width: 16,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: color, width: 2),
                  color: i < count ? color : AppColors.surface,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class PinKeypad extends StatelessWidget {
  const PinKeypad({
    super.key,
    required this.onDigit,
    required this.onDelete,
    required this.enabled,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onDelete;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Focus(
      autofocus: true,
      onKeyEvent: (_, event) {
        if (!enabled || event is! KeyDownEvent) return KeyEventResult.ignored;
        final char = event.character;
        if (event.logicalKey == LogicalKeyboardKey.backspace) {
          onDelete();
        } else if (char != null && RegExp(r'^[0-9]$').hasMatch(char)) {
          onDigit(char);
        } else {
          return KeyEventResult.ignored;
        }
        return KeyEventResult.handled;
      },
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 330),
          child: Column(
            spacing: AppLayout.gap,
            children: [
              for (final row in const ['123', '456', '789', ' 0<'])
                Row(
                  spacing: AppLayout.gap,
                  children: [
                    for (final digit in row.split(''))
                      Expanded(
                        child: digit == ' '
                            ? const SizedBox.shrink()
                            : _key(context, digit),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _key(BuildContext context, String digit) {
    final delete = digit == '<';
    return Opacity(
      opacity: enabled ? 1 : .42,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [AppTheme.bubble],
        ),
        child: OutlinedButton(
          onPressed: !enabled
              ? null
              : delete
              ? onDelete
              : () => onDigit(digit),
          style:
              OutlinedButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: Size(0, context.shortScreen ? 56 : 64),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                ),
                textStyle: Theme.of(context).textTheme.headlineMedium,
              ).copyWith(
                side: WidgetStateProperty.fromMap({
                  WidgetState.pressed: const BorderSide(
                    color: AppColors.reward,
                    width: 2,
                  ),
                  WidgetState.any: delete
                      ? BorderSide.none
                      : const BorderSide(color: AppColors.divider),
                }),
                foregroundColor: const WidgetStateProperty.fromMap({
                  WidgetState.pressed: AppColors.reward,
                  WidgetState.any: AppColors.textPrimary,
                }),
                backgroundColor: WidgetStateProperty.fromMap({
                  WidgetState.pressed: AppColors.lavender,
                  WidgetState.any: delete
                      ? AppColors.lavender
                      : AppColors.surface,
                }),
              ),
          child: delete
              ? Semantics(
                  label: 'Hapus satu angka',
                  child: const AppIcon(
                    'backspace',
                    size: 28,
                    color: AppColors.reward,
                  ),
                )
              : Text(digit),
        ),
      ),
    );
  }
}
