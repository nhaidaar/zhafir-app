import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/core/utils/screen_size.dart';
import 'package:zhafir/shared/models/child_profile.dart';
import 'package:zhafir/shared/widgets/app_icon.dart';
import 'package:zhafir/shared/widgets/heading.dart';
import 'package:zhafir/shared/widgets/illustration_asset.dart';
import 'package:zhafir/shared/widgets/info_card.dart';
import 'package:zhafir/shared/widgets/learning_scaffold.dart';
import 'package:zhafir/shared/widgets/meadow_illustration.dart';
import 'package:zhafir/shared/widgets/primary_action.dart';
import 'package:zhafir/shared/widgets/profile_visuals.dart';

import '../view_models/profiles_state.dart';

class NicknameView extends StatefulWidget {
  const NicknameView({super.key, required this.profile, required this.onNext});
  final ProfileDraft profile;
  final Future<void> Function()? onNext;

  static Future<void> edit(BuildContext context, ProfileDraft profile) =>
      context.push<void>('/edit-name', extra: profile);

  @override
  State<NicknameView> createState() => _NicknameViewState();
}

class _NicknameViewState extends State<NicknameView> {
  static const _limit = 12;
  static final _valid = RegExp(r'^\p{L}[\p{L}\p{M} ]*$', unicode: true);
  late final _name = TextEditingController(text: widget.profile.name);
  bool get _editing => widget.onNext == null;
  final _focus = FocusNode();
  bool _writing = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (_focus.hasFocus && !_writing) {
        setState(() {
          _writing = true;
          _error = null;
        });
      }
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final value = _name.text.trim();
    if (value.isEmpty) {
      _focus.unfocus();
      _name.clear();
      setState(() {
        _writing = false;
        _error = 'Nama panggilan belum diisi.';
      });
      return;
    }
    if (!_valid.hasMatch(value)) {
      setState(() => _error = 'Gunakan huruf dan spasi saja.');
      _focus.requestFocus();
      return;
    }
    _focus.unfocus();
    widget.profile.name = value;
    if (_editing) {
      context.pop();
      return;
    }
    await widget.onNext!();
    if (mounted) setState(() => _name.text = widget.profile.name);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final empty = !_writing && _error != null;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final available = MediaQuery.sizeOf(context).height - keyboard;
    final tight = keyboard > 0 && available < 700;
    final preview = _editing && !_writing && !empty;
    final color = _error == null ? AppColors.reward : AppColors.retry;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(20),
      borderSide: BorderSide(
        color: _error == null ? AppColors.divider : color,
        width: _error == null ? 1 : 2,
      ),
    );
    return LearningScaffold(
      label: _editing ? 'Orang tua' : 'Nama anak',
      step: _editing ? null : 1,
      sections: [
        if (_editing)
          _EditIntro(avatar: widget.profile.avatar)
        else
          _NameIntro(empty: empty, compact: tight),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppLayout.gap,
          children: [
            Text('Nama panggilan anak', style: text.labelLarge),
            TextField(
              controller: _name,
              focusNode: _focus,
              maxLength: _limit,
              maxLengthEnforcement: MaxLengthEnforcement.enforced,
              autocorrect: false,
              enableSuggestions: false,
              enableIMEPersonalizedLearning: false,
              textCapitalization: TextCapitalization.words,
              keyboardType: TextInputType.name,
              textInputAction: TextInputAction.done,
              // Leave space for the helper text and the next action above the keyboard.
              scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 180),
              onSubmitted: (_) => _submit(),
              onChanged: (_) => setState(() => _error = null),
              style: text.titleLarge,
              cursorColor: AppColors.reward,
              decoration: InputDecoration(
                filled: true,
                fillColor: AppColors.surface,
                counterText: '',
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: tight ? 14 : 18,
                ),
                enabledBorder: border,
                focusedBorder: border.copyWith(
                  borderSide: BorderSide(width: 2, color: color),
                ),
                prefixIcon: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: AppIcon('profile', color: color),
                ),
                prefixIconConstraints: const BoxConstraints.tightFor(width: 52),
                hintText: 'Tulis nama panggilan',
                hintStyle: text.bodyLarge!.copyWith(
                  color: AppColors.textSecondary,
                ),
                suffixIcon: preview
                    ? const Center(
                        widthFactor: 1,
                        heightFactor: 1,
                        child: AppIcon('next', color: AppColors.reward),
                      )
                    : _name.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Hapus nama',
                        onPressed: () {
                          setState(() {
                            _name.clear();
                            _error = null;
                          });
                          _focus.requestFocus();
                        },
                        icon: const AppIcon(
                          'close',
                          color: AppColors.textSecondary,
                        ),
                      ),
              ),
            ),
            if (!preview)
              Row(
                spacing: AppLayout.gap,
                children: [
                  Expanded(
                    child: Semantics(
                      liveRegion: _error != null,
                      child: Text(
                        _error ??
                            (_writing
                                ? 'Gunakan huruf dan spasi.'
                                : 'Tidak perlu nama lengkap.'),
                        style: text.bodyMedium!.copyWith(
                          color: _error == null
                              ? AppColors.textSecondary
                              : color,
                        ),
                      ),
                    ),
                  ),
                  if (_writing)
                    Container(
                      constraints: const BoxConstraints(minWidth: 88),
                      decoration: const ShapeDecoration(
                        shape: StadiumBorder(),
                        color: AppColors.lavender,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: Text(
                        '${_name.text.characters.length} / $_limit',
                        textAlign: TextAlign.center,
                        style: text.labelMedium!.copyWith(
                          color: AppColors.reward,
                        ),
                      ),
                    ),
                ],
              ),
          ],
        ),
        if (_editing && !_writing)
          const InfoCard(
            icon: 'shield',
            title: 'Kemajuan tetap sama',
            description: 'Nama baru tidak mengubah\nkelas, jawaban, atau XP.',
          ),
        PrimaryAction(
          _writing
              ? (_editing ? 'Simpan nama' : 'Pilih avatar')
              : empty
              ? 'Isi nama'
              : preview
              ? 'Ubah nama'
              : 'Tulis nama',
          onTap: _writing ? _submit : () => _focus.requestFocus(),
        ),
      ],
    );
  }
}

