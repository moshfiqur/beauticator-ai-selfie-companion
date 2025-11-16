import 'dart:convert';

import 'package:beauticator/utils/auth.dart';
import 'package:beauticator/utils/models.dart';

class AppArgs {
  int? selectedPageId;
  String? pageTitle;
  
  // A specific youtube video id, the one user tapped on in
  // the youtube video list page.
  User? user;
  Auth? auth;

  AppArgs({this.auth, this.user});

  dynamic toJson() {
    return {
      "selectedPageId": this.selectedPageId,
      "pageTitle": this.pageTitle,
    };
  }

  String toString() {
    return jsonEncode(this.toJson());
  }
}
