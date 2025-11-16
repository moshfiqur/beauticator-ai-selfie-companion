import 'package:beauticator/pages/splash.dart';
import 'package:beauticator/utils/models.dart';
import 'package:flutter/material.dart';

class AppThemeChangeNotifier extends ChangeNotifier {
  bool isDarkMode = false;

  void updateTheme(bool isDarkMode) {
    this.isDarkMode = isDarkMode;
    notifyListeners();
  }
}

class AppNavNotifier extends ChangeNotifier {
  String routeName = SplashScreen.routeName;

  void updateRoute(String routeName) {
    if (this.routeName == routeName) {
      return;
    }
    
    this.routeName = routeName;
    notifyListeners();
  }

  String getRouteName() {
    return this.routeName;
  }
}

class HomepageStateNotifier extends ChangeNotifier {
  HomepageState currentState = HomepageState.INITIAL;
  
  void updateState(HomepageState newState) {
    this.currentState = newState;
    notifyListeners();
  }

  HomepageState getState() {
    return this.currentState;
  }
}