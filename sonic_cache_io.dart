import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

class SonicCacheManager {
  Future<Directory> directory() async {
    if (kIsWeb) {
      throw UnsupportedError('Web cache adapter is browser-managed.');
    }

    final base = await getApplicationSupportDirectory();
    final directory = Directory('${base.path}/as_sonic_cache');
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    return directory;
  }

  Future<File?> find(String id) async {
    if (kIsWeb) {
      return null;
    }

    final cacheDirectory = await directory();
    final safeId = id.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final file = File('${cacheDirectory.path}/$safeId.audio');
    return await file.exists() ? file : null;
  }
}
