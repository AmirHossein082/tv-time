import 'package:flutter/material.dart';

/// نمونه‌های صورت تمرین برای راهنمای ساخت فهرست شخصی
const kPersonalListExamples = [
  'بهترین فیلم‌های اکشن',
  'سریال‌های موردعلاقه',
  'فیلم‌هایی که باید ببینم',
  'بهترین آثار سال',
];

Future<String?> showCreatePersonalListDialog(BuildContext context) {
  final controller = TextEditingController();

  return showDialog<String>(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setLocalState) {
          return AlertDialog(
            title: const Text('ساخت فهرست شخصی'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: controller,
                    autofocus: true,
                    textInputAction: TextInputAction.done,
                    decoration: const InputDecoration(
                      labelText: 'نام فهرست',
                      hintText: 'مثلاً بهترین فیلم‌های اکشن',
                    ),
                    onChanged: (_) => setLocalState(() {}),
                    onSubmitted: (value) {
                      final name = value.trim();
                      if (name.isNotEmpty) {
                        Navigator.pop(dialogContext, name);
                      }
                    },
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
                          controller.text = example;
                          setLocalState(() {});
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('انصراف'),
              ),
              FilledButton(
                onPressed: controller.text.trim().isEmpty
                    ? null
                    : () => Navigator.pop(
                          dialogContext,
                          controller.text.trim(),
                        ),
                child: const Text('ایجاد'),
              ),
            ],
          );
        },
      );
    },
  ).whenComplete(controller.dispose);
}

Future<String?> showRenamePersonalListDialog(
  BuildContext context, {
  required String currentName,
}) {
  final controller = TextEditingController(text: currentName);

  return showDialog<String>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('تغییر نام فهرست'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'نام جدید'),
          onSubmitted: (value) {
            final name = value.trim();
            if (name.isNotEmpty) Navigator.pop(dialogContext, name);
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('انصراف'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('ذخیره'),
          ),
        ],
      );
    },
  ).whenComplete(controller.dispose);
}
