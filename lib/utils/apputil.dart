import 'package:device_info/device_info.dart';
import 'dart:io';

import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/services.dart' show rootBundle;

class AppUtil {
  static List<String> labelGenders = ['female', 'male'];
  static List<String> labelMale = [
    'male_explicit_1',
    'male_muscular',
    'male_ok',
    'male_selfie',
  ];
  static List<String> labelFemale = [
    'female_bikini_1',
    'female_bikini_2',
    'female_bikini_3',
    'female_ok',
    'female_selfie',
  ];

  // No bundled sample people images; removed to avoid redistributing third-party assets.

  static getGenderLabelsFilePath() async {
    final Directory directory = await getApplicationDocumentsDirectory();
    final File labelFile = File(directory.path + '/labels_gender.txt');
    if (labelFile.existsSync()) {
      return labelFile.path;
    }

    labelFile.writeAsString(labelGenders.join("\n"));
    return labelFile.path;
  }

  static getMaleLabelsFilePath() async {
    final Directory directory = await getApplicationDocumentsDirectory();
    final File labelFile = File(directory.path + '/labels_male.txt');
    if (labelFile.existsSync()) {
      return labelFile.path;
    }

    labelFile.writeAsString(labelMale.join("\n"));
    return labelFile.path;
  }

  static getFemaleLabelsFilePath() async {
    final Directory directory = await getApplicationDocumentsDirectory();
    final File labelFile = File(directory.path + '/labels_female.txt');
    if (labelFile.existsSync()) {
      return labelFile.path;
    }

    labelFile.writeAsString(labelFemale.join("\n"));
    return labelFile.path;
  }

  static getObjectLabelsFilePath() async {
    final Directory directory = await getApplicationDocumentsDirectory();
    final File labelFile = File(directory.path + '/labels_object.txt');
    if (labelFile.existsSync()) {
      return labelFile.path;
    }

    String objectLabels = await rootBundle.loadString(
      "assets/models/labels_object.txt",
    );
    labelFile.writeAsString(objectLabels);
    return labelFile.path;
  }

  static Future<String> getDeviceId() async {
    var deviceInfo = DeviceInfoPlugin();
    if (Platform.isIOS) {
      var iosDeviceInfo = await deviceInfo.iosInfo;
      return iosDeviceInfo.identifierForVendor; // unique ID on iOS
    } else {
      var androidDeviceInfo = await deviceInfo.androidInfo;
      return androidDeviceInfo.androidId; // unique ID on Android
    }
  }

  // Previously returned a random bundled sample image; now removed.

  static String formatPredictionPercentage(double value) {
    value = value * 100;
    // return value.toStringAsFixed(value.truncateToDouble() == value ? 0 : 2);
    return value.toStringAsFixed(0);
  }

  static String getCurrentDateTime({String format = "yyyy-MM-dd hh:mm:ss"}) {
    String now = DateFormat(format).format(DateTime.now());

    return now;
  }
}
