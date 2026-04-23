import 'package:flutter/material.dart';

import '../../../../shared/widgets/dark_scaffold.dart';

class TermsOfUsePage extends StatelessWidget {
  const TermsOfUsePage({super.key});

  @override
  Widget build(BuildContext context) {
    const sections = [
      '欢迎使用 Pose 相机',
      '感谢您选择使用 Pose 相机。以下条款适用于您在使用本应用过程中的全部服务。',
      '1. 服务说明',
      'Pose 相机是一款帮助用户拍摄更好照片的移动应用。我们持续优化功能体验，但不对所有设备效果作出绝对保证。',
      '2. 用户行为',
      '您需要按照法律法规合理使用本应用，不得利用本服务从事违法或侵权行为。',
      '3. 会员服务',
      '会员权益以应用内展示内容为准，购买后可在登录状态下持续使用相应高级功能。',
      '4. 用户行为规范',
      '禁止上传、发布或分享违法、骚扰、侵犯他人权益的内容。',
      '5. AI 生成内容说明',
      '如后续提供 AI 功能，相关生成结果仅供参考，用户需自行判断使用边界。',
      '6. 知识产权',
      '应用内图标、品牌、界面和文案均受相关法律保护，未经许可不得复制或商用。',
      '7. 免责声明',
      '我们将尽力保障服务稳定，但不对因网络、设备故障等不可抗因素导致的中断承担责任。',
      '8. 服务变更和终止',
      '我们可能根据业务需要对服务内容进行调整，并在必要时暂停或终止部分功能。',
      '最后更新时间：2026 年 4 月 22 日',
    ];

    return DarkScaffold(
      title: '使用条款',
      child: ListView(
        children: sections
            .map(
              (text) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Text(
                  text,
                  style: TextStyle(
                    fontSize: text.contains('欢迎') ? 24 : 15,
                    fontWeight:
                        text.contains(RegExp(r'^\d')) || text.contains('欢迎')
                            ? FontWeight.w700
                            : FontWeight.w400,
                    color:
                        text.contains('最后更新时间') ? Colors.white54 : Colors.white,
                    height: 1.6,
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}
