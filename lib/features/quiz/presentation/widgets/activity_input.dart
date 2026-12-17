import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/utils/screen_size.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/features/quiz/domain/quiz.dart';
import 'package:zhafir/shared/widgets/choice_card.dart';
import 'package:zhafir/shared/widgets/illustration_asset.dart';

class ActivityInput extends StatelessWidget {
  const ActivityInput({
    super.key,
    required this.item,
    required this.value,
    required this.onChanged,
  });

  final DrawnQuestion item;
  final List<String> value;
  final ValueChanged<List<String>> onChanged;

  void toggle(String option) {
    final next = [...value];
    if (!next.remove(option)) next.add(option);
    onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final q = item.question;
    final text = Theme.of(context).textTheme;
    if (q.isSequence) return _sequence(text);
    if (q.type == ActivityType.counting) {
      return Column(
        spacing: AppLayout.gap,
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppLayout.gap,
            runSpacing: AppLayout.gap,
            children: [
              for (final id in item.choices)
                Semantics(
                  label: 'Gambar $id',
                  child: SizedBox.square(
                    dimension: 80,
                    child: ChoiceCard(
                      selected: value.contains(id),
                      onTap: () => toggle(id),
                      child: IllustrationAsset(q.images['item']!),
                    ),
                  ),
                ),
            ],
          ),
          Semantics(
            liveRegion: true,
            child: Text('Terpilih ${value.length}', style: text.titleLarge),
          ),
        ],
      );
    }
    if (q.type == ActivityType.fillBlank && q.mode != BlankMode.bank) {
      final numeric = q.mode == BlankMode.number || q.mode == BlankMode.decimal;
      return TextFormField(
        initialValue: value.firstOrNull,
        keyboardType: numeric
            ? TextInputType.numberWithOptions(
                decimal: q.mode == BlankMode.decimal,
                signed: true,
              )
            : TextInputType.text,
        textInputAction: TextInputAction.done,
        autocorrect: false,
        enableSuggestions: false,
        style: text.titleLarge,
        decoration: InputDecoration(
          labelText: 'Jawabanmu',
          filled: true,
          fillColor: AppColors.surface,
          errorText:
              value.isNotEmpty && value.first.length > Question.maxAnswerLength
              ? 'Jawaban terlalu panjang. Coba persingkat, ya.'
              : numeric &&
                    value.isNotEmpty &&
                    value.first.isNotEmpty &&
                    !q.canSubmit(value)
              ? 'Tulis dengan angka, ya.'
              : null,
          errorMaxLines: 3,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
        ),
        onChanged: (input) => onChanged([input]),
      );
    }
    return Column(
      spacing: AppLayout.gap,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, option) in item.choices.indexed)
          ChoiceCard(
            enableFeedback: false,
            selected: value.contains(option),
            onTap: () => q.type == ActivityType.multipleChoice
                ? toggle(option)
                : onChanged([option]),
            padding: context.tablet
                ? 24
                : item.choices.length >= 4
                ? AppLayout.gap
                : 16,
            child: Row(
              spacing: AppLayout.gap,
              children: [
                if (q.type == ActivityType.imageChoice)
                  SizedBox.square(
                    dimension: 64,
                    child: IllustrationAsset(q.images[option]!),
                  )
                else
                  Container(
                    constraints: const BoxConstraints(
                      minWidth: 44,
                      minHeight: 44,
                    ),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      color: AppColors.lavender,
                    ),
                    child: Text(
                      String.fromCharCode(65 + i),
                      style: text.titleLarge!.copyWith(color: AppColors.reward),
                    ),
                  ),
                Expanded(child: Text(option, style: text.labelLarge)),
                const SizedBox(width: 16),
              ],
            ),
          ),
      ],
    );
  }

  Widget _sequence(TextTheme text) {
    final q = item.question;
    final available = [...item.choices];
    value.forEach(available.remove);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppLayout.gap,
      children: [
        Semantics(
          liveRegion: true,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.lavender,
              borderRadius: BorderRadius.circular(20),
            ),
            child: q.mode == BlankMode.tiles
                ? Text(
                    [...value, for (final _ in available) '_'].join(' '),
                    textAlign: TextAlign.center,
                    style: text.headlineMedium,
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 10,
                    children: [
                      for (int i = 0; i < item.choices.length; i++)
                        _slot(text, i, q),
                    ],
                  ),
          ),
        ),
        if (available.isNotEmpty)
          Wrap(
            spacing: AppLayout.gap,
            runSpacing: AppLayout.gap,
            alignment: WrapAlignment.center,
            children: [
              for (final option in available)
                OutlinedButton(
                  onPressed: () => onChanged([...value, option]),
                  child: Text(option, textAlign: TextAlign.center),
                ),
            ],
          ),
        if (value.isNotEmpty)
          TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(56, 56)),
            onPressed: () => onChanged(value.sublist(0, value.length - 1)),
            child: const Text(
              'Batalkan pilihan terakhir',
              textAlign: TextAlign.center,
            ),
          ),
      ],
    );
  }

  Widget _slot(TextTheme text, int index, Question question) {
    final active = index == value.length;
    final matching = question.type == ActivityType.matching;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: active ? Border.all(color: AppColors.reward, width: 2) : null,
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          spacing: 8,
          children: [
            if (matching)
              Expanded(
                child: Text(question.stems[index], style: text.labelLarge),
              )
            else
              Text('${index + 1}.', style: text.labelLarge),
            Expanded(
              child: Text(
                index < value.length
                    ? value[index]
                    : active
                    ? 'Pilih di bawah'
                    : '…',
                style: text.bodyLarge!.copyWith(color: AppColors.reward),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
