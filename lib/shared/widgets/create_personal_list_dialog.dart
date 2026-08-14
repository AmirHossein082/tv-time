import 'package:flutter/material.dart';

/// نمونه‌های صورت تمرین برای راهنمای ساخت فهرست شخصی
const kPersonalListExamples = [
  'بهترین فیلم‌های اکشن',
  'سریال‌های موردعلاقه',
  'فیلم‌هایی که باید ببینم',
  'بهترین آثار سال',
];

Future<String?> showCreatePersonalListDialog(BuildContext context) {
  return showDialog<String>(
    context: context,
    builder: (dialogContext) => const _CreatePersonalListDialog(),
  );
}

Future<String?> showRenamePersonalListDialog(
  BuildContext context, {
  required String currentName,
}) {
  return showDialog<String>(
    context: context,
    builder: (dialogContext) => _RenamePersonalListDialog(
      currentName: currentName,
    ),
  );
}

class _CreatePersonalListDialog extends StatefulWidget {
  const _CreatePersonalListDialog();

  @override
  State<_CreatePersonalListDialog> createState() =>
      _CreatePersonalListDialogState();
}

class _CreatePersonalListDialogState extends State<_CreatePersonalListDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    Navigator.pop(context, name);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('ساخت فهرست شخصی'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _controller,
              autofocus: true,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: 'نام فهرست',
                hintText: 'مثلاً بهترین فیلم‌های اکشن',
              ),
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 16),
            Text(
              'نمونه‌ها',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: kPersonalListExamples.map((example) {
                return ActionChip(
                  label: Text(example),
                  onPressed: () {
                    _controller
                      ..text = example
                      ..selection = TextSelection.collapsed(
                        offset: example.length,
                      );
                    setState(() {});
                  },
                );
              }).toList(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('انصراف'),
        ),
        FilledButton(
          onPressed: _controller.text.trim().isEmpty ? null : _submit,
          child: const Text('ایجاد'),
        ),
      ],
    );
  }
}

class _RenamePersonalListDialog extends StatefulWidget {
  const _RenamePersonalListDialog({required this.currentName});

  final String currentName;

  @override
  State<_RenamePersonalListDialog> createState() =>
      _RenamePersonalListDialogState();
}

class _RenamePersonalListDialogState extends State<_RenamePersonalListDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.currentName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    Navigator.pop(context, name);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('تغییر نام فهرست'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: const InputDecoration(labelText: 'نام جدید'),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('انصراف'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('ذخیره'),
        ),
      ],
    );
  }
}
