import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/core/theme/app_theme.dart';
import 'package:zhafir/core/utils/screen_size.dart';
import 'package:zhafir/shared/models/study_path.dart';
import 'package:zhafir/shared/widgets/app_badge.dart';
import 'package:zhafir/shared/widgets/app_icon.dart';
import 'package:zhafir/shared/widgets/choice_card.dart';
import 'package:zhafir/shared/widgets/info_card.dart';
import 'package:zhafir/shared/widgets/heading.dart';
import 'package:zhafir/shared/widgets/illustration_asset.dart';
import 'package:zhafir/shared/widgets/learning_scaffold.dart';
import 'package:zhafir/shared/widgets/meadow_illustration.dart';
import 'package:zhafir/shared/widgets/primary_action.dart';
import 'package:zhafir/shared/widgets/round_action.dart';

import '../widgets/level_badge.dart';

class AdventureView extends StatefulWidget {
  const AdventureView({
    super.key,
    required this.adventure,
    required this.completed,
    required this.earned,
    this.backLabel = 'Perjalananku',
  });
  final int completed, earned;
  final Adventure adventure;
  final String backLabel;
  @override
  State<AdventureView> createState() => _AdventureViewState();
}

class _AdventureViewState extends State<AdventureView> {
  bool list = false;
  int get active => math.min(levels.length, widget.completed + 1);
  bool get finished => widget.completed == levels.length;
  Adventure get game => widget.adventure;
  List<Level> get levels => game.path.levels;
  int get visible => math.min(levels.length, active + 4);
  final scroll = ScrollController(keepScrollOffset: false);
  static const jump = Duration(milliseconds: 600);

