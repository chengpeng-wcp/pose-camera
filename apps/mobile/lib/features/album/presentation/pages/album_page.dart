import 'dart:io';

import 'package:flutter/material.dart';
import 'package:gal/gal.dart';

import '../../data/album_models.dart';
import '../../data/album_store.dart';

class AlbumPage extends StatefulWidget {
  const AlbumPage({super.key});

  @override
  State<AlbumPage> createState() => _AlbumPageState();
}

class _AlbumPageState extends State<AlbumPage> {
  bool selectionMode = false;
  int? previewIndex;
  final Set<String> selectedIds = {};

  void _toggleSelectionMode() {
    setState(() {
      selectionMode = !selectionMode;
      if (!selectionMode) {
        selectedIds.clear();
        previewIndex = null;
      }
    });
  }

  Future<void> _deleteSelected() async {
    final idsToDelete = Set<String>.from(selectedIds);
    for (final id in idsToDelete) {
      await AlbumStore.remove(id);
    }
    setState(() {
      selectedIds.clear();
      selectionMode = false;
      previewIndex = null;
    });
  }

  Future<void> _saveSelectedToGallery(List<CapturedPhoto> photos) async {
    final selectedPhotos = photos
        .where((photo) => selectedIds.contains(photo.id))
        .toList();
    if (selectedPhotos.isEmpty) return;

    try {
      var hasAccess = await Gal.hasAccess(toAlbum: true);
      if (!hasAccess) {
        await Gal.requestAccess(toAlbum: true);
        hasAccess = await Gal.hasAccess(toAlbum: true);
      }
      if (!hasAccess) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('没有系统相册权限')),
        );
        return;
      }

      var savedCount = 0;
      for (final photo in selectedPhotos) {
        if (!await File(photo.filePath).exists()) continue;
        await Gal.putImage(photo.filePath, album: 'PoseDuck');
        savedCount++;
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            savedCount == selectedPhotos.length
                ? '已保存到系统相册'
                : '已保存 $savedCount/${selectedPhotos.length} 张到系统相册',
          ),
        ),
      );
    } on GalException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('保存失败：${e.type.message}')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('保存失败，请稍后重试')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF171717),
      appBar: AppBar(
        title: const Text('相册'),
        actions: [
          TextButton(
            onPressed: _toggleSelectionMode,
            child: Text(selectionMode ? '取消' : '选择'),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: ValueListenableBuilder<List<CapturedPhoto>>(
        valueListenable: AlbumStore.photos,
        builder: (context, photos, _) {
          final showPreview = previewIndex != null &&
              !selectionMode &&
              previewIndex! < photos.length;

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: showPreview
                        ? _AlbumPreview(photo: photos[previewIndex!])
                        : photos.isEmpty
                            ? const _EmptyState()
                            : GridView.builder(
                                key: ValueKey(selectionMode),
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 3,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                  childAspectRatio: 0.78,
                                ),
                                itemCount: photos.length,
                                itemBuilder: (context, index) {
                                  final photo = photos[index];
                                  final selected =
                                      selectedIds.contains(photo.id);
                                  return GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        if (selectionMode) {
                                          if (selected) {
                                            selectedIds.remove(photo.id);
                                          } else {
                                            selectedIds.add(photo.id);
                                          }
                                        } else {
                                          previewIndex = index;
                                        }
                                      });
                                    },
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          child: Image.file(
                                            File(photo.filePath),
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) =>
                                                Container(
                                              color: const Color(0xFFD0D0D0),
                                            ),
                                          ),
                                        ),
                                        if (photo.poseTitle != null)
                                          Positioned(
                                            left: 8,
                                            bottom: 8,
                                            right: 8,
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 6,
                                                      vertical: 3),
                                              decoration: BoxDecoration(
                                                color: Colors.black
                                                    .withValues(alpha: 0.55),
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                              child: Text(
                                                photo.poseTitle!,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 10,
                                                ),
                                              ),
                                            ),
                                          ),
                                        if (selectionMode)
                                          Positioned(
                                            top: 10,
                                            right: 10,
                                            child: Container(
                                              width: 24,
                                              height: 24,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: selected
                                                    ? const Color(0xFFD7FF2F)
                                                    : Colors.white
                                                        .withValues(
                                                            alpha: 0.18),
                                                border: Border.all(
                                                    color: Colors.white),
                                              ),
                                              child: selected
                                                  ? const Icon(Icons.check,
                                                      size: 16,
                                                      color: Colors.black)
                                                  : null,
                                            ),
                                          ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                  ),
                ),
                if (selectionMode && selectedIds.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 12, bottom: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        OutlinedButton(
                          onPressed: _deleteSelected,
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.black,
                            side: BorderSide.none,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 22, vertical: 14),
                          ),
                          child: Text('删除 (${selectedIds.length})'),
                        ),
                        const SizedBox(width: 16),
                        FilledButton(
                          onPressed: () => _saveSelectedToGallery(photos),
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFFD7FF2F),
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 22, vertical: 14),
                          ),
                          child: const Text('保存到手机相册'),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _AlbumPreview extends StatelessWidget {
  const _AlbumPreview({required this.photo});

  final CapturedPhoto photo;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Center(
          child: Image.file(
            File(photo.filePath),
            fit: BoxFit.contain,
            width: double.infinity,
            errorBuilder: (_, __, ___) => const Center(
              child: Icon(Icons.broken_image, color: Colors.white54, size: 64),
            ),
          ),
        ),
        if (photo.poseTitle != null)
          Positioned(
            bottom: 16,
            left: 16,
            right: 16,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                photo.poseTitle!,
                style: const TextStyle(color: Colors.white, fontSize: 14),
              ),
            ),
          ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.photo_library_outlined,
              color: Colors.white24, size: 64),
          SizedBox(height: 16),
          Text(
            '还没有照片\n去 Camera 页拍一张吧',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white38, fontSize: 16),
          ),
        ],
      ),
    );
  }
}
