import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/core/utils/screen_size.dart';
import 'package:zhafir/shared/widgets/round_action.dart';

class LearningScaffold extends StatelessWidget {
  const LearningScaffold({
    super.key,
    required this.label,
    required this.sections,
    this.step,
    this.total = 4,
    this.trailing,
    this.onBack,
    this.header,
    this.maxWidth,
    this.labelBackground = AppColors.lavender,
    this.labelColor = AppColors.reward,
  });

  final String label;
  final List<Widget> sections;
  final int? step;
  final int total;
  final Widget? trailing;
  final VoidCallback? onBack;
  final Widget? header;
  final double? maxWidth;
  final Color labelBackground;
  final Color labelColor;

  @override
  Widget build(BuildContext context) {
    final tablet = context.tablet;
    final compact = context.shortScreen;
    final tall =
        MediaQuery.sizeOf(context).height >= 810 &&
        MediaQuery.viewInsetsOf(context).bottom == 0;
    final insets = MediaQuery.paddingOf(context);
    final gutter = tablet
        ? AppLayout.tabletGutter
        : (compact ? 16.0 : AppLayout.gutter);
    final top = math.max(
      compact ? 4.0 : 8.0,
      (tall ? (tablet ? 48 : 36) : 16) - insets.top,
    );
    final bottom = math.max(
      compact ? 8.0 : 12.0,
      (tall ? (tablet ? 48 : 56) : 20) - insets.bottom,
    );
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      spacing: compact ? AppLayout.gap : 20,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: compact
              ? AppLayout.gap
              : tablet
              ? 40
              : AppLayout.gutter,
          children: [
            header ??
                Row(
                  children: [
                    RoundAction(
                      icon: 'back',
                      label: 'Kembali',
                      onTap: onBack ?? () => context.pop(),
                    ),
                    Expanded(child: _label(context)),
                    trailing ?? const SizedBox(width: AppLayout.target),
                  ],
                ),
            sections.first,
          ],
        ),
        ...sections.skip(1),
      ],
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.lesson, AppColors.surface],
            ),
          ),
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, bounds) => SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(gutter, top, gutter, bottom),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: math.max(0, bounds.maxHeight - top - bottom),
                      maxWidth: maxWidth ?? (tablet ? 672 : 512),
                    ),
                    child: content,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(BuildContext context) {
    final title = Text(
      label,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.labelMedium!
          .copyWith(color: step == null ? labelColor : AppColors.plum),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: step == null
          ? Center(
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  shape: const StadiumBorder(),
                  color: labelBackground,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  child: title,
                ),
              ),
            )
          : Column(
              children: [
                title,
                const SizedBox(height: 8),
                Semantics(
                  label: 'Langkah $step dari $total',
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: total == 2 ? 228 : 152,
                    ),
                    child: Row(
                      spacing: 8,
                      children: [
                        for (int i = 1; i <= total; i++)
                          Expanded(
                            child: Container(
                              height: 8,
                              decoration: ShapeDecoration(
                                shape: const StadiumBorder(),
                                color: i <= step!
                                    ? AppColors.orchid
                                    : AppColors.lilac,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
