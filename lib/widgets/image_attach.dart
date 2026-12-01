import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../pages/image_view_page.dart';
import 'attached_image.dart';

Future<XFile?> chooseImage(BuildContext context) async {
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
  if (source == null) return null;

  try {
    return await ImagePicker().pickImage(
      source: source,
      imageQuality: 80,
      maxWidth: 1600,
    );
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open the ${source.name}')),
      );
    }
    return null;
  }
}

class ImageAdd extends StatelessWidget {
  final XFile? picked;
  final String? savedImageName;
  final VoidCallback onRemoved;

  const ImageAdd({
    super.key,
    required this.picked,
    required this.savedImageName,
    required this.onRemoved,
  });

  @override
  Widget build(BuildContext context) {
    if (picked == null && savedImageName == null) {
      return const SizedBox.shrink();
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
              height: 160,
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
