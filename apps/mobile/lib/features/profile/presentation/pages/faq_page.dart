import 'package:flutter/material.dart';

import '../../../../shared/widgets/dark_scaffold.dart';

class FaqPage extends StatelessWidget {
  const FaqPage({super.key});

  @override
  Widget build(BuildContext context) {
    const items = [
      (
        '会员是一次性付费吗？',
        '是的，只需支付 ¥9.9 即可永久解锁所有会员权益，无需订阅或续费。'
      ),
      (
        '支付后多久生效？',
        '支付成功后会员权益立即生效，您可以立刻使用所有高级功能。'
      ),
      (
        '购买会员后，可以退款吗？',
        '由于是数字商品，付费后无法退款。如遇到问题，请尽快通过邮箱联系我们协助解决。'
      ),
      (
        '更换设备后还能使用吗？',
        '会员权益绑定您的账号，更换设备后重新登录即可继续使用。'
      ),
    ];

    return DarkScaffold(
      title: '常见问题',
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF232323),
          borderRadius: BorderRadius.circular(20),
        ),
        child: ListView.separated(
          itemCount: items.length,
          separatorBuilder: (_, __) => const Divider(height: 1, color: Color(0xFF303030)),
          itemBuilder: (context, index) {
            final item = items[index];
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '• ${item.$1}',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    item.$2,
                    style: const TextStyle(color: Colors.white70, height: 1.6),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
