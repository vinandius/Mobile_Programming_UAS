import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart' show XFile;

import '../widgets/attached_image.dart';

class ImageViewerPage extends StatelessWidget {
  final XFile? picked;
  final String? savedImageName;

  const ImageViewerPage({super.key, this.picked, this.savedImageName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: InteractiveViewer(
          child: AttachedImmage(
            picked: picked,
            savedImageName: savedImageName,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}
