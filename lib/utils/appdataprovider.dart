import 'dart:io';
import 'package:beauticator/utils/apputil.dart';
import 'package:firebase_ml_model_downloader/firebase_ml_model_downloader.dart';
import 'package:flutter/material.dart';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:beauticator/utils/appargs.dart';
import 'package:beauticator/utils/appthemechangenotifier.dart';
import 'package:beauticator/utils/auth.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

class AppDataProvider extends ChangeNotifier {
  final Auth auth = Auth();
  final FlutterSecureStorage localStorage = FlutterSecureStorage();
  final Future<Directory> appDocDir = getApplicationDocumentsDirectory();
  final AppArgs appArgs = AppArgs();
  final AppNavNotifier appNavNotifier = AppNavNotifier();

  final String _genderDetectionModelName = 'Gender-Detector';
  final String _objectDetectionModelName = 'SSD-MobileNet-Object-Detector';
  final String _maleBeauticatorModelName = 'Beauticator-Male';
  final String _femaleBeauticatorModelName = 'Beauticator-Female';

  late final FirebaseCustomModel genderDetectionModel;
  late FirebaseCustomModel objectDetectionModel;
  late FirebaseCustomModel maleBeauticatorModel;
  late FirebaseCustomModel femaleBeauticatorModel;

  late String genderLabelsFilePath;
  late String objectLabelsFilePath;
  late String maleLabelsFilePath;
  late String femaleLabelsFilePath;

  static AppDataProvider getInstance(BuildContext context) {
    return Provider.of<AppDataProvider>(context, listen: false);
  }

  Future<void> initMLModels() async {
    final modelDownloadConditions = FirebaseModelDownloadConditions(
      iosAllowsCellularAccess: true,
      iosAllowsBackgroundDownloading: false,
      androidChargingRequired: false,
      androidWifiRequired: false,
      androidDeviceIdleRequired: false,
    );

    genderLabelsFilePath = await AppUtil.getGenderLabelsFilePath();
    objectLabelsFilePath = await AppUtil.getObjectLabelsFilePath();
    maleLabelsFilePath = await AppUtil.getMaleLabelsFilePath();
    femaleLabelsFilePath = await AppUtil.getFemaleLabelsFilePath();

    genderDetectionModel = await FirebaseModelDownloader.instance.getModel(
      _genderDetectionModelName,
      FirebaseModelDownloadType.localModelUpdateInBackground,
      modelDownloadConditions,
    );

    objectDetectionModel = await FirebaseModelDownloader.instance.getModel(
      _objectDetectionModelName,
      FirebaseModelDownloadType.localModelUpdateInBackground,
      modelDownloadConditions,
    );

    maleBeauticatorModel = await FirebaseModelDownloader.instance.getModel(
      _maleBeauticatorModelName,
      FirebaseModelDownloadType.localModelUpdateInBackground,
      modelDownloadConditions,
    );

    femaleBeauticatorModel = await FirebaseModelDownloader.instance.getModel(
      _femaleBeauticatorModelName,
      FirebaseModelDownloadType.localModelUpdateInBackground,
      modelDownloadConditions,
    );
  }
}
