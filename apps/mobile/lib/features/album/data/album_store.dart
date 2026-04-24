import 'dart:io';

import 'package:flutter/foundation.dart';

import 'album_models.dart';

class AlbumStore {
  AlbumStore._();

  static final ValueNotifier<List<CapturedPhoto>> photos =
      ValueNotifier<List<CapturedPhoto>>([]);

  static void add(CapturedPhoto photo) {
    photos.value = [photo, ...photos.value];
  }

  static Future<void> remove(String id) async {
    final photo = photos.value.where((p) => p.id == id).firstOrNull;
    if (photo != null) {
      try {
        await File(photo.filePath).delete();
      } catch (_) {}
      photos.value = photos.value.where((p) => p.id != id).toList();
    }
  }
}
