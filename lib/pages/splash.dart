import 'package:beauticator/utils/appthemechangenotifier.dart';
import 'package:flutter/material.dart';

import 'package:beauticator/pages/homepage.dart';
import 'package:beauticator/utils/appdataprovider.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class SplashScreen extends StatefulWidget {
  static const routeName = 'splash';

  @override
  State<StatefulWidget> createState() {
    return new _SplashScreenState();
  }
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  final int delayedAmount = 200;

  final AppNavNotifier appNavNotifier = new AppNavNotifier();

  _SplashScreenState();

  @override
  void didChangeDependencies() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      _initImportantData();
    });

    super.didChangeDependencies();
  }

  Future<void> _initImportantData() async {
    if (!Provider.of<AppDataProvider>(context, listen: false)
        .auth
        .isLoggedIn()) {
      await Provider.of<AppDataProvider>(context, listen: false).auth.init();
    }

    await Provider.of<AppDataProvider>(context, listen: false).initMLModels();

    Future.delayed(Duration(milliseconds: 2000), () {}).then((dynamic _) {
      Navigator.pushNamed(context, HomePage.routeName);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        height: MediaQuery.of(context).size.height,
        width: MediaQuery.of(context).size.width,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF282a57), Colors.black],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            Shimmer.fromColors(
              period: Duration(milliseconds: 1500),
              baseColor: Color(0xff7f00ff),
              highlightColor: Color(0xffe100ff),
              child: Container(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  "Beauticator",
                  style: TextStyle(
                    fontSize: 46.0,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
