import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/shared/widgets/family_intro.dart';
import 'package:zhafir/shared/widgets/heading.dart';
import 'package:zhafir/shared/widgets/illustration_asset.dart';
import 'package:zhafir/shared/widgets/learning_scaffold.dart';
import 'package:zhafir/shared/widgets/meadow_illustration.dart';

import '../../domain/family_repository.dart';
import '../view_models/family_access.dart';
import '../widgets/otp_input.dart';
import '../widgets/pin_keypad.dart';

enum _Step {
  email,
  signIn,
  pin,
  createPin,
  repeatPin,
  confirmPin,
  recoveryCode,
  remove,
}

class VerificationView extends StatefulWidget {
  const VerificationView({
    super.key,
    required this.access,
    this.onPin,
    this.onRemove,
    this.removalLabel,
  });
  final FamilyAccess access;
  final Future<void> Function(String)? onPin, onRemove;
  final String? removalLabel;

  static Future<bool> confirm(
    BuildContext context,
    FamilyAccess access, {
    Future<void> Function(String)? onPin,
    Future<void> Function(String)? onRemove,
    String? removalLabel,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      useSafeArea: false,
      builder: (_) => VerificationView(
        access: access,
        onPin: onPin,
        onRemove: onRemove,
        removalLabel: removalLabel,
      ),
    );
    return result == true;
  }

  @override
  State<VerificationView> createState() => _VerificationViewState();
}

class _VerificationViewState extends State<VerificationView> {
  final _email = TextEditingController();
  final _code = TextEditingController();
  String _digits = '';
  String _firstPin = '';
  Timer? _lock;
  FamilyRepository get _api => widget.access.repository;
  late _Step _step;
  bool _busy = false;
  String? _error;
  String? _notice;

  @override
  void initState() {
    super.initState();
    if (widget.onRemove != null) {
      _step = _Step.remove;
      _run(_sendConfirmation);
    } else if (widget.onPin != null) {
      _step = widget.access.pinSet ? _Step.pin : _Step.createPin;
    } else {
      _step = _Step.email;
    }
  }

  @override
  void dispose() {
    _lock?.cancel();
    _email.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    try {
      await action();
    } on FamilyError catch (error) {
      if (!mounted) return;
      if (error == FamilyError.expired) {
        await widget.access.leave(FamilyExit.expired);
        return;
      }
      if (error == FamilyError.limited && _step == _Step.pin && _lock == null) {
        // The Worker enforces the actual limit. Pause retries on this keypad.
        _lock = Timer(const Duration(seconds: 30), () {
          setState(() {
            _lock = null;
            if (_step == _Step.pin) _error = null;
          });
        });
      }
      if (error == FamilyError.invalidCode || error == FamilyError.forbidden) {
        _code.clear();
      }
      _error = switch (error) {
        FamilyError.invalidCode =>
          'Kode belum cocok atau sudah kedaluwarsa. Periksa email Anda.',
        FamilyError.forbidden when _step == _Step.pin =>
          'PIN belum cocok. Coba lagi.',
        FamilyError.forbidden =>
          'Kode belum cocok. Gunakan kode terbaru dari email Anda.',
        FamilyError.offline =>
          'Sambungkan perangkat ke internet, lalu coba lagi.',
        FamilyError.limited =>
          'Terlalu banyak percobaan. Tunggu beberapa menit, lalu coba lagi.',
        FamilyError.invalidData when _step == _Step.email =>
          'Periksa alamat email Anda.',
        FamilyError.missing => 'Profil ini tidak tersedia. Masuk lagi untuk memperbarui daftar profil.',
        _ => 'Belum bisa terhubung. Coba lagi nanti.',
      };
    } on Exception {
      _error = 'Data keluarga belum bisa disimpan. Coba lagi.';
    } finally {
      if (mounted) {
        setState(() {
          _digits = '';
          _busy = false;
        });
      }
    }
  }

