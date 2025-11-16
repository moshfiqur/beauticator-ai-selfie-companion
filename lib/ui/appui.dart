import 'package:beauticator/utils/apptheme.dart';
import 'package:flutter/material.dart';

import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';

class AppUI {
  ///
  /// Returns a generic loading effect on page.
  /// Better to use on setState()
  ///
  static Widget buildWaitingScreen() {
    return Scaffold(
      body: Container(
        alignment: Alignment.center,
        child: CircularProgressIndicator(),
      ),
    );
  }

  static Widget buildOfflineScreen() {
    return Scaffold(
      body: Container(
        alignment: Alignment.center,
        child: Text(
            "Your device has no active internet connection. Please check your internet connection."),
      ),
    );
  }

  static Widget buildErrorScreen(String message) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          automaticallyImplyLeading: true,
          title: Text("Error"),
        ),
        body: Center(
          child: Container(
            child: Text(message),
          ),
        ),
      ),
    );
  }

  static Widget imageLoadingBuilder(
      BuildContext context, Widget child, ImageChunkEvent loadingProgress) {
    if (loadingProgress == null) {
      return child;
    }
    return Container(
      height: 200.0,
      child: Center(
        child: CircularProgressIndicator(
          value: loadingProgress.expectedTotalBytes != null
              ? loadingProgress.cumulativeBytesLoaded /
                  loadingProgress.expectedTotalBytes!
              : null,
        ),
      ),
    );
  }

  static String convertMsToFormattedDateString(int timestamp, bool onlyDate) {
    DateTime now = new DateTime.now();
    DateTime dt = new DateTime.fromMillisecondsSinceEpoch(timestamp);

    // String formattedDate = format.format(dt);
    String formattedDate;

    if (now.day == dt.day) {
      formattedDate = (new DateFormat('hh:mm')).format(dt);
    } else if (now.day == dt.day + 1) {
      formattedDate = 'YESTERDAY';
    } else {
      if (onlyDate) {
        formattedDate = (new DateFormat('dd/MM/yyyy')).format(dt);
      } else {
        formattedDate = (new DateFormat('dd/MM/yyyy hh:mm')).format(dt);
      }
    }

    return formattedDate;
  }

  static void showErrorToast(String message) {
    Fluttertoast.showToast(
        backgroundColor: AppTheme.darkColor.shade50,
        msg: message,
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        textColor: Colors.red,
        fontSize: 16.0);
  }

  static void showStatusToast(String message) {
    Fluttertoast.showToast(
        msg: message,
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: AppTheme.darkColor.shade50,
        textColor: Colors.white,
        fontSize: 16.0);
  }

  // static void showDialog(String message) {
  //   AlertDialog(
  //     title: Text('Reset settings?'),
  //     content:
  //         Text('This will reset your device to its default factory settings.'),
  //     actions: [
  //       FlatButton(
  //         textColor: Color(0xFF6200EE),
  //         onPressed: () {},
  //         child: Text('CANCEL'),
  //       ),
  //       FlatButton(
  //         textColor: Color(0xFF6200EE),
  //         onPressed: () {},
  //         child: Text('ACCEPT'),
  //       ),
  //     ],
  //   );
  // }
}
