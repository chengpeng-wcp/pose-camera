import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import 'router.dart';

class PoseDuckApp extends StatelessWidget {
  const PoseDuckApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pose鸭',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      onGenerateRoute: AppRouter.onGenerateRoute,
      initialRoute: AppRouter.camera,
    );
  }
}
