import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_phoenix/flutter_phoenix.dart';

import 'package:beauticator/pages/splash.dart';
import 'package:beauticator/utils/appthemechangenotifier.dart';
import 'package:beauticator/utils/apptheme.dart';
import 'package:beauticator/utils/routegenerator.dart';
import 'package:beauticator/utils/appdataprovider.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  ByteData data =
      await PlatformAssetBundle().load('assets/ca/lets-encrypt-r3.pem');
  SecurityContext.defaultContext
      .setTrustedCertificatesBytes(data.buffer.asUint8List());

  await SentryFlutter.init(
    (options) {
      options.dsn =
          'https://your-project-url-to.sentry.io/your-project-id';
      // Set tracesSampleRate to 1.0 to capture 100% of transactions for performance monitoring.
      // We recommend adjusting this value in production.
      options.tracesSampleRate = 1.0;
      options.debug = true;
      options.diagnosticLevel = SentryLevel.error;
    },
    appRunner: () => runApp(
      Phoenix(
        child: ChangeNotifierProvider<AppThemeChangeNotifier>(
          create: (context) {
            return AppThemeChangeNotifier();
          },
          child: CoreApp(),
        ),
      ),
    ),
  );
}

class CoreApp extends StatelessWidget {
  CoreApp();

  @override
  Widget build(BuildContext context) {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    return ChangeNotifierProvider<AppDataProvider>(
      create: (context) {
        return AppDataProvider();
      },
      child: MaterialApp(
        title: 'Beauticator',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: SplashScreen(),
        themeMode: ThemeMode.dark,
        initialRoute: SplashScreen.routeName,
        onGenerateRoute: (settings) {
          return RouteGenerator.generateRoute(settings);
        },
      ),
    );
  }
}
