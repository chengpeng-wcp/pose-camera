import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'album_models.dart';

class AlbumStore {
  AlbumStore._();

  static const _photosKey = 'album.photos';

  static final ValueNotifier<List<CapturedPhoto>> photos =
      ValueNotifier<List<CapturedPhoto>>([]);
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
    await _restore();
  }

  static Future<void> add(CapturedPhoto photo) async {
    photos.value = [photo, ...photos.value];
    await _persist();
  }

  static Future<void> remove(String id) async {
    final photo = photos.value.where((p) => p.id == id).firstOrNull;
    if (photo != null) {
      try {
        await File(photo.filePath).delete();
      } catch (_) {}
      photos.value = photos.value.where((p) => p.id != id).toList();
      await _persist();
    }
  }

  static Future<void> _restore() async {
    final raw = _prefs?.getString(_photosKey);
    if (raw == null || raw.isEmpty) {
      photos.value = [];
      return;
    }

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      final restored = decoded
          .map((item) => CapturedPhoto.fromJson(item as Map<String, dynamic>))
          .where((photo) => File(photo.filePath).existsSync())
          .toList();
      photos.value = restored;
      if (restored.length != decoded.length) {
        await _persist();
      }
    } catch (_) {
      photos.value = [];
      await _prefs?.remove(_photosKey);
    }
  }

  static Future<void> _persist() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    _prefs = prefs;
    final raw = jsonEncode(
      photos.value.map((photo) => photo.toJson()).toList(),
    );
    await prefs.setString(_photosKey, raw);
  }
}
