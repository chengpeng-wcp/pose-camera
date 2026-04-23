import 'package:flutter/material.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black.withValues(alpha: 0.55),
      body: SafeArea(
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            decoration: const BoxDecoration(
              color: Color(0xFF232323),
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Spacer(),
                    const Text(
                      '欢迎登录 Pose 相机',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    color: Colors.black,
                  ),
                  child: const Center(
                    child: Text(
                      'Pose鸭',
                      style: TextStyle(
                        color: Color(0xFFD7FF2F),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const _LoginButton(
                  label: '微信登录',
                  icon: Icons.chat_bubble_outline,
                  expanded: true,
                  onTap: _noop,
                ),
                const SizedBox(height: 14),
                const Row(
                  children: [
                    Expanded(
                      child: _LoginButton(
                        label: '谷歌登录',
                        icon: Icons.g_mobiledata,
                        onTap: _noop,
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: _LoginButton(
                        label: 'Apple 登录',
                        icon: Icons.apple,
                        onTap: _noop,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.radio_button_unchecked,
                        size: 18, color: Colors.white38),
                    SizedBox(width: 8),
                    Text('已阅读并同意', style: TextStyle(color: Colors.white54)),
                    SizedBox(width: 8),
                    Text('隐私政策', style: TextStyle(fontWeight: FontWeight.w700)),
                    SizedBox(width: 8),
                    Text('|', style: TextStyle(color: Colors.white38)),
                    SizedBox(width: 8),
                    Text('使用条款', style: TextStyle(fontWeight: FontWeight.w700)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LoginButton extends StatelessWidget {
  const _LoginButton({
    required this.label,
    required this.icon,
    required this.onTap,
    this.expanded = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      width: expanded ? double.infinity : null,
      child: ElevatedButton.icon(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF3A3A3A),
          foregroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        icon: Icon(icon),
        label: Text(label),
      ),
    );
  }
}

void _noop() {}
