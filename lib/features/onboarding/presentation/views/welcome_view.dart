import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';

import '../widgets/welcome_illustration.dart';

typedef StartOnboarding = void Function({required bool returning});

class WelcomeView extends StatelessWidget {
  const WelcomeView({super.key, required this.onStart});
  final StartOnboarding onStart;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.horizon,
        body: _WelcomeLayout(onStart),
      ),
    );
  }
}

class _WelcomeLayout extends StatelessWidget {
  const _WelcomeLayout(this.onStart);
  final StartOnboarding onStart;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;
        final wide =
            width >= 560 &&
            width > height &&
            height > MediaQuery.textScalerOf(context).scale(150);
        final top = MediaQuery.paddingOf(context).top;
        final bottom = MediaQuery.paddingOf(context).bottom;

        if (wide) {
          return Row(
            children: [
              Expanded(
                child: ClipRect(
                  child: WelcomeIllustration(top: math.max(24, top + 8)),
                ),
              ),
              Expanded(
                child: ColoredBox(
                  color: AppColors.surface,
                  child: SafeArea(
                    child: Center(
                      child: SingleChildScrollView(
                        physics: const ClampingScrollPhysics(),
                        child: _Actions(
                          onStart: onStart,
                          wide: true,
                          compact: width < 680 || height - top - bottom < 340,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        }

        // Reserve the sheet's natural height. Larger text can scroll.
        final compact = height < 700 || width < 336;
        final clearance = math.max(bottom + 12, height >= 810 ? 56.0 : 24.0);
        final sheetHeight = (compact ? 292 : 316) + clearance;
        final skyHeight = height - sheetHeight;
        return CustomScrollView(
          primary: false,
          physics: const ClampingScrollPhysics(),
          paintOrder: SliverPaintOrder.lastIsTop,
          slivers: [
            SliverToBoxAdapter(
              child: WelcomeIllustration(
                top: math.max(compact ? 24 : 44, top + 8),
                height: skyHeight,
                compact: compact,
              ),
            ),
            SliverToBoxAdapter(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: sheetHeight),
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(38),
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.only(bottom: clearance),
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: _Actions(onStart: onStart, compact: compact),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({
    required this.onStart,
    this.compact = false,
    this.wide = false,
  });
  final bool compact;
  final bool wide;
  final StartOnboarding onStart;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tight = wide && compact;
    final inset = tight ? 8.0 : AppLayout.gutter;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: AppLayout.readingWidth),
      child: SafeArea(
        top: false,
        bottom: false,
        minimum: EdgeInsets.fromLTRB(
          AppLayout.gutter,
          inset,
          AppLayout.gutter,
          wide ? inset : 0,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                'Ayo jelajahi\npulau belajar!',
                textAlign: TextAlign.center,
                style: compact ? text.headlineMedium : text.displaySmall,
              ),
            ),
            SizedBox(height: tight ? 8 : AppLayout.gap),
            Text(
              'Siapkan profil bersama orang tua.\n'
              'Lalu pilih teman dan mulai bermain!',
              textAlign: TextAlign.center,
              style: (compact ? text.bodyMedium : text.bodyLarge)?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            SizedBox(height: tight ? AppLayout.gap : AppLayout.gutter),
            FilledButton(
              clipBehavior: Clip.none,
              onPressed: () => onStart(returning: false),
              child: const Text('Mulai bersama', textAlign: TextAlign.center),
            ),
            const SizedBox(height: AppLayout.gap),
            OutlinedButton(
              clipBehavior: Clip.none,
              onPressed: () => onStart(returning: true),
              child: const Text(
                'Sudah punya akun',
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
