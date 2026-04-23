import 'package:flutter/material.dart';

import '../../../../app/router.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final items = [
      ('语言', '简体中文', AppRouter.languageSettings),
      ('使用条款', null, AppRouter.termsOfUse),
      ('隐私政策', null, AppRouter.privacyPolicy),
      ('分享给好友', null, null),
      ('常见问题', null, AppRouter.faq),
    ];

    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF232323),
              borderRadius: BorderRadius.circular(20),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () {
                Navigator.of(context).pushNamed(AppRouter.login);
              },
              child: const Padding(
                padding: EdgeInsets.all(0),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: Color(0xFF3A3A3A),
                      child: Icon(Icons.pets_outlined, color: Colors.white70),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '立即登录',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            '微信一键登录，使用更多功能',
                            style: TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () {
              Navigator.of(context).pushNamed(AppRouter.membership);
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFD7FF2F),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '会员解锁专属权益',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 12),
                        _UpgradeButton(),
                      ],
                    ),
                  ),
                  SizedBox(width: 12),
                  Icon(Icons.card_membership, color: Colors.black, size: 52),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF232323),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                for (final item in items)
                  _ProfileItem(
                      title: item.$1, value: item.$2, routeName: item.$3),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            '版本信息：V1.0.1',
            style: TextStyle(color: Colors.white54),
          ),
        ],
      ),
    );
  }
}

class _UpgradeButton extends StatelessWidget {
  const _UpgradeButton();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(999),
      ),
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        child: Text(
          '立即升级',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _ProfileItem extends StatelessWidget {
  const _ProfileItem({
    required this.title,
    required this.value,
    required this.routeName,
  });

  final String title;
  final String? value;
  final String? routeName;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: routeName == null
          ? null
          : () {
              Navigator.of(context).pushNamed(routeName!);
            },
      title: Text(title),
      subtitle: title == '语言' ? const Text('设置') : null,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (value != null)
            Text(
              value!,
              style: const TextStyle(color: Colors.white70),
            ),
          const SizedBox(width: 8),
          const Icon(Icons.chevron_right, color: Colors.white70),
        ],
      ),
    );
  }
}
