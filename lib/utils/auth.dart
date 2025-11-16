import 'dart:async';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:beauticator/utils/apputil.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

class Auth {
  final FlutterSecureStorage localStorage = new FlutterSecureStorage();

  String? _token;
  String? deviceId;

  Future<void> init() async {
    try {
      final userCredential = await FirebaseAuth.instance.signInAnonymously();
      this._token = await userCredential.user!.getIdToken();
      this.localStorage.write(key: "token", value: this._token);

      this.deviceId = await this.localStorage.read(key: "deviceId");
      if (this.deviceId == null) {
        this.deviceId = await AppUtil.getDeviceId();
        this.localStorage.write(key: "deviceId", value: this.deviceId);
      }
    } catch (e, stacktrace) {
      Sentry.captureException(e, stackTrace: stacktrace);
    }
  }

  bool isLoggedIn() {
    return this._token != null;
  }
}
