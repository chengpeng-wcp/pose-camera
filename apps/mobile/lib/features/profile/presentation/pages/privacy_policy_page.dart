import 'package:flutter/material.dart';

import '../../../../shared/widgets/dark_scaffold.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    const sections = [
      '欢迎使用 Pose 相机',
      '感谢您选择使用 Pose 相机。我们高度重视您的隐私，并承诺保护您的个人信息。',
      '1. 信息收集',
      'Pose 相机重视您的隐私。我们仅在提供服务所必需的范围内收集信息。我们不采集敏感生物信息，也不上传原始拍摄内容。',
      '2. 信息使用',
      '离线相机、本地相册等能力在设备侧完成。除非明确说明，我们不会将拍摄内容上传至服务器。',
      '3. 数据安全',
      '我们采取合理的安全措施保护您的个人信息，所有数据传输均使用加密技术。',
      '4. 相机和存储权限',
      '相机权限用于拍摄照片和姿势识别；存储权限用于保存照片及读取用户选择的参考图片。',
      '5. AI 生成功能说明',
      '如后续引入 AI 工具生成内容，将仅在功能说明范围内使用，并明确告知用户。',
      '6. 政策更新',
      '若隐私政策发生变更，我们将通过应用更新或显著位置提示用户。',
      '最后更新时间：2026 年 4 月 22 日',
    ];

    return DarkScaffold(
      title: '隐私协议',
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
