import 'package:flutter/material.dart';

class AlbumPage extends StatefulWidget {
  const AlbumPage({super.key});

  @override
  State<AlbumPage> createState() => _AlbumPageState();
}

class _AlbumPageState extends State<AlbumPage> {
  bool selectionMode = false;
  int? previewIndex;
  final Set<int> selectedIndexes = {0};

  @override
  Widget build(BuildContext context) {
    final showPreview = previewIndex != null && !selectionMode;

    return Scaffold(
      backgroundColor: const Color(0xFF171717),
      appBar: AppBar(
        title: const Text('相册'),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                selectionMode = !selectionMode;
                if (!selectionMode) {
                  previewIndex = null;
                }
              });
            },
            child: Text(selectionMode ? '取消' : '选择'),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: showPreview
                    ? _AlbumPreview(index: previewIndex!)
                    : GridView.builder(
                        key: ValueKey(selectionMode),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.78,
                        ),
                        itemCount: 5,
                        itemBuilder: (context, index) {
                          final selected = selectedIndexes.contains(index);
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                if (selectionMode) {
                                  if (selected) {
                                    selectedIndexes.remove(index);
                                  } else {
                                    selectedIndexes.add(index);
                                  }
                                } else {
                                  previewIndex = index;
                                }
                              });
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFFD0D0D0),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: selectionMode
                                  ? Align(
                                      alignment: Alignment.topRight,
                                      child: Padding(
                                        padding: const EdgeInsets.all(10),
                                        child: Container(
                                          width: 24,
                                          height: 24,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: selected
                                                ? const Color(0xFFD7FF2F)
                                                : Colors.white
                                                    .withValues(alpha: 0.18),
                                            border:
                                                Border.all(color: Colors.white),
                                          ),
                                          child: selected
                                              ? const Icon(
                                                  Icons.check,
                                                  size: 16,
                                                  color: Colors.black,
                                                )
                                              : null,
                                        ),
                                      ),
                                    )
                                  : null,
                            ),
                          );
                        },
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      side: BorderSide.none,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 22, vertical: 14),
                    ),
                    child: const Text('删除'),
                  ),
                  const SizedBox(width: 16),
                  FilledButton(
                    onPressed: () {},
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
      ),
    );
  }
}

class _AlbumPreview extends StatelessWidget {
  const _AlbumPreview({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: const Color(0xFFD0D0D0),
    );
  }
}
