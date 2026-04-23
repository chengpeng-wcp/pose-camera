import 'package:flutter/material.dart';

class PoseLibraryPage extends StatelessWidget {
  const PoseLibraryPage({super.key});

  @override
  Widget build(BuildContext context) {
    const categories = [
      '旅行 / 打卡',
      '探店 / 咖啡馆',
      '校园 / 毕业',
      '海边 / 自然',
      '街头 / 潮拍',
      '居家 / 情绪',
      '古风 / 汉服',
      '生日 / 纪念',
      '运动 / 活力',
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Pose 库')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const _TopTabs(),
            const SizedBox(height: 16),
            Expanded(
              child: Row(
                children: [
                  SizedBox(
                    width: 116,
                    child: ListView.separated(
                      itemCount: categories.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final selected = index == 0;
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? const Color(0xFF232323)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            categories[index],
                            style: TextStyle(
                              color: selected ? Colors.white : Colors.white70,
                              fontWeight:
                                  selected ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: GridView.builder(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 0.72,
                          ),
                      itemCount: 8,
                      itemBuilder: (context, index) {
                        final badge = index == 0
                            ? '基础'
                            : (index > 4 ? '高级' : '基础');
                        return _PoseCard(badge: badge, featured: index == 0);
                      },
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

class _TopTabs extends StatelessWidget {
  const _TopTabs();

  @override
  Widget build(BuildContext context) {
    const items = [
      ('热门场景', Icons.storefront_outlined),
      ('风格气质', Icons.style_outlined),
      ('拍摄景别', Icons.accessibility_new_outlined),
      ('拍摄人数', Icons.groups_outlined),
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: items.map((item) {
        final selected = item.$1 == '热门场景';
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: selected ? const Color(0xFF2A3214) : const Color(0xFF232323),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: selected ? const Color(0xFFD7FF2F) : Colors.transparent,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    item.$2,
                    color: selected ? const Color(0xFFD7FF2F) : Colors.white70,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.$1,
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
        );
      }).toList(),
    );
  }
}

class _PoseCard extends StatelessWidget {
  const _PoseCard({
    required this.badge,
    required this.featured,
  });

  final String badge;
  final bool featured;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF2B2B2B),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Container(
                color: featured ? const Color(0xFF777777) : const Color(0xFFD0D0D0),
              ),
            ),
          ),
          Positioned(
            top: 10,
            right: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: badge == '高级'
                    ? const Color(0xFFD7FF2F)
                    : Colors.white.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                badge,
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
    );
  }
}
