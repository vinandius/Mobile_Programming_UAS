import 'dart:io';

import 'package:image_picker/image_picker.dart' show XFile;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class ImageStore {
  static Directory? _dir;

  static Future<Directory> _folder() async {
    final cached = _dir;
    if (cached != null) return cached;

    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'note_images'));
    await dir.create(recursive: true);
    return _dir = dir;
  }

  static Future<String> save(XFile picked) async {
    final dir = await _folder();
    final ext = p.extension(picked.path);
    final name =
        'img_${DateTime.now().microsecondsSinceEpoch}${ext.isEmpty ? '.jpg' : ext}';
    await picked.saveTo(p.join(dir.path, name));
    return name;
  }

  static Future<File> fileOf(String name) async {
    final dir = await _folder();
    return File(p.join(dir.path, name));
  }

  static Future<void> delete(String? name) async {
    if (name == null) return;
    final file = await fileOf(name);
    if (await file.exists()) await file.delete();
  }
}
