import 'package:flutter/material.dart';

import '../features/album/presentation/pages/album_page.dart';
import '../features/camera/presentation/pages/camera_page.dart';
import '../features/pose_library/presentation/pages/pose_library_page.dart';
import '../features/profile/presentation/pages/faq_page.dart';
import '../features/profile/presentation/pages/language_settings_page.dart';
import '../features/profile/presentation/pages/login_page.dart';
import '../features/profile/presentation/pages/membership_page.dart';
import '../features/profile/presentation/pages/privacy_policy_page.dart';
import '../features/profile/presentation/pages/profile_page.dart';
import '../features/profile/presentation/pages/terms_of_use_page.dart';

class AppRouter {
  static const camera = '/';
  static const poseLibrary = '/pose-library';
  static const album = '/album';
  static const profile = '/profile';
  static const login = '/login';
  static const membership = '/membership';
  static const languageSettings = '/language-settings';
  static const faq = '/faq';
  static const termsOfUse = '/terms-of-use';
  static const privacyPolicy = '/privacy-policy';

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
      case login:
        return PageRouteBuilder<void>(
          opaque: false,
          pageBuilder: (_, __, ___) => const LoginPage(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          settings: settings,
        );
      case membership:
        return MaterialPageRoute<void>(
          builder: (_) => const MembershipPage(),
          settings: settings,
        );
      case languageSettings:
        return MaterialPageRoute<void>(
          builder: (_) => const LanguageSettingsPage(),
          settings: settings,
        );
      case faq:
        return MaterialPageRoute<void>(
          builder: (_) => const FaqPage(),
          settings: settings,
        );
      case termsOfUse:
        return MaterialPageRoute<void>(
          builder: (_) => const TermsOfUsePage(),
          settings: settings,
        );
      case privacyPolicy:
        return MaterialPageRoute<void>(
          builder: (_) => const PrivacyPolicyPage(),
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
