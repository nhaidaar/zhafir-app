import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/core/theme/app_theme.dart';
import 'package:zhafir/core/utils/screen_size.dart';
import 'package:zhafir/shared/widgets/app_badge.dart';
import 'package:zhafir/shared/widgets/round_action.dart';

double _gutter(BuildContext context) => context.tablet
    ? AppLayout.tabletGutter
    : (context.shortScreen ? 16 : AppLayout.gutter);

class LearningAppBar extends StatelessWidget {
  const LearningAppBar({super.key, required this.child, this.maxWidth});

  final Widget child;
  final double? maxWidth;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final preferred = MediaQuery.sizeOf(context).height >= 810
        ? (context.tablet ? 48.0 : 36.0)
        : 16.0;
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          _gutter(context),
          math.max(context.shortScreen ? 4 : 8, preferred - top),
          _gutter(context),
          0,
        ),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: maxWidth ?? (context.tablet ? 672 : 512),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class LearningScaffold extends StatelessWidget {
  const LearningScaffold({
    super.key,
    required this.label,
    required this.sections,
    this.trailingSliver,
    this.step,
    this.total = 4,
    this.trailing,
    this.onBack,
    this.showBack = true,
    this.header,
    this.fadeBelowHeader = false,
    this.contentKey,
    this.maxWidth,
    this.labelBackground = AppColors.lavender,
    this.labelColor = AppColors.reward,
  });

  final String label;
  final List<Widget> sections;
  final Widget? trailingSliver;
  final int? step;
  final int total;
  final Widget? trailing;
  final VoidCallback? onBack;
  final bool showBack;
  final Widget? header;
  final bool fadeBelowHeader;
  final Key? contentKey;
  final double? maxWidth;
  final Color labelBackground;
  final Color labelColor;

  @override
  Widget build(BuildContext context) {
    final tablet = context.tablet;
    final compact =
        MediaQuery.sizeOf(context).height -
            MediaQuery.viewInsetsOf(context).bottom <
        700;
    final tall =
        MediaQuery.sizeOf(context).height >= 810 &&
        MediaQuery.viewInsetsOf(context).bottom == 0;
    final insets = MediaQuery.paddingOf(context);
    final gutter = _gutter(context);
    final wideLabel =
        step == null &&
        trailing == null &&
        MediaQuery.sizeOf(context).width < 400 &&
        MediaQuery.textScalerOf(context).scale(14) > 18;
    final clearance = fadeBelowHeader ? 8.0 : 0.0;
    final gap =
        (compact ? AppLayout.gap : (tablet ? 40.0 : AppLayout.gutter)) -
        clearance;
    final bottom = math.max(
      compact ? 8.0 : 12.0,
      (tall ? (tablet ? 48 : 56) : 20) - insets.bottom,
    );
    final bar =
        header ??
        Row(
          children: [
            if (!showBack)
              const SizedBox.square(dimension: AppLayout.target)
            else
              RoundAction(
                icon: 'back',
                label: 'Kembali',
                onTap: onBack ?? () => context.pop(),
              ),
            Expanded(child: _label(context, wideLabel)),
            if (!wideLabel) trailing ?? const SizedBox(width: AppLayout.target),
          ],
        );
    final scrollView = NotificationListener<ScrollMetricsNotification>(
      onNotification: (change) {
        // A rotation can leave the caret behind the pinned bar in landscape.
        if (change.depth == 0 &&
            change.metrics.viewportDimension < 120 &&
            MediaQuery.viewInsetsOf(context).bottom > 0) {
          final focus = FocusScope.of(context).focusedChild?.context;
          if (focus != null) Scrollable.ensureVisible(focus, alignment: .5);
        }
        return false;
      },
      child: LayoutBuilder(
        builder: (context, bounds) {
          final width = maxWidth ?? (tablet ? 672.0 : 512.0);
          final side = math.max(gutter, (bounds.maxWidth - width) / 2);
          final padding = EdgeInsets.fromLTRB(side, gap, side, bottom);
          if (trailingSliver != null) {
            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: padding,
                  sliver: SliverMainAxisGroup(
                    slivers: [
                      SliverList.list(children: sections),
                      trailingSliver!,
                    ],
                  ),
                ),
              ],
            );
          }
          return SingleChildScrollView(
            padding: padding,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: math.max(0, bounds.maxHeight - gap - bottom),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                spacing: compact ? AppLayout.gap : 20,
                children: sections,
              ),
            ),
          );
        },
      ),
    );
    final content = fadeBelowHeader
        ? Stack(
            fit: StackFit.expand,
            children: [
              scrollView,
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: math.min(gap, AppLayout.gap),
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AppColors.lesson,
                          AppColors.lesson.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          )
        : scrollView;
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
          child: Column(
            children: [
              LearningAppBar(maxWidth: maxWidth, child: bar),
              if (fadeBelowHeader) SizedBox(height: clearance),
              Expanded(
                child: SafeArea(
                  top: false,
                  child: contentKey == null
                      ? content
                      : TweenAnimationBuilder<double>(
                          key: contentKey,
                          tween: Tween(begin: 0, end: 1),
                          duration: MediaQuery.disableAnimationsOf(context)
                              ? Duration.zero
                              : AppTheme.swapDuration,
                          curve: Curves.easeOutCubic,
                          child: content,
                          builder: (_, value, child) => Transform.translate(
                            offset: Offset(0, 8 * (1 - value)),
                            child: Opacity(opacity: value, child: child),
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(BuildContext context, bool wideLabel) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: step == null
          ? Center(
              child: AppBadge(
                label,
                inset: wideLabel ? 12 : 20,
                background: labelBackground,
                color: labelColor,
              ),
            )
          : Column(
              children: [
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelMedium!
                      .copyWith(color: AppColors.plum),
                ),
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