  void focusLevel({bool animate = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !scroll.hasClients) return;
      final target = split
          ? stop(active).dy - scroll.position.viewportDimension / 2
          : (active - 1) * tile;
      final offset = target.clamp(0.0, scroll.position.maxScrollExtent);
      if (animate && !MediaQuery.disableAnimationsOf(context)) {
        scroll.animateTo(offset, duration: jump, curve: Curves.easeInOut);
      } else {
        scroll.jumpTo(offset);
      }
    });
  }

  static const tabletWidth = 984.0;
  double get safeWidth =>
      MediaQuery.sizeOf(context).width -
      MediaQuery.paddingOf(context).horizontal;
  bool get split => context.tablet && safeWidth >= 720;
  double get mapWidth {
    if (!split) return MediaQuery.sizeOf(context).width;
    final width = math.min(tabletWidth, safeWidth - AppLayout.tabletGutter * 2);
    return (width - AppLayout.gutter) * .6;
  }

  double get tile => mapWidth * 220 / 390;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    focusLevel();
  }

  @override
  void didUpdateWidget(AdventureView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.completed != widget.completed) focusLevel(animate: true);
  }

  void toggleList() {
    setState(() => list = !list);
    if (!list) focusLevel();
  }

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  void open(int number) {
    if (number > active) {
      showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Level terkunci'),
          content: Text('Selesaikan level ${number - 1} dulu, ya.'),
          actions: [
            TextButton(
              onPressed: () => context.pop(),
              child: const Text('Kembali'),
            ),
          ],
        ),
      );
    } else {
      context.push('/level', extra: (game: game, number: number));
    }
  }

  Widget header(bool showList, {bool compact = false}) {
    final text = Theme.of(context).textTheme;
    return Row(
      spacing: 12,
      children: [
        RoundAction(
          icon: 'trail',
          label: widget.backLabel,
          onTap: () => context.pop(),
        ),
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(28),
            ),
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [
                Text(
                  game.path.topic?.name ?? game.path.subject,
                  style: text.labelLarge,
                  textAlign: TextAlign.center,
                ),
                Text('Kelas ${game.child.grade}', style: text.bodySmall),
              ],
            ),
          ),
        ),
        if (compact)
          const SizedBox(width: 56)
        else
          RoundAction(
            icon: showList ? 'explore' : 'list',
            label: showList ? 'Lihat peta' : 'Daftar level',
            onTap: toggleList,
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final compact =
        safeWidth < 320 ||
        size.height - MediaQuery.paddingOf(context).vertical < 570 ||
        MediaQuery.textScalerOf(context).scale(16) > 21;
    if (compact) return levelList(compact: true);
    return AnimatedSwitcher(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppTheme.swapDuration,
      switchInCurve: Curves.easeOut,
      layoutBuilder: (current, previous) => Stack(
        fit: StackFit.expand,
        children: [
          // A quick second tap must not leave two maps on the scroll controller.
          if (previous.isNotEmpty) previous.last,
          ?current,
        ],
      ),
      child: list ? levelList() : islandView(),
    );
  }

  Widget levelList({bool compact = false}) {
    final text = Theme.of(context).textTheme;
    final earned = widget.earned;
    final total = levels.fold(0, (sum, l) => sum + l.xp);
    final points = '$earned / $total XP';
    return LearningScaffold(
      key: const ValueKey('level-list'),
      label: 'Peta',
      maxWidth: split ? tabletWidth : null,
      header: header(true, compact: compact),
      sections: [
        const Heading('Daftar level', start: true),
        if (compact)
          Text('Poin di peta ini · $points')
        else
          MeadowIllustration(
            height: 156,
            sky: AppColors.sky,
            children: [
              Art('characters/${game.child.companion.name}-read', 26, 2, 144),
              Positioned(
                left: 154,
                right: 12,
                top: 37,
                child: Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  elevation: 0,
                  color: AppColors.surface,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        Text('Poin di peta ini', style: text.bodyMedium),
                        Text(
                          points,
                          style: text.labelLarge!.copyWith(
                            color: AppColors.amber,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        for (int i = 1; i <= visible; i++)
          ChoiceCard(
            onTap: () => open(i),
            child: Row(
              spacing: 10,
              children: [
                LevelBadge(levels[i - 1], i, widget.completed + 1),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Level $i · ${levels[i - 1].xp} XP',
                        style: text.bodyMedium,
                      ),
                      Text(levels[i - 1].title, style: text.labelLarge),
                      Text(status(i), style: text.bodySmall),
                    ],
                  ),
                ),
                if (!compact) const AppIcon('next', color: AppColors.reward),
              ],
            ),
          ),
        if (visible < levels.length)
          Text('Sampai level $visible', textAlign: TextAlign.center),
        if (!compact)
          const InfoCard(
            icon: 'explore',
            title: 'Pilih cara belajarmu',
            description: 'Buka level di sini atau lewat peta.',
            background: AppColors.blossom,
            color: AppColors.plum,
          ),
        if (!compact)
          TextButton(onPressed: toggleList, child: const Text('Lihat peta')),
      ],
    );
  }

  Widget islandView() {
    final islands = LayoutBuilder(builder: map);
    final bar = LearningAppBar(
      maxWidth: split ? tabletWidth : null,
      child: header(false),
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: split ? AppColors.lesson : AppColors.mapWater,
        body: split
            ? Column(
                children: [
                  bar,
                  Expanded(
                    child: SafeArea(
                      top: false,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppLayout.tabletGutter,
                          vertical: AppLayout.gutter,
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: tabletWidth,
                            ),
                            child: Row(
                              spacing: AppLayout.gutter,
                              children: [
                                SizedBox(
                                  width: mapWidth,
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(28),
                                    child: islands,
                                  ),
                                ),
                                Expanded(
                                  child: SingleChildScrollView(
                                    child: summary(),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              )
            : Stack(
                children: [
                  Column(
                    children: [
                      Expanded(
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            // The scenery continues behind the sheet's rounded corners.
                            Positioned.fill(bottom: -28, child: islands),
                          ],
                        ),
                      ),
                      summary(),
                    ],
                  ),
                  bar,
                ],
              ),
      ),
    );
  }

  Widget summary() {
    final level = levels[active - 1];
    final text = Theme.of(context).textTheme;
    final compact = context.shortScreen;
    final gutter = compact
        ? 16.0
        : split
        ? 20.0
        : AppLayout.gutter;
    final bottom = math.max(
      compact ? 16.0 : 32.0,
      MediaQuery.paddingOf(context).bottom + 12,
    );
    return Container(
      padding: EdgeInsets.fromLTRB(
        gutter,
        gutter,
        gutter,
        split ? gutter : bottom,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: split
            ? BorderRadius.circular(28)
            : const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: split ? const [AppTheme.bubble] : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (split) ...[
            MeadowIllustration(
              height: 210,
              children: [
                Art('characters/${game.child.companion.name}-wave', 71, 5, 200),
                const Art('objects/sparkle', 250, 32, 22),
              ],
            ),
            const SizedBox(height: 20),
          ],
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 8,
            spacing: 8,
            children: [
              AppBadge(
                finished
                    ? 'Semua level selesai!'
                    : split
                    ? 'Level $active'
                    : 'Level $active dari ${levels.length}',
              ),
              AppBadge.xp(finished ? widget.earned : level.xp),
            ],
          ),
          const SizedBox(height: 12),
          Text(level.title, style: text.headlineMedium),
          SizedBox(height: split ? 20 : 8),
          LayoutBuilder(
            builder: (context, bounds) {
              final roomy =
                  !split &&
                  bounds.maxWidth >=
                      MediaQuery.textScalerOf(context).scale(300);
              return Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                runSpacing: split ? 20 : 8,
                children: [
                  for (final (icon, label, color) in const [
                    ('book', 'Materi', AppColors.reward),
                    ('hint', 'Latihan', AppColors.ocean),
                    ('star', 'Kuis', AppColors.success),
                  ]) ...[
                    if (roomy && icon != 'book')
                      const AppIcon(
                        'next',
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                    Row(
                      mainAxisSize: split ? MainAxisSize.max : MainAxisSize.min,
                      spacing: 8,
                      children: [
                        AppIcon(icon, size: 22, color: color),
                        Text(
                          label,
                          style:
                              (split
                                      ? text.labelLarge
                                      : roomy
                                      ? text.bodyLarge
                                      : text.bodyMedium)!
                                  .copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ],
                ],
              );
            },
          ),
          SizedBox(height: compact ? 12 : 20),
          PrimaryAction(
            finished
                ? 'Lihat hasil'
                : active == 1
                ? 'Mulai level 1'
                : 'Lanjutkan',
            onTap: () => open(active),
          ),
        ],
      ),
    );
  }

  String status(int number) => number <= widget.completed
      ? 'Selesai'
      : number == active
      ? 'Aktif'
      : 'Terkunci';

  // Each 390 × 660 island has three stops, counted from the bottom.
  Offset stop(int number) {
    final i = number - 1;
    return Offset(i % 3 == 1 ? 145 : 222, 128 + i * 220.0) * (tile / 220);
  }

  Widget map(BuildContext context, BoxConstraints bounds) {
    final boundary = split
        ? 24.0
        : math.max(36.0, MediaQuery.paddingOf(context).top + 8) + 88;
    final height = math.max(
      bounds.maxHeight,
      stop(visible).dy + boundary + (visible < levels.length ? 176 : 136),
    );
    final text = Theme.of(context).textTheme;
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(overscroll: false),
      child: ListView(
        controller: scroll,
        padding: EdgeInsets.zero,
        physics: const ClampingScrollPhysics(),
        reverse: true,
        children: [
          SizedBox(
            height: height,
            child: Stack(
              children: [
                for (var i = 0; i * tile * 3 < height; i++)
                  Positioned(
                    bottom: i * tile * 3,
                    left: 0,
                    right: 0,
                    // Cover fractional pixels where two copies of the SVG meet.
                    height: tile * 3 + 1,
                    child: SvgPicture.asset(
                      'assets/scenery/islands.svg',
                      fit: BoxFit.fill,
                      excludeFromSemantics: true,
                    ),
                  ),
                if (visible < levels.length) ...[
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: boundary + 72,
                    child: const ColoredBox(color: AppColors.sky),
                  ),
                  for (int n = 0; n < 3; n++)
                    Positioned(
                      top: boundary + 30,
                      left: (n * .64 - .27) * tile,
                      width: tile * 1.1,
                      child: const IllustrationAsset('objects/cloud'),
                    ),
                  Positioned(
                    top: boundary,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: AppBadge(
                        'Sampai level $visible',
                        background: AppColors.surface,
                      ),
                    ),
                  ),
                ] else
                  Positioned(
                    bottom: stop(visible).dy + 62,
                    left: 0,
                    right: 0,
                    height: 74,
                    child: const IllustrationAsset('objects/medal'),
                  ),
                for (int i = 1; i <= visible; i++)
                  Positioned(
                    bottom: stop(i).dy - 72,
                    left: stop(i).dx - 82,
                    width: 164,
                    child: Semantics(
                      button: true,
                      label:
                          'Level $i, ${levels[i - 1].title}, ${status(i).toLowerCase()}',
                      excludeSemantics: true,
                      onTap: () => open(i),
                      child: InkWell(
                        onTap: () => open(i),
                        child: Column(
                          spacing: 4,
                          children: [
                            LevelBadge(levels[i - 1], i, widget.completed + 1),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: const [AppTheme.bubble],
                              ),
                              child: Text(
                                levels[i - 1].title,
                                textAlign: TextAlign.center,
                                style: text.labelMedium,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                TweenAnimationBuilder<double>(
                  tween: Tween(end: active.toDouble()),
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 900),
                  builder: (context, value, _) {
                    final t = (value - active).abs();
                    final pose = t == 0
                        ? 'idle'
                        : t < .34
                        ? 'land'
                        : 'jump';
                    Offset position(int n) =>
                        stop(n) + Offset(n % 3 == 2 ? 46 : -126, -40);
                    final start = value < active ? value.floor() : value.ceil();
                    final fraction = (1 - t).clamp(0.0, 1.0 / 1.5) * 1.5;
                    final p = Offset.lerp(
                      position(start),
                      position(active),
                      Curves.easeInOut.transform(fraction),
                    )!;
                    return Positioned(
                      left: p.dx,
                      bottom: p.dy + 32 * math.sin(math.pi * fraction),
                      width: 80,
                      child: IgnorePointer(
                        child: IllustrationAsset(
                          'characters/${game.child.companion.name}-$pose',
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
