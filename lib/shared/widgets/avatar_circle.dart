import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

class AvatarPicker {
  static Future<String?> pickAndPersist({
    required ImageSource source,
    String? userId,
  }) async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: source,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );
    if (image == null) return null;

    final docs = await getApplicationDocumentsDirectory();
    final avatarsDir = Directory(p.join(docs.path, 'avatars'));
    if (!await avatarsDir.exists()) {
      await avatarsDir.create(recursive: true);
    }

    final ext = p.extension(image.path).isEmpty ? '.jpg' : p.extension(image.path);
    final fileName =
        'avatar_${userId ?? 'user'}_${DateTime.now().millisecondsSinceEpoch}$ext';
    final savedPath = p.join(avatarsDir.path, fileName);

    final bytes = await image.readAsBytes();
    final file = File(savedPath);
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  static Future<ImageSource?> showSourceSheet(BuildContext context) async {
    return showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('انتخاب از گالری'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('گرفتن عکس با دوربین'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.close),
              title: const Text('انصراف'),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}

class AvatarCircle extends StatelessWidget {
  const AvatarCircle({
    super.key,
    this.path,
    this.radius = 48,
    this.fallbackLetter,
    this.onTap,
    this.showEditBadge = false,
  });

  final String? path;
  final double radius;
  final String? fallbackLetter;
  final VoidCallback? onTap;
  final bool showEditBadge;

  @override
  Widget build(BuildContext context) {
    final hasFile = path != null && path!.isNotEmpty && File(path!).existsSync();

    final avatar = CircleAvatar(
      radius: radius,
      backgroundColor: Colors.grey.shade800,
      backgroundImage: hasFile ? FileImage(File(path!)) : null,
      child: hasFile
          ? null
          : Text(
              (fallbackLetter == null || fallbackLetter!.isEmpty)
                  ? '?'
                  : fallbackLetter!.characters.first,
              style: TextStyle(fontSize: radius * 0.7),
            ),
    );

    final content = showEditBadge
        ? Stack(
            clipBehavior: Clip.none,
            children: [
              avatar,
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.camera_alt, size: 16, color: Colors.white),
                ),
              ),
            ],
          )
        : avatar;

    if (onTap == null) return content;
    return GestureDetector(onTap: onTap, child: content);
  }
}
