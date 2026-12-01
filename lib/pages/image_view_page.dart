import 'package:flutter/material.dart';

import '../widgets/attached_image.dart';

class ImageViewPage extends StatefulWidget {
  final List<NoteImage> images;
  final int initialIndex;

  const ImageViewPage({super.key, required this.images, this.initialIndex = 0});

  @override
  State<ImageViewPage> createState() => _ImageViewerPageState();
}

class _ImageViewerPageState extends State<ImageViewPage> {
  late final PageController _controller = PageController(
    initialPage: widget.initialIndex,
  );
  late int _index = widget.initialIndex;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final images = widget.images;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text('${_index + 1} / ${images.length}'),
      ),
      body: PageView.builder(
        controller: _controller,
        itemCount: images.length,
        onPageChanged: (i) => setState(() => _index = i),
        itemBuilder: (context, i) => Center(
          child: InteractiveViewer(
            child: AttachedImage(
              picked: images[i].picked,
              savedImageName: images[i].savedName,
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    );
  }
}
