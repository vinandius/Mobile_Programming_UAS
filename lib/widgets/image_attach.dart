import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../pages/image_view_page.dart';
import 'attached_image.dart';

class ImageAdd extends StatelessWidget {
  final XFile? picked;
  final String? savedImageName;
  final ValueChanged<XFile> onPicked;
  final VoidCallback onRemoved;

  const ImageAdd({
    super.key,
    required this.picked,
    required this.savedImageName,
    required this.onPicked,
    required this.onRemoved,
  });

  bool get _hasImage => picked != null || savedImageName != null;

  Future<void> _choose(BuildContext context) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Camera'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Gallery'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;

    try {
      final file = await ImagePicker().pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1600,
      );
      if (file == null || !context.mounted) return;
      onPicked(file);
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open the ${source.name}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_hasImage) {
      return Align(
        alignment: Alignment.centerLeft,
        child: OutlinedButton.icon(
          icon: const Icon(Icons.add_a_photo_outlined),
          label: const Text('Add photo'),
          onPressed: () => _choose(context),
        ),
      );
    }

    return Stack(
      children: [
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ImageViewPage(
                  picked: picked,
                  savedImageName: savedImageName,
                ),
              ),
            );
          },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: AttachedImmage(
              picked: picked,
              savedImageName: savedImageName,
              height: 180,
            ),
          ),
        ),
        Positioned(
          top: 6,
          right: 6,
          child: CircleAvatar(
            radius: 16,
            backgroundColor: Colors.black54,
            child: IconButton(
              padding: EdgeInsets.zero,
              iconSize: 18,
              color: Colors.white,
              icon: const Icon(Icons.close),
              tooltip: 'Remove photo',
              onPressed: onRemoved,
            ),
          ),
        ),
      ],
    );
  }
}
