import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/features/family/domain/family_repository.dart';
import 'package:zhafir/shared/models/child_profile.dart';
import 'package:zhafir/shared/widgets/choice_grid.dart';
import 'package:zhafir/shared/widgets/heading.dart';
import 'package:zhafir/shared/widgets/illustration_asset.dart';
import 'package:zhafir/shared/widgets/learning_scaffold.dart';
import 'package:zhafir/shared/widgets/primary_action.dart';

import '../view_models/rewards_controller.dart';
import '../widgets/dressed_companion.dart';

class ShopView extends ConsumerStatefulWidget {
  const ShopView({super.key, required this.profile});
  final ChildProfile profile;

  @override
  ConsumerState<ShopView> createState() => _ShopViewState();
}

class _ShopViewState extends ConsumerState<ShopView> {
  bool buying = false;
  String? message;
  Object get child => widget.profile.id;

  Future<void> buy(String item, int price) async {
    if (buying) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => Dialog(
        insetPadding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppLayout.gap,
            children: [
              Heading('Beli ${accessories[item]}?'),
              SizedBox(
                height: 148,
                child: DressedCompanion(widget.profile.companion, item),
              ),
              Text(
                'Koinmu akan berkurang $price. Kamu bisa memakai ${accessories[item]} ini kapan saja.',
              ),
              PrimaryAction(
                'Gunakan $price koin',
                onTap: () => Navigator.pop(context, true),
              ),
              OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Batal'),
              ),
            ],
          ),
        ),
      ),
    );
    if (confirmed != true || !mounted || buying) return;
    setState(() {
      buying = true;
      message = null;
    });
    try {
      await ref.read(rewardsControllerProvider.notifier).buy(child, (
        item: item,
        price: price,
      ));
    } on FamilyError catch (error) {
      if (!mounted) return;
      message = error == FamilyError.conflict
          ? 'Koin atau harga berubah. Periksa lagi sebelum membeli.'
          : 'Pembelian belum bisa dipastikan. Coba lagi saat ada internet.';
      ref.invalidate(rewardSyncProvider(child));
    } finally {
      if (mounted) setState(() => buying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sync = ref.watch(rewardSyncProvider(child));
    final rewards = ref.watch(rewardsProvider(child));
    final equipped = ref.watch(rewardsControllerProvider)[child]?.equipped;
    final text = Theme.of(context).textTheme;
    final large = MediaQuery.textScalerOf(context).scale(16) > 21;
    return LearningScaffold(
      label: 'Kemajuanku',
      sections: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppLayout.gap,
          children: [
            const Heading('Toko aksesori', start: true),
            Container(
              decoration: BoxDecoration(
                color: AppColors.honey,
                borderRadius: BorderRadius.circular(24),
              ),
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  SizedBox(
                    height: 136,
                    child: DressedCompanion(widget.profile.companion, equipped),
                  ),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    children: [
                      const SizedBox.square(
                        dimension: 32,
                        child: IllustrationAsset('rewards/coin'),
                      ),
                      Text('${rewards.balance} koin', style: text.titleLarge),
                    ],
                  ),
                ],
              ),
            ),
            const Text(
              'Kamu mendapat koin saat pertama kali menyelesaikan level.',
            ),
            if (sync.isLoading || buying)
              const LinearProgressIndicator(semanticsLabel: 'Memeriksa koin'),
            if (message != null || sync.hasError)
              Semantics(
                liveRegion: true,
                child: Text(
                  message ?? 'Sambungkan ke internet untuk membeli. Aksesori milikmu tetap bisa dipakai.',
                ),
              ),
            if (sync.hasError)
              OutlinedButton(
                onPressed: () {
                  setState(() => message = null);
                  ref.invalidate(rewardSyncProvider(child));
                },
                child: const Text('Coba lagi'),
              ),
            ChoiceGrid(
              columns: !large && MediaQuery.sizeOf(context).width >= 768
                  ? 3
                  : 1,
              children: [
                for (final item in accessories.keys)
                  if (rewards.prices[item] case final price?)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: equipped == item
                            ? AppColors.mint
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: AppColors.divider),
                      ),
                      child: Column(
                        spacing: AppLayout.gap,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            height: 56,
                            child: IllustrationAsset('rewards/$item'),
                          ),
                          if (rewards.owned.contains(item))
                            OutlinedButton(
                              onPressed: () => ref
                                  .read(rewardsControllerProvider.notifier)
                                  .equip(child, equipped == item ? null : item),
                              child: Text(
                                '${equipped == item ? 'Lepas' : 'Pakai'} ${accessories[item]}',
                              ),
                            )
                          else ...[
                            Text(
                              'Harga $price koin',
                              textAlign: TextAlign.center,
                            ),
                            FilledButton(
                              onPressed:
                                  buying ||
                                      sync.isLoading ||
                                      sync.hasError ||
                                      rewards.balance < price
                                  ? null
                                  : () => buy(item, price),
                              child: Text('Beli ${accessories[item]}'),
                            ),
                          ],
                        ],
                      ),
                    ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
