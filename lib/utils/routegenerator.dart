import 'package:beauticator/pages/companyhome.dart';
import 'package:beauticator/pages/splash.dart';
import 'package:beauticator/pages/privacy.dart';
import 'package:flutter/material.dart';

import 'package:beauticator/pages/homepage.dart';
import 'package:beauticator/pages/settings.dart';

class RouteGenerator {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case CompanyHomePage.routeName:
        return PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) {
            return PrivacyPage();
          },
          transitionsBuilder: (context, anim, animation, child) {
            return FadeTransition(opacity: anim, child: child);
          },
        );
      case PrivacyPage.routeName:
        return PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) {
            return PrivacyPage();
          },
          transitionsBuilder: (context, anim, animation, child) {
            return FadeTransition(opacity: anim, child: child);
          },
        );
      case SettingsPage.routeName:
        return PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) {
            return SettingsPage();
          },
          transitionsBuilder: (context, anim, animation, child) {
            return FadeTransition(opacity: anim, child: child);
          },
        );
      case HomePage.routeName:
        return PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) {
            return HomePage();
          },
          transitionsBuilder: (context, anim, animation, child) {
            return FadeTransition(opacity: anim, child: child);
          },
        );
      default:
        return PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) {
            return SplashScreen();
          },
          transitionsBuilder: (context, anim, animation, child) {
            return FadeTransition(opacity: anim, child: child);
          },
        );
    }
  }
}
