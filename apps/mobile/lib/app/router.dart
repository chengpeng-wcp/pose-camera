import 'package:flutter/material.dart';

import '../features/album/presentation/pages/album_page.dart';
import '../features/camera/presentation/pages/camera_page.dart';
import '../features/pose_library/presentation/pages/pose_library_page.dart';
import '../features/profile/presentation/pages/profile_page.dart';

class AppRouter {
  static const camera = '/';
  static const poseLibrary = '/pose-library';
  static const album = '/album';
  static const profile = '/profile';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case poseLibrary:
        return MaterialPageRoute<void>(
          builder: (_) => const PoseLibraryPage(),
          settings: settings,
        );
      case album:
        return MaterialPageRoute<void>(
          builder: (_) => const AlbumPage(),
          settings: settings,
        );
      case profile:
        return MaterialPageRoute<void>(
          builder: (_) => const ProfilePage(),
          settings: settings,
        );
      case camera:
      default:
        return MaterialPageRoute<void>(
          builder: (_) => const CameraPage(),
          settings: settings,
        );
    }
  }
}
