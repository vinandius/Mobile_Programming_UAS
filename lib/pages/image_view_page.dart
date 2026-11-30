import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart' show XFile;

import '../widgets/attached_image.dart';

class ImageViewPage extends StatelessWidget {
  final XFile? picked;
  final String? savedImageName;

  const ImageViewPage({super.key, this.picked, this.savedImageName});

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
