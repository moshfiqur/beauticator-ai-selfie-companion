import 'package:beauticator/utils/apptheme.dart';
import 'package:flutter/material.dart';

import 'package:webview_flutter/webview_flutter.dart';

class PrivacyPage extends StatelessWidget {
  static const String routeName = "privacy";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.primaryColor,
        title: Container(
          child: Center(
            child: Text(
              'Privacy Policy',
              style: TextStyle(fontSize: 20.0, fontWeight: FontWeight.bold),
            ),
          ),
          margin: EdgeInsets.only(right: 48),
        ),
      ),
      body: Container(
        padding: const EdgeInsets.all(10),
        child: WebViewWidget(
          controller: WebViewController()
            ..setJavaScriptMode(JavaScriptMode.unrestricted)
            ..loadRequest(
              Uri.parse(
                'https://intelligentandcute.com/privacy/beauticator.html',
              ),
            ),
        ),
      ),
    );
  }
}
