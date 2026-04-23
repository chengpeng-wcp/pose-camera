import 'package:flutter/material.dart';

class AlbumPage extends StatelessWidget {
  const AlbumPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('相册'),
        actions: [
          TextButton(
            onPressed: () {},
            child: const Text('选择'),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: GridView.builder(
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.78,
                    ),
                itemCount: 8,
                itemBuilder: (context, index) {
                  final selected = index == 0;
                  return Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFD0D0D0),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: selected
                        ? const Align(
                            alignment: Alignment.topRight,
                            child: Padding(
                              padding: EdgeInsets.all(10),
                              child: CircleAvatar(
                                radius: 12,
                                backgroundColor: Color(0xFFD7FF2F),
                                child: Icon(
                                  Icons.check,
                                  size: 16,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                          )
                        : null,
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton(
                    onPressed: () {},
                    child: const Text('删除'),
                  ),
                  const SizedBox(width: 16),
                  FilledButton(
                    onPressed: () {},
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFD7FF2F),
                      foregroundColor: Colors.black,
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
