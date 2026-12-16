import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';

class OtpInput extends StatelessWidget {
  const OtpInput({
    super.key,
    required this.controller,
    required this.enabled,
    required this.error,
    required this.onChanged,
    required this.onSubmitted,
  });

  final TextEditingController controller;
  final bool enabled, error;
  final VoidCallback onChanged;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    const label = 'Kode dari email';
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 342),
        child: Column(
          spacing: AppLayout.gap,
          children: [
            ExcludeSemantics(child: Text(label, style: text.labelLarge)),
            // One editable value keeps system paste and one-time-code autofill.
            SizedBox(
              height: 64,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Semantics(
                    label: label,
                    child: TextField(
                      controller: controller,
                      enabled: enabled,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      autocorrect: false,
                      enableSuggestions: false,
                      enableIMEPersonalizedLearning: false,
                      autofillHints: const [AutofillHints.oneTimeCode],
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(6),
                      ],
                      style: text.headlineMedium!.copyWith(
                        color: Colors.transparent,
                      ),
                      decoration: const InputDecoration.collapsed(
                        hintText: null,
                      ),
                      textAlignVertical: TextAlignVertical.center,
                      showCursor: false,
                      onChanged: (_) => onChanged(),
                      onSubmitted: onSubmitted == null
                          ? null
                          : (_) => onSubmitted!(),
                      onTap: () =>
                          controller.selection = TextSelection.collapsed(
                            offset: controller.text.length,
                          ),
                    ),
                  ),
                  IgnorePointer(
                    child: ExcludeSemantics(
                      child: ValueListenableBuilder(
                        valueListenable: controller,
                        builder: (_, value, _) => Row(
                          spacing: 6,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (var i = 0; i < 6; i++)
                              Expanded(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                    color: error
                                        ? AppColors.blush
                                        : AppColors.surface,
                                    border: Border.all(
                                      color: error
                                          ? AppColors.retry
                                          : i == value.text.length
                                          ? AppColors.reward
                                          : AppColors.disabledBorder,
                                      width: error || i == value.text.length
                                          ? 2
                                          : 1,
                                    ),
                                  ),
                                  child: Center(
                                    child: FittedBox(
                                      child: Text(
                                        i < value.text.length
                                            ? value.text[i]
                                            : '',
                                        style: text.headlineMedium,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
