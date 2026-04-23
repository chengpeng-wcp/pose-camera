import 'package:flutter/material.dart';

import '../../data/pose_library_api.dart';
import '../../data/pose_library_models.dart';
import '../pose_selection_store.dart';

class PoseLibraryPage extends StatefulWidget {
  const PoseLibraryPage({super.key});

  @override
  State<PoseLibraryPage> createState() => _PoseLibraryPageState();
}

class _PoseLibraryPageState extends State<PoseLibraryPage> {
  final PoseLibraryApi _api = PoseLibraryApi();

  late Future<void> _initialLoad;
  String? _selectedType;
  String? _selectedCategoryId;
  bool _isLoadingPoses = false;
  bool _hasLoadError = false;
  List<PoseCategory> _categories = const [];
  List<PoseItem> _poses = const [];

  @override
  void initState() {
    super.initState();
    _initialLoad = _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    try {
      final categories = await _api.fetchCategories();
      final selectedType = categories.isEmpty ? null : categories.first.type;
      final visibleCategories = categories
          .where((category) => category.type == selectedType)
          .toList();
      final selectedCategoryId =
          visibleCategories.isEmpty ? null : visibleCategories.first.id;
      final poses = await _api.fetchPoses(categoryId: selectedCategoryId);

      _categories = categories;
      _poses = poses;
      _selectedType = selectedType;
      _selectedCategoryId = selectedCategoryId;
      _hasLoadError = false;
    } catch (_) {
      _hasLoadError = true;
      rethrow;
    }
  }

  Future<void> _selectType(String type) async {
    if (_selectedType == type) {
      return;
    }

    final categories = _categories.where((item) => item.type == type).toList();
    final nextCategoryId = categories.isEmpty ? null : categories.first.id;

    setState(() {
      _selectedType = type;
      _selectedCategoryId = nextCategoryId;
      _isLoadingPoses = true;
    });

    try {
      final poses = await _api.fetchPoses(categoryId: nextCategoryId);

      if (!mounted) {
        return;
      }

      setState(() {
        _poses = poses;
        _isLoadingPoses = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }

      setState(() {
        _isLoadingPoses = false;
      });
    }
  }

  Future<void> _selectCategory(String? categoryId) async {
    if (_selectedCategoryId == categoryId) {
      return;
    }

    setState(() {
      _selectedCategoryId = categoryId;
      _isLoadingPoses = true;
    });

    try {
      final poses = await _api.fetchPoses(categoryId: categoryId);

      if (!mounted) {
        return;
      }

      setState(() {
        _poses = poses;
        _isLoadingPoses = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }

      setState(() {
        _isLoadingPoses = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pose Library')),
      body: FutureBuilder<void>(
        future: _initialLoad,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError || _hasLoadError) {
            return _ErrorState(
              onRetry: () {
                setState(() {
                  _initialLoad = _loadInitialData();
                });
              },
            );
          }

          final categoryTypes =
              _categories.map((category) => category.type).toSet().toList();
          final visibleCategories = _categories
              .where((category) => category.type == _selectedType)
              .toList();

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _TopTabs(
                  items: categoryTypes,
                  selectedType: _selectedType,
                  onSelected: _selectType,
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: Row(
                    children: [
                      SizedBox(
                        width: 116,
                        child: ListView.separated(
                          itemCount: visibleCategories.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final category = visibleCategories[index];
                            final selected = category.id == _selectedCategoryId;
                            return GestureDetector(
                              onTap: () => _selectCategory(category.id),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? const Color(0xFF232323)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: selected
                                        ? const Color(0xFFD7FF2F)
                                        : Colors.white10,
                                  ),
                                ),
                                child: Text(
                                  category.name,
                                  style: TextStyle(
                                    color: selected
                                        ? Colors.white
                                        : Colors.white70,
                                    fontWeight: selected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 180),
                          child: _isLoadingPoses
                              ? const Center(child: CircularProgressIndicator())
                              : _PoseGrid(
                                  poses: _poses,
                                  onPoseSelected: (pose) {
                                    PoseSelectionStore.select(pose);
                                    Navigator.of(context).pop();
                                  },
                                ),
                        ),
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

class _TopTabs extends StatelessWidget {
  const _TopTabs({
    required this.items,
    required this.selectedType,
    required this.onSelected,
  });

  final List<String> items;
  final String? selectedType;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: items.map((item) {
        final selected = item == selectedType;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: GestureDetector(
              onTap: () => onSelected(item),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: selected
                      ? const Color(0xFF2A3214)
                      : const Color(0xFF232323),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color:
                        selected ? const Color(0xFFD7FF2F) : Colors.transparent,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      _iconForType(item),
                      color:
                          selected ? const Color(0xFFD7FF2F) : Colors.white70,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _labelForType(item),
                      style: TextStyle(
                        fontSize: 12,
                        color:
                            selected ? const Color(0xFFD7FF2F) : Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  static String _labelForType(String type) {
    switch (type) {
      case 'scene':
        return 'Scene';
      case 'style':
        return 'Style';
      case 'people_count':
        return 'People';
      default:
        return type;
    }
  }

  static IconData _iconForType(String type) {
    switch (type) {
      case 'scene':
        return Icons.storefront_outlined;
      case 'style':
        return Icons.style_outlined;
      case 'people_count':
        return Icons.groups_outlined;
      default:
        return Icons.category_outlined;
    }
  }
}

class _PoseGrid extends StatelessWidget {
  const _PoseGrid({
    required this.poses,
    required this.onPoseSelected,
  });

  final List<PoseItem> poses;
  final ValueChanged<PoseItem> onPoseSelected;

  @override
  Widget build(BuildContext context) {
    if (poses.isEmpty) {
      return const Center(
        child: Text(
          'No poses in this category yet.',
          style: TextStyle(color: Colors.white70),
        ),
      );
    }

    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.62,
      ),
      itemCount: poses.length,
      itemBuilder: (context, index) {
        final pose = poses[index];
        return _PoseCard(
          pose: pose,
          onTap: () => onPoseSelected(pose),
        );
      },
    );
  }
}

class _PoseCard extends StatelessWidget {
  const _PoseCard({
    required this.pose,
    required this.onTap,
  });

  final PoseItem pose;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF2B2B2B),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(18),
                      ),
                      child: pose.coverUrl == null
                          ? Container(color: const Color(0xFF777777))
                          : Image.network(
                              pose.coverUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) {
                                return Container(
                                    color: const Color(0xFF777777));
                              },
                            ),
                    ),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: pose.level == 'advanced'
                            ? const Color(0xFFD7FF2F)
                            : Colors.white.withValues(alpha: 0.78),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        pose.level,
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pose.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    pose.description ?? 'Ready for camera alignment.',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${pose.peopleCount} people',
                    style: const TextStyle(
                      color: Color(0xFFD7FF2F),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Could not load pose library.',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            const Text(
              'Make sure the API server is running on port 3000.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onRetry,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
