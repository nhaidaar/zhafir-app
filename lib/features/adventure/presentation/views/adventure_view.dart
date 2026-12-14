import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_theme.dart';
import 'package:zhafir/shared/models/study_path.dart';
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
  });
  final int completed, earned;
  final Adventure adventure;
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
      final offset = math.min(
        (active - 1) * tile,
        scroll.position.maxScrollExtent,
      );
      if (animate && !MediaQuery.disableAnimationsOf(context)) {
        scroll.animateTo(offset, duration: jump, curve: Curves.easeInOut);
      } else {
        scroll.jumpTo(offset);
      }
    });
  }

  double get tile =>
      math.min(
        MediaQuery.sizeOf(context).width -
            MediaQuery.paddingOf(context).horizontal,
        560.0,
      ) *
      220 /
      390;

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
          label: 'Perjalananku',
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
    final text = Theme.of(context).textTheme;
    final size = MediaQuery.sizeOf(context);
    final compact =
        size.width - MediaQuery.paddingOf(context).horizontal < 320 ||
        size.height - MediaQuery.paddingOf(context).vertical < 570 ||
        MediaQuery.textScalerOf(context).scale(16) > 21;
    final level = levels[active - 1];
    if (list || compact) {
      final earned = widget.earned;
      final total = levels.fold(0, (sum, l) => sum + l.xp);
      final points = '$earned / $total XP';
      return LearningScaffold(
        label: 'Peta',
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
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      map(),
                      Positioned(
                        left: 20,
                        right: 20,
                        top: 14,
                        child: header(false),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(28),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 10,
                    children: [
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        children: [
                          pill(
                            finished
                                ? 'Semua level selesai!'
                                : 'Level $active dari ${levels.length}',
                            AppColors.lavender,
                            AppColors.reward,
                          ),
                          pill(
                            finished ? '${widget.earned} XP' : '${level.xp} XP',
                            AppColors.honey,
                            AppColors.amber,
                            icon: 'star',
                          ),
                        ],
                      ),
                      Text(level.title, style: text.headlineMedium),
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        spacing: 8,
                        children: [
                          for (final (icon, label, color) in const [
                            ('book', 'Materi', AppColors.reward),
                            ('hint', 'Latihan', AppColors.ocean),
                            ('star', 'Kuis', AppColors.success),
                          ])
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              spacing: 6,
                              children: [
                                AppIcon(icon, size: 20, color: color),
                                Text(label, style: text.bodyMedium),
                              ],
                            ),
                        ],
                      ),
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
                ),
              ],
            ),
          ),
        ),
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

  Widget map() {
    final height = visible * tile + 210;
    final text = Theme.of(context).textTheme;
    return ListView(
      controller: scroll,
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
                  height: tile * 3,
                  child: const IllustrationAsset('scenery/islands'),
                ),
              if (visible < levels.length) ...[
                const Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 168,
                  child: ColoredBox(color: AppColors.sky),
                ),
                for (int n = 0; n < 3; n++)
                  Positioned(
                    top: 126,
                    left: (n * .64 - .27) * tile,
                    width: tile * 1.1,
                    child: const IllustrationAsset('objects/cloud'),
                  ),
                Positioned(
                  top: 96,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: pill(
                      'Sampai level $visible',
                      AppColors.surface,
                      AppColors.reward,
                    ),
                  ),
                ),
              ] else
                Positioned(
                  top: 96,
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
                        children: [
                          LevelBadge(levels[i - 1], i, widget.completed + 1),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 5,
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
    );
  }

  Widget pill(String title, Color background, Color color, {String? icon}) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: ShapeDecoration(
          shape: const StadiumBorder(),
          color: background,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            if (icon != null) AppIcon(icon, size: 18, color: color),
            Text(
              title,
              style: Theme.of(context).textTheme.labelMedium!
                  .copyWith(color: color),
            ),
          ],
        ),
      );
}