  Future<void> _sendLogin() async {
    final address = _email.text.trim();
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(address)) {
      _error = 'Periksa alamat email Anda.';
      return;
    }
    await _api.requestCode(address);
    if (!mounted) return;
    if (_step == _Step.signIn) _notice = 'Kode baru sudah dikirim.';
    _code.clear();
    _step = _Step.signIn;
  }

  Future<void> _sendConfirmation() async {
    await _api.confirmationCode();
    if (!mounted) return;
    _code.clear();
    _notice = 'Kode baru sudah dikirim ke email orang tua.';
    if (_step == _Step.pin) _step = _Step.recoveryCode;
  }

  Future<void> _submit() async {
    if (_step == _Step.email) return _sendLogin();
    if (_code.text.length != 6) {
      _error = 'Masukkan 6 angka dari email Anda.';
      return;
    }
    switch (_step) {
      case _Step.signIn:
        final family = await _api.signIn(_email.text.trim(), _code.text);
        if (mounted) await widget.access.enter(family);
      case _Step.remove:
        await widget.onRemove!(_code.text);
        if (mounted) Navigator.of(context).pop(true);
      case _Step.recoveryCode:
        FocusScope.of(context).unfocus();
        _step = _Step.createPin;
      case _Step.confirmPin:
        await _savePin();
      default:
        return;
    }
  }

  void _digit(String digit) {
    if (_busy || _digits.length >= 6) return;
    setState(() {
      _error = null;
      _digits += digit;
    });
    if (_digits.length < 6) return;
    _run(() async {
      if (_step == _Step.pin) {
        await _unlock(_digits);
      } else if (_step == _Step.createPin) {
        _firstPin = _digits;
        _step = _Step.repeatPin;
      } else if (_digits != _firstPin) {
        _error = 'Kedua PIN belum sama. Coba lagi.';
      } else {
        await _savePin();
      }
    });
  }

  Future<void> _savePin() async {
    final pin = _firstPin;
    final code = _code.text;
    try {
      await _api.setPin(pin, code: code.isEmpty ? null : code);
    } on FamilyError catch (error) {
      if (!mounted) return;
      if (code.isEmpty && error == FamilyError.forbidden) {
        _step = _Step.confirmPin;
        return _sendConfirmation();
      }
      if (code.isNotEmpty) {
        _step = _Step.confirmPin;
        _code.clear();
      }
      rethrow;
    }
    if (!mounted) return;
    _lock?.cancel();
    _lock = null;
    widget.access.pinSet = true;
    _code.clear();
    _firstPin = '';
    _step = _Step.pin;
    await _unlock(pin);
  }

  Future<void> _unlock(String pin) async {
    await widget.onPin!(pin);
    if (mounted) Navigator.of(context).pop(true);
  }

  Widget _pinPanel(BuildContext context) {
    final repeat = _step == _Step.repeatPin;
    final unlock = _step == _Step.pin;
    final locked = unlock && _lock != null;
    final title = switch (_step) {
      _Step.pin => 'Masukkan PIN orang tua',
      _Step.repeatPin => 'Ulangi PIN',
      _ => widget.access.pinSet ? 'Buat PIN baru' : 'Buat PIN orang tua',
    };
    final description = switch (_step) {
      _Step.pin => 'Masukkan 6 angka untuk melanjutkan.',
      _Step.repeatPin => 'Masukkan lagi 6 angka yang Anda pilih.',
      _ => 'Pilih 6 angka untuk melindungi profil anak.',
    };
    final compact =
        MediaQuery.sizeOf(context).height < 760 ||
        MediaQuery.textScalerOf(context).scale(16) > 21;
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        if (!compact) ...[
          const SizedBox(
            width: 160,
            height: 112,
            child: Stack(
              alignment: Alignment.center,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.lavender,
                    shape: BoxShape.circle,
                  ),
                  child: SizedBox.square(
                    dimension: 108,
                    child: IllustrationAsset('characters/beru-idle'),
                  ),
                ),
                Art('objects/sparkle', 9, 25, 17),
                Art('objects/sparkle', 135, 68, 18),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
        Heading(title),
        SizedBox(height: compact ? 4 : 12),
        Semantics(
          liveRegion: true,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: compact ? 24 : 48),
            child: Center(
              child: Text(
                _error ?? (_busy ? 'Sebentar…' : description),
                textAlign: TextAlign.center,
                style: (compact ? text.bodyMedium : text.bodyLarge)!.copyWith(
                  color: _error == null
                      ? AppColors.textSecondary
                      : AppColors.retry,
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: compact ? 12 : 24),
        PinIndicator(
          count: _digits.length,
          error: _error != null,
          locked: locked,
        ),
        SizedBox(height: compact ? 16 : 32),
        PinKeypad(
          enabled: !_busy && !locked,
          onDigit: _digit,
          onDelete: () {
            if (_digits.isNotEmpty) {
              setState(
                () => _digits = _digits.substring(0, _digits.length - 1),
              );
            }
          },
        ),
        if (unlock || repeat) ...[
          SizedBox(height: compact ? 4 : 24),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.reward),
            onPressed: _busy
                ? null
                : unlock
                ? () => _run(_sendConfirmation)
                : () => setState(() {
                    _digits = _firstPin = '';
                    _error = null;
                    _step = _Step.createPin;
                  }),
            child: Text(unlock ? 'Lupa PIN?' : 'Ganti PIN'),
          ),
        ],
      ],
    );
  }

  void _clearMessage() {
    if (_error == null && _notice == null) return;
    setState(() {
      _error = null;
      _notice = null;
    });
  }

  Widget _emailField() {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(20),
      borderSide: const BorderSide(color: AppColors.disabledBorder),
    );
    return TextField(
      controller: _email,
      enabled: !_busy,
      autocorrect: false,
      enableSuggestions: false,
      enableIMEPersonalizedLearning: false,
      autofillHints: const [AutofillHints.email],
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => _run(_submit),
      onChanged: (_) => _clearMessage(),
      style: Theme.of(context).textTheme.bodyLarge,
      decoration: InputDecoration(
        labelText: 'Email orang tua',
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 18,
        ),
        enabledBorder: border,
        disabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: const BorderSide(width: 2, color: AppColors.reward),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    void back() {
      if (!_busy) Navigator.of(context).maybePop();
    }

    if (_step == _Step.pin ||
        _step == _Step.createPin ||
        _step == _Step.repeatPin) {
      return PopScope(
        canPop: !_busy,
        child: LearningScaffold(
          label: 'Orang tua',
          onBack: back,
          sections: [_pinPanel(context)],
        ),
      );
    }
    final (title, description, action) = switch (_step) {
      _Step.email => (
        'Masuk sebagai orang tua',
        widget.access.exit == FamilyExit.expired
            ? 'Sesi Anda berakhir. Masuk lagi untuk melanjutkan.'
            : 'Masukkan email orang tua untuk membuat atau membuka akun keluarga.',
        'Kirim kode',
      ),
      _Step.signIn => (
        'Periksa email Anda',
        'Masukkan kode 6 angka yang kami kirim ke ${_email.text.trim()}. Kode berlaku selama 5 menit.',
        'Masuk',
      ),
      _Step.confirmPin => (
        'Konfirmasi PIN orang tua',
        'Masukkan kode 6 angka dari email Anda untuk menyimpan PIN yang baru dibuat.',
        'Simpan PIN',
      ),
      _Step.recoveryCode => (
        'Periksa email Anda',
        'Masukkan kode 6 angka dari email Anda, lalu buat PIN baru.',
        'Lanjutkan',
      ),
      _Step.remove => (
        'Periksa email orang tua',
        'Masukkan kode 6 angka untuk menyetujui penghapusan. Tindakan ini tidak bisa dibatalkan.',
        widget.removalLabel!,
      ),
      _ => throw StateError("Expected email verification"),
    };
    final compact =
        MediaQuery.viewInsetsOf(context).bottom > 0 ||
        MediaQuery.sizeOf(context).height < 600;
    return PopScope(
      canPop: !_busy,
      child: LearningScaffold(
        label: 'Orang tua',
        onBack: back,
        sections: [
          if (compact)
            Heading(title, description: description)
          else
            FamilyIntro(
              title: title,
              description: description,
              height: 188,
              icon: 'shield',
            ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppLayout.gap,
            children: [
              if (_step == _Step.email)
                _emailField()
              else
                OtpInput(
                  controller: _code,
                  enabled: !_busy,
                  error: _error != null,
                  onChanged: _clearMessage,
                  onSubmitted: _step == _Step.remove
                      ? null
                      : () => _run(_submit),
                ),
              if (_error != null || _notice != null)
                Semantics(
                  liveRegion: true,
                  child: Text(
                    _error ?? _notice!,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                      color: _error == null
                          ? AppColors.success
                          : AppColors.retry,
                    ),
                  ),
                ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppLayout.gap,
            children: [
              FilledButton(
                onPressed: _busy ? null : () => _run(_submit),
                child: Text(
                  _busy ? 'Sebentar…' : action,
                  textAlign: TextAlign.center,
                ),
              ),
              if (_step != _Step.email)
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.reward,
                  ),
                  onPressed: _busy
                      ? null
                      : () => _run(
                          _step == _Step.signIn
                              ? _sendLogin
                              : _sendConfirmation,
                        ),
                  child: const Text('Kirim ulang kode'),
                ),
              if (_step == _Step.signIn)
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.reward,
                  ),
                  onPressed: _busy
                      ? null
                      : () => setState(() {
                          _step = _Step.email;
                          _error = null;
                          _notice = null;
                          _code.clear();
                        }),
                  child: const Text('Ganti email'),
                ),
              if (_step == _Step.email)
                TextButton(
                  onPressed: _busy ? null : () => context.push('/help'),
                  child: const Text('Perlu bantuan masuk?'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
