import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart' show XFile;

import '../utils/image_store.dart';

class NoteImage {
  final XFile? picked;
  final String? savedName;

  const NoteImage({this.picked, this.savedName});
}

class AttachedImmage extends StatelessWidget {
  final XFile? picked;
  final String? savedImageName;
  final BoxFit fit;
  final double? height;

  const AttachedImmage({
    super.key,
    this.picked,
    this.savedImageName,
    this.fit = BoxFit.cover,
    this.height,
  });

  Widget _broken() {
    return SizedBox(
      height: height ?? 120,
      child: const Center(
        child: Icon(Icons.broken_image_outlined, color: Colors.grey, size: 40),
      ),
    );
  }

  Widget _image(File file) {
    return Image.file(
      file,
      fit: fit,
      height: height,
      width: double.infinity,
      errorBuilder: (context, error, stack) => _broken(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = picked;
    if (p != null) return _image(File(p.path));

    final name = savedImageName;
    if (name == null) return const SizedBox.shrink();

    return FutureBuilder<File>(
      future: ImageStore.fileOf(name),
      builder: (context, snap) {
        final file = snap.data;
        if (file == null) {
          return SizedBox(
            height: height ?? 120,
            child: const Center(child: CircularProgressIndicator()),
          );
        }
        return _image(file);
      },
    );
  }
}
