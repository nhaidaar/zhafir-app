import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/shared/widgets/family_intro.dart';
import 'package:zhafir/shared/widgets/heading.dart';
import 'package:zhafir/shared/widgets/learning_scaffold.dart';

import '../../domain/family_repository.dart';
import '../view_models/family_access.dart';

enum _Step { email, signIn, pin, createPin, confirmPin, resetPin, remove }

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
      builder: (_) => Dialog.fullscreen(
        child: VerificationView(
          access: access,
          onPin: onPin,
          onRemove: onRemove,
          removalLabel: removalLabel,
        ),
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
  final _pin = TextEditingController();
  final _repeat = TextEditingController();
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
    for (final field in [_email, _code, _pin, _repeat]) {
      field.dispose();
    }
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
      if (mounted) setState(() => _busy = false);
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
    _repeat.clear();
    _notice = 'Kode baru sudah dikirim ke email orang tua.';
    if (_step == _Step.createPin || _step == _Step.confirmPin) {
      _step = _Step.confirmPin;
    } else if (_step != _Step.remove) {
      _pin.clear();
      _step = _Step.resetPin;
    }
  }

  Future<void> _submit() async {
    if (_step == _Step.email) return _sendLogin();
    if (_needsCode && _code.text.length != 6) {
      _error = 'Masukkan 6 angka dari email Anda.';
      return;
    }
    if (_step == _Step.signIn) {
      final family = await _api.signIn(_email.text.trim(), _code.text);
      if (mounted) await widget.access.enter(family);
      return;
    }
    if (_step == _Step.remove) {
      await widget.onRemove!(_code.text);
    } else {
      final pin = _pin.text;
      if (pin.length != 6) {
        _error = 'PIN harus terdiri dari 6 angka.';
        return;
      }
      if (_newPin || _step == _Step.confirmPin) {
        if (_newPin && pin != _repeat.text) {
          _error = 'Kedua PIN belum sama.';
          return;
        }
        try {
          await _api.setPin(pin, code: _needsCode ? _code.text : null);
        } on FamilyError catch (error) {
          if (error == FamilyError.forbidden && _step == _Step.createPin) {
            await _sendConfirmation();
            return;
          }
          rethrow;
        }
        if (!mounted) return;
        _pin.clear();
        _repeat.clear();
        _code.clear();
        widget.access.pinSet = true;
        _step = _Step.pin;
      }
      await widget.onPin!(pin);
    }
    if (mounted) Navigator.of(context).pop(true);
  }

  bool get _newPin => _step == _Step.createPin || _step == _Step.resetPin;
  bool get _needsCode =>
      _step == _Step.signIn ||
      _step == _Step.confirmPin ||
      _step == _Step.resetPin ||
      _step == _Step.remove;

  Widget _field(
    String label,
    TextEditingController controller, {
    bool next = false,
  }) {
    final address = controller == _email;
    final hidden = controller == _pin || controller == _repeat;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(20),
      borderSide: const BorderSide(color: AppColors.disabledBorder),
    );
    return TextField(
      key: ObjectKey(controller),
      controller: controller,
      enabled: !_busy,
      obscureText: hidden,
      autocorrect: false,
      enableSuggestions: false,
      enableIMEPersonalizedLearning: false,
      autofillHints: hidden
          ? null
          : [address ? AutofillHints.email : AutofillHints.oneTimeCode],
      keyboardType: address ? TextInputType.emailAddress : TextInputType.number,
      inputFormatters: address
          ? null
          : [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(6),
            ],
      textInputAction: next ? TextInputAction.next : TextInputAction.done,
      onSubmitted: next ? null : (_) => _run(_submit),
      onChanged: (_) => setState(() {
        _error = null;
        _notice = null;
      }),
      style: Theme.of(context).textTheme.bodyLarge,
      decoration: InputDecoration(
        labelText: label,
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
      _Step.pin => (
        'Masukkan PIN orang tua',
        'Minta orang tua memasukkan PIN 6 angka untuk melanjutkan.',
        'Lanjutkan',
      ),
      _Step.createPin => (
        'Buat PIN orang tua',
        'Gunakan 6 angka untuk melindungi profil anak. Simpan PIN ini untuk Anda sendiri.',
        'Simpan PIN',
      ),
      _Step.confirmPin => (
        'Konfirmasi PIN orang tua',
        'Masukkan kode 6 angka dari email Anda untuk menyimpan PIN yang baru dibuat.',
        'Simpan PIN',
      ),
      _Step.resetPin => (
        'Buat PIN baru',
        'Masukkan kode dari email orang tua, lalu buat PIN baru.',
        'Simpan PIN',
      ),
      _Step.remove => (
        'Periksa email orang tua',
        'Masukkan kode 6 angka untuk menyetujui penghapusan. Tindakan ini tidak bisa dibatalkan.',
        widget.removalLabel!,
      ),
    };
    final compact =
        MediaQuery.viewInsetsOf(context).bottom > 0 ||
        MediaQuery.sizeOf(context).height < 600;
    return PopScope(
      canPop: !_busy,
      child: LearningScaffold(
        label: 'Orang tua',
        onBack: () {
          if (!_busy) Navigator.of(context).maybePop();
        },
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
              if (_step == _Step.email) _field('Email orang tua', _email),
              if (_needsCode) _field('Kode dari email', _code, next: _newPin),
              if (_step == _Step.pin || _newPin)
                _field(
                  _newPin ? 'PIN baru' : 'PIN orang tua',
                  _pin,
                  next: _newPin,
                ),
              if (_newPin) _field('Ulangi PIN', _repeat),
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
              if (_step == _Step.pin)
                TextButton(
                  onPressed: _busy ? null : () => _run(_sendConfirmation),
                  child: const Text('Lupa PIN?'),
                ),
              if (_needsCode)
                TextButton(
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