class _EditIntro extends StatelessWidget {
  const _EditIntro({required this.avatar});
  final Avatar avatar;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: context.shortScreen ? 12 : 32,
    children: [
      const Heading('Ubah nama anak', start: true),
      MeadowIllustration(
        sky: AppColors.sky,
        sun: AppColors.honey,
        height: 202,
        children: [
          Positioned(
            left: 101,
            top: 22,
            child: CircleAvatar(
              radius: 70,
              backgroundColor: AppColors.surface,
              child: CircleAvatar(
                radius: 64,
                backgroundColor: avatar.color,
                child: SvgPicture.asset(
                  'assets/${avatar.asset}.svg',
                  width: 104,
                  excludeFromSemantics: true,
                ),
              ),
            ),
          ),
          const Art('objects/sparkle', 48, 70, 22),
          const Art('objects/sparkle', 260, 108, 24),
        ],
      ),
    ],
  );
}

class _NameIntro extends StatelessWidget {
  const _NameIntro({required this.empty, required this.compact});
  final bool empty, compact;

  @override
  Widget build(BuildContext context) => Column(
    spacing: compact || context.shortScreen ? 12 : 32,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 460,
            maxHeight: compact ? 100 : double.infinity,
          ),
          child: empty
              ? const MeadowIllustration(
                  height: 197,
                  sky: AppColors.honey,
                  sun: AppColors.honey,
                  children: [
                    Art('characters/beru-think', 86, 24, 170),
                    Art('objects/sparkle', 75, 62, 22),
                    Art('objects/sparkle', 260, 112, 26),
                  ],
                )
              : MeadowIllustration(
                  height: 212,
                  children: [
                    const Art('characters/beru-wave', 19, 20, 186),
                    if (!IllustrationAsset.animationsEnabled(context))
                      const Art('objects/wave-marks', 35, 78, 24),
                    const Art('objects/sparkle', 249, 113, 26),
                    Positioned(
                      left: 184,
                      top: 29,
                      child: Container(
                        width: 124,
                        height: 64,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Halo!',
                            style: Theme.of(context).textTheme.headlineMedium!
                                .copyWith(color: AppColors.plum),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
      if (empty)
        const Heading(
          'Isi nama dulu, ya',
          start: true,
          description:
              'Tuliskan nama yang biasa Anda gunakan untuk memanggil anak.',
        )
      else
        Heading(
          'Siapa namanya?',
          start: true,
          description: compact
              ? null
              : 'Beru akan menyapa anak dengan nama ini.',
        ),
    ],
  );
}
