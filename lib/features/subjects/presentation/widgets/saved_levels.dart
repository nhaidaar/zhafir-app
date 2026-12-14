import 'package:material_ui/material_ui.dart';

void showSavedLevels(BuildContext context) => showDialog<void>(
  context: context,
  builder: (context) => AlertDialog(
    title: const Text('Belum ada level tersimpan'),
    content: const Text('Level yang sudah kamu unduh akan muncul di sini.'),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Kembali'),
      ),
    ],
  ),
);
