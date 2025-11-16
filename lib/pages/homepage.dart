import 'dart:async';
import 'dart:io';
import 'package:beauticator/pages/settings.dart';
import 'package:beauticator/ui/appui.dart';
import 'package:beauticator/utils/appdataprovider.dart';
import 'package:beauticator/utils/apptheme.dart';
import 'package:beauticator/utils/apputil.dart';
import 'package:beauticator/utils/models.dart';
import 'package:device_info/device_info.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:photofilters/photofilters.dart';
import 'package:provider/provider.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:tflite/tflite.dart';
import 'package:share/share.dart';
import 'package:image_gallery_saver/image_gallery_saver.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:image_size_getter/image_size_getter.dart';
import 'package:image_size_getter/file_input.dart';
import 'package:image/image.dart' as imageLib;
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:path/path.dart' as path;
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter_phoenix/flutter_phoenix.dart';

class HomePageStateNotifier extends ChangeNotifier {
  static const int INITIAL = 0;
  static const int USER_SELECTING_IMAGE = 1;
  static const int USER_SELECT_IMAGE_ERROR = 2;
  static const int USER_SELECT_IMAGE_SUCCESS = 3;
  static const int PREDICTION_IN_PROGRESS = 4;
  static const int PREDICTION_ERROR = 5;
  static const int PREDICTION_SUCCESS = 6;
  static const int PERMISSION_DENIED = 7;

  int currentState = INITIAL;

  void updateState(int state) {
    currentState = state;
  }

  void updateStateAndNotify(int state) {
    currentState = state;
    notifyListeners();
  }

  void notify() {
    notifyListeners();
  }
}

class HomePage extends StatefulWidget {
  static const routeName = 'homepage';

  HomePage();

  @override
  State<StatefulWidget> createState() {
    return new HomePageState();
  }
}

class HomePageState extends State<HomePage> {
  final ImagePicker imagePicker = ImagePicker();
  File? currentImageFile;
  Size? currentImageSize;
  Uint8List? currentImageContent;
  imageLib.Image? currentImage;

  late HomePageStateNotifier _stateNotifier;
  Map<dynamic, dynamic>? currentPrediction;

  CarouselController carouselController = CarouselController();
  int currentCarouselIndex = 0;

  // State settings for original preview
  bool showOriginalPicPreview = false;
  EdgeInsets originalPreviewMargin = EdgeInsets.all(0.0);
  Alignment originalPreviewAlignment = Alignment.center;

  late Timer predictionTimer;
  late Timer imageFilterTimer;

  OverlayEntry? currentOverlay;

  double? bigCircleWidth;

  HomePageState() {
    FlutterError.onError = (FlutterErrorDetails details) {
      Phoenix.rebirth(context);
    };
  }

  @override
  void dispose() {
    super.dispose();
    Tflite.close();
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
        child: ChangeNotifierProvider<HomePageStateNotifier>(
          create: (context) {
            return HomePageStateNotifier();
          },
          child: Consumer<HomePageStateNotifier>(
            builder: (context, homePageStateNotifier, widget) {
              this._stateNotifier = homePageStateNotifier;

              Widget returnWidget;
              switch (this._stateNotifier.currentState) {
                case HomePageStateNotifier.USER_SELECT_IMAGE_SUCCESS:
                  returnWidget = this.buildPredictionInProgressUI(context);
                  break;
                case HomePageStateNotifier.PREDICTION_SUCCESS:
                  returnWidget = this.buildPredictionSuccessUI(context);
                  break;
                case HomePageStateNotifier.PERMISSION_DENIED:
                  returnWidget = this.buildPermissionDeniedUI(context);
                  break;
                case HomePageStateNotifier.PREDICTION_ERROR:
                  returnWidget = this.buildPredictionErrorUI(context);
                  break;
                case HomePageStateNotifier.INITIAL:
                default:
                  returnWidget = this.buildInitialUI(context);
              }

              return returnWidget;
            },
          ),
        ),
      ),
    );
  }

  Widget buildPredictionSuccessUI(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.04,
        ),
        Container(
            height: MediaQuery.of(context).size.height * 0.16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 280.0,
                  child: Center(
                    child: Text(
                      "Beauticator Score",
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                ),
                Container(
                  width: 280.0,
                  child: Center(
                    child: Text(
                      this.currentPrediction!['score'],
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ),
              ],
            )),
        Container(
          height: MediaQuery.of(context).size.height * 0.48,
          child: Center(
            child: Container(
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  this.buildDecoratedCircleImageBigCenter(context),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: Center(
            child: Container(
              padding: EdgeInsets.only(left: 10.0, right: 10.0),
              child: Center(
                child: Text(
                  this.currentPrediction!['compliment'],
                  style: Theme.of(context).textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: Center(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: <Widget>[
                      GestureDetector(
                        onTap: () {
                          this
                              .showOverlay(context)
                              .then((OverlayEntry overlayEntry) {
                            Future.delayed(Duration(seconds: 1), () {
                              this.saveImageToGallery().then((_) {
                                overlayEntry.remove();
                              });
                            });
                          });
                        },
                        child: CustomButton(
                          icon: FontAwesomeIcons.solidFloppyDisk,
                          size: 20.0,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          this
                              .showOverlay(context,
                                  "Preparing your picture for sharing...")
                              .then((OverlayEntry overlayEntry) {
                            this.shareImage().then((_) {
                              overlayEntry.remove();
                            });
                          });
                        },
                        child: CustomButton(
                          icon: FontAwesomeIcons.shareNodes,
                          size: 20.0,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          // Delete the locally saved file
                          if (this.currentImageFile!.existsSync()) {
                            this.currentImageFile!.deleteSync();
                          }

                          this.currentPrediction = null;
                          // Reset the imagesFiltered map upon new image selected
                          PhotoFilters.imagesFiltered = Map<int, MemoryImage>();
                          this.currentImageFile = null;
                          this.currentCarouselIndex = 0;
                          this.currentImage = null;

                          this._stateNotifier.updateStateAndNotify(
                              HomePageStateNotifier.INITIAL);
                        },
                        child: CustomButton(
                          icon: FontAwesomeIcons.rotateRight,
                          size: 20.0,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<OverlayEntry> showOverlay(BuildContext context,
      [String? message]) async {
    if (message is! String) {
      message = "Beauticator is processing your image in highest quality..";
    }

    OverlayState overlayState = Overlay.of(context);
    OverlayEntry overlayEntry = OverlayEntry(builder: (context) {
      return Center(
        child: Container(
          decoration: BoxDecoration(
            color: new Color.fromRGBO(0, 0, 0, 0.7),
            borderRadius: BorderRadius.all(
              Radius.circular(10),
            ),
          ),
          padding: EdgeInsets.all(15.0),
          width: MediaQuery.of(context).size.width * 0.8,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                margin: EdgeInsets.only(bottom: 15.0),
                child: Text(message!,
                    style: Theme.of(context).textTheme.headlineMedium,
                    textAlign: TextAlign.center),
              ),
              LinearProgressIndicator(
                backgroundColor: AppTheme.primaryColor,
                valueColor: AlwaysStoppedAnimation<Color>(
                  Color(0xFF282a57),
                ),
                minHeight: 8.0,
              ),
            ],
          ),
        ),
      );
    });

    overlayState.insert(overlayEntry);

    return overlayEntry;
  }

  ///
  /// Apply the next available photofilter based on the
  /// length of filteredImages.
  ///
  static Map<int, MemoryImage> applyPhotoFilter(
      Map<int, imageLib.Image?> currentImages) {
    Map<int, MemoryImage> filteredImages = Map<int, MemoryImage>();

    currentImages.forEach((int filterIndex, imageLib.Image? currentImage) {
      Filter currentFilter = PhotoFilters.filters[filterIndex];

      List<int> _bytes = currentImage!.getBytes();

      currentFilter.apply(
          _bytes as Uint8List, currentImage.width, currentImage.height);

      imageLib.Image filteredImage = imageLib.Image.fromBytes(
          currentImage.width, currentImage.height, _bytes);

      _bytes = imageLib.encodeJpg(filteredImage);

      MemoryImage memoryImage = MemoryImage(_bytes as Uint8List);

      filteredImages[filterIndex] = memoryImage;
    });

    return filteredImages;
  }

  Future<void> applyPhotoFilterIfNecessary(int index) async {
    Map<int, imageLib.Image?> imagesToBeFiltered = Map<int, imageLib.Image?>();
    imagesToBeFiltered[index] = this.currentImage;
    compute(applyPhotoFilter, imagesToBeFiltered)
        .then((Map<int, MemoryImage> newlyFiltered) {
      PhotoFilters.imagesFiltered.addAll(newlyFiltered);
    });
  }

  Widget buildPermissionDeniedUI(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.1,
        ),
        Container(
          width: 280.0,
          margin: EdgeInsets.only(top: 0.0),
          child: Center(
            child: Text(
              "Beauticator",
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ),
        Container(
          height: MediaQuery.of(context).size.height * 0.50,
          child: Center(
            child: Container(
              padding: EdgeInsets.all(20.0),
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  Center(
                    child: Text(
                      "Beuticator needs the permission to access camera, " +
                          "gallery and local storage to work properly. All or " +
                          "some of the permissions might be denied. Please " +
                          "check your device permission settings and allow " +
                          "beauticator all the necessary permissions.",
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.2,
        ),
      ],
    );
  }

  Widget buildPredictionInProgressUI(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.04,
        ),
        Container(
          height: MediaQuery.of(context).size.height * 0.16,
          width: 280.0,
          margin: EdgeInsets.only(top: 20.0),
          child: Center(
            child: Text(
              "Almost there...",
              textAlign: TextAlign.center,
            ),
          ),
        ),
        Container(
          height: MediaQuery.of(context).size.height * 0.48,
          child: Center(
            child: Container(
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  Center(
                    child: Container(
                      width: this.bigCircleWidth,
                      child: ClipOval(
                        child: AspectRatio(
                          aspectRatio: 1.0,
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              image: DecorationImage(
                                fit: BoxFit.fitWidth,
                                alignment: FractionalOffset.center,
                                image: PhotoFilters.imagesFiltered[0]!,
                              ),
                              boxShadow: [
                                BoxShadow(
                                    color: Colors.black,
                                    offset: Offset(4.0, 4.0),
                                    blurRadius: 10.0,
                                    spreadRadius: 1.0),
                                BoxShadow(
                                    color: Color(0xFF19192d),
                                    offset: Offset(-4.0, -4.0),
                                    blurRadius: 10.0,
                                    spreadRadius: 1.0),
                              ],
                              border: this._stateNotifier.currentState ==
                                      HomePageStateNotifier
                                          .USER_SELECT_IMAGE_SUCCESS
                                  ? Border.all(width: 0.0)
                                  : Border.all(
                                      color: Color(0xFF282a57),
                                      width: 8.0,
                                    ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: this.bigCircleWidth,
                    height: this.bigCircleWidth,
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Color(0xFF282a57),
                      ),
                      backgroundColor: AppTheme.primaryColor.shade900,
                      strokeWidth: 8.0,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: Center(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: <Widget>[
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            this.reInitAllVars();
                          });
                        },
                        child: CustomButton(
                          icon: FontAwesomeIcons.xmark,
                          size: 20.0,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: Container(),
        ),
      ],
    );
  }

  void reInitAllVars() {
    Tflite.close();
    this.currentImageFile?.delete(recursive: true);
    this.carouselController = CarouselController();
    this.currentPrediction = null;
    this.currentCarouselIndex = 0;
    this.currentImageFile = null;
    this.currentImageSize = null;
    this.currentImage = null;
    PhotoFilters.imagesFiltered = Map<int, MemoryImage>();
    this.showOriginalPicPreview = false;
    this.originalPreviewMargin = EdgeInsets.all(0.0);
    this.originalPreviewAlignment = Alignment.center;
    imageCache.clear();
    PaintingBinding.instance.imageCache.clear();
  }

  Widget buildPredictionErrorUI(BuildContext context) {
    BoxFit fitType;

    fitType = this.currentImageSize == null ||
            (this.currentImageSize!.width > this.currentImageSize!.height)
        ? BoxFit.fitHeight
        : BoxFit.fitWidth;

    return Column(
      children: [
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.04,
        ),
        Container(
          height: MediaQuery.of(context).size.height * 0.16,
          width: 280.0,
          margin: EdgeInsets.only(top: 20.0),
          child: Center(
            child: Text(
              "Oops! Something went sideways 😬",
              textAlign: TextAlign.center,
            ),
          ),
        ),
        Container(
          height: MediaQuery.of(context).size.height * 0.48,
          child: Center(
            child: Container(
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  Center(
                    child: Container(
                      width: 300,
                      child: ClipOval(
                        child: AspectRatio(
                          aspectRatio: 1.0,
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              image: DecorationImage(
                                fit: fitType,
                                alignment: FractionalOffset.center,
                                image: Image.file(
                                  this.currentImageFile!,
                                ).image,
                              ),
                              boxShadow: [
                                BoxShadow(
                                    color: Colors.black,
                                    offset: Offset(4.0, 4.0),
                                    blurRadius: 10.0,
                                    spreadRadius: 1.0),
                                BoxShadow(
                                    color: Color(0xFF19192d),
                                    offset: Offset(-4.0, -4.0),
                                    blurRadius: 10.0,
                                    spreadRadius: 1.0),
                              ],
                              border: Border.all(
                                  color: Color(0xFF282a57), width: 8.0),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: Center(
            child: Container(
              padding: EdgeInsets.only(left: 10.0, right: 10.0),
              child: Center(
                child: Text(
                  this.currentPrediction!['compliment'],
                  style: Theme.of(context).textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: Center(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: <Widget>[
                      GestureDetector(
                        onTap: () {
                          this
                              .showOverlay(context)
                              .then((OverlayEntry overlayEntry) {
                            this.saveImageToGallery().then((_) {
                              overlayEntry.remove();
                            });
                          });
                        },
                        child: CustomButton(
                          icon: FontAwesomeIcons.solidFloppyDisk,
                          size: 20.0,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          this
                              .showOverlay(context,
                                  "Preparing your picture for sharing...")
                              .then((OverlayEntry overlayEntry) {
                            this.shareImage().then((_) {
                              overlayEntry.remove();
                            });
                          });
                        },
                        child: CustomButton(
                          icon: FontAwesomeIcons.shareNodes,
                          size: 20.0,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          this.currentPrediction = null;
                          this._stateNotifier.updateStateAndNotify(
                                HomePageStateNotifier.INITIAL,
                              );
                        },
                        child: CustomButton(
                          icon: FontAwesomeIcons.rotateRight,
                          size: 20.0,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  ///
  /// The screen is divided into 7 parts vertically:
  /// 4% - Top most empty space to cover the safe area
  /// 16% - Beauticator logo
  /// 3 x 16% - For the circle people image
  /// 2 x 16% - Buttons (padded by to Expanded() box top and bottom)
  ///
  Widget buildInitialUI(BuildContext context) {
    this.bigCircleWidth = MediaQuery.of(context).size.width * 0.9;
    this._checkPermissions();

    return Column(
      children: [
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.04,
        ),
        Container(
          height: MediaQuery.of(context).size.height * 0.16,
          width: 280.0,
          margin: EdgeInsets.only(top: 20.0),
          child: Center(
            child: Image.asset(
              "assets/images/logo/beauticator_white.png",
              width: 200.0,
            ),
          ),
        ),
        Container(
          height: MediaQuery.of(context).size.height * 0.48,
          child: Center(
            child: Container(
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  Center(
                    child: Container(
                      width: this.bigCircleWidth,
                      child: ClipOval(
                        child: AspectRatio(
                          aspectRatio: 1.0,
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              image: DecorationImage(
                                fit: BoxFit.fitWidth,
                                alignment: FractionalOffset.center,
                                image: Image.asset(
                                  'assets/images/logo/beauticator_white.png',
                                  fit: BoxFit.fitWidth,
                                ).image,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black,
                                  offset: Offset(4.0, 4.0),
                                  blurRadius: 10.0,
                                  spreadRadius: 1.0,
                                ),
                                BoxShadow(
                                  color: Color(0xFF19192d),
                                  offset: Offset(-4.0, -4.0),
                                  blurRadius: 10.0,
                                  spreadRadius: 1.0,
                                ),
                              ],
                              border: Border.all(
                                  color: Color(0xFF282a57), width: 8.0),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(child: Container()),
        Container(
          height: MediaQuery.of(context).size.height * 0.16,
          margin: EdgeInsets.only(bottom: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: <Widget>[
              GestureDetector(
                onTap: () {
                  this.pickImage(ImageSource.gallery);
                },
                child: CustomButton(
                  icon: FontAwesomeIcons.image,
                  size: 20.0,
                ),
              ),
              GestureDetector(
                onTap: () {
                  this.pickImage(ImageSource.camera);
                },
                child: CustomButton(
                  icon: FontAwesomeIcons.camera,
                  size: 50.0,
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.pushNamed(context, SettingsPage.routeName);
                },
                child: CustomButton(
                  icon: FontAwesomeIcons.gear,
                  size: 20.0,
                ),
              ),
            ],
          ),
        ),
        Expanded(child: Container()),
      ],
    );
  }

  Future<dynamic> _loadFuture() async {
    Completer completer = new Completer<String>();
    completer.complete("Future is right here!");
    return completer.future;
  }

  ///
  /// Fix for wrongly oriented file occured from device to device problem
  /// https://stackoverflow.com/questions/60176001
  /// As of 01.04.2023, disabled the image orientation fix
  /// as it looks like no longer a problem
  ///
  static Future<imageLib.Image> _fixImageOrientation(File image) async {
    final imageLib.Image orientedImage = imageLib.bakeOrientation(
      imageLib.decodeImage(image.readAsBytesSync())!,
    );

    return orientedImage;
  }

  static Future<Map<String, dynamic>> _getImageDetails(
    XFile pickedFile,
  ) async {
    File currentImageFile = File(pickedFile.path);

    // await File(currentImageFile.path).writeAsBytes(
    //   imageLib.encodeJpg(await _fixImageOrientation(currentImageFile)),
    // );

    Uint8List currentImageContent = currentImageFile.readAsBytesSync();

    Map<String, dynamic> returnData = new Map<String, dynamic>();
    returnData = {
      "currentImageFile": currentImageFile,
      "currentImageContent": currentImageContent
    };

    return returnData;
  }

  Future<void> _calculateImageSize() async {
    if (this.currentImageFile != null) {
      this.currentImageSize =
          ImageSizeGetter.getSize(FileInput(this.currentImageFile!));
    }
  }

  Future<void> pickImage(ImageSource source) async {
    try {
      this.reInitAllVars();

      XFile? pickedFile = await imagePicker.pickImage(source: source);

      if (pickedFile == null) {
        this.currentOverlay?.remove();

        AppUI.showErrorToast("No image was selected.");

        // On error, show the image selection page again
        this._stateNotifier.updateStateAndNotify(HomePageStateNotifier.INITIAL);
        return;
      }

      this.currentOverlay = await this.showOverlay(
        context,
        "Beauticator is capturing your picture. Just hang on..",
      );

      compute(_getImageDetails, pickedFile).then((
        Map<String, dynamic> processedImageData,
      ) async {
        this.currentImageFile = processedImageData["currentImageFile"];
        this.currentImageContent = processedImageData["currentImageContent"];

        this._calculateImageSize();

        this.currentImage = imageLib.copyResizeCropSquare(
          imageLib.decodeImage(this.currentImageContent!)!,
          400,
        );

        PhotoFilters.imagesFiltered[0] = MemoryImage(
          imageLib.encodeJpg(
            imageLib.Image.fromBytes(
              this.currentImage!.width,
              this.currentImage!.height,
              this.currentImage!.getBytes(),
            ),
          ) as Uint8List,
        );

        // After we are done adding the first image to filtered image list, we
        // set as user image selection is done
        this.currentOverlay?.remove();

        this._stateNotifier.updateStateAndNotify(
              HomePageStateNotifier.USER_SELECT_IMAGE_SUCCESS,
            );

        // Detect if human faces are available in the picture
        await Tflite.loadModel(
          model: AppDataProvider.getInstance(context).objectDetectionModel.file.path,
          labels: AppDataProvider.getInstance(context).objectLabelsFilePath,
          numThreads: 5,
          isAsset: false,
        );

        List<dynamic>? detections = await Tflite.detectObjectOnImage(
          path: this.currentImageFile!.path,
          model: "SSDMobileNet",
          imageMean: 127.5,
          imageStd: 127.5,
          threshold: 0.4, // defaults to 0.1
          numResultsPerClass: 1, // defaults to 5
          asynch: true, // defaults to true
        );

        Map<String, dynamic> detectionResult =
            Prediction.detectPerson(detections);

        if (detectionResult["status"] == "error") {
          Tflite.close();

          this.currentPrediction = detectionResult;
          this
              ._stateNotifier
              .updateStateAndNotify(HomePageStateNotifier.PREDICTION_ERROR);
          return;
        }

        Map<int, imageLib.Image?> imagesToBeFiltered =
            Map<int, imageLib.Image?>();
        imagesToBeFiltered[1] = this.currentImage;
        imagesToBeFiltered[2] = this.currentImage;
        compute(applyPhotoFilter, imagesToBeFiltered)
            .then((Map<int, MemoryImage> newlyFiltered) {
          PhotoFilters.imagesFiltered.addAll(newlyFiltered);
        });

        this._predict();
      });
    } catch (e, stacktrace) {
      Sentry.captureException(e, stackTrace: stacktrace);

      AlertDialog alert = AlertDialog(
        title: Text(
          'Oops!',
          style: Theme.of(context).textTheme.displaySmall,
        ),
        content: Text(
          "Something went wrong. We are sorry for any inconvenience.",
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        actions: [
          TextButton(
            // textColor: Color(0xFF6200EE),
            onPressed: () {
              Navigator.pop(context);

              this
                  ._stateNotifier
                  .updateStateAndNotify(HomePageStateNotifier.INITIAL);
            },
            child: Text(
              'OK',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
        ],
      );

      showDialog(
        context: context,
        builder: (BuildContext context) {
          return alert;
        },
      );
    }
  }

  Future<void> saveImageToGallery() async {
    if (this.currentCarouselIndex == 0) {
      // Save the original image
      await ImageGallerySaver.saveFile(this.currentImageFile!.path);
      AppUI.showStatusToast("Image is saved to Gallery.");
    } else {
      // The user is saving a filtered image. So apply the filter to full image
      // and then save to gallery.

      // Uint8List fileContent = await this.currentImageFile.readAsBytes();
      imageLib.Image? image = imageLib.decodeImage(this.currentImageContent!);

      Map<int, imageLib.Image?> imagesToBeFiltered =
          Map<int, imageLib.Image?>();
      imagesToBeFiltered[this.currentCarouselIndex] = image;
      Map<int, MemoryImage> newlyFiltered =
          await compute(applyPhotoFilter, imagesToBeFiltered);

      MemoryImage memoryImage = newlyFiltered[this.currentCarouselIndex]!;
      String newImagePath = path.join(path.dirname(this.currentImageFile!.path),
          "beauticator_filtered.jpg");
      File newImage = File(newImagePath);
      File writtenFile = await newImage.writeAsBytes(memoryImage.bytes);
      await ImageGallerySaver.saveFile(writtenFile.path).then((value) {
        // After saving, delete the locally saved file
        if (writtenFile.existsSync()) {
          writtenFile.delete();
        }
      });
      AppUI.showStatusToast("Image is saved to Gallery.");
    }
  }

  Future<void> shareImage() async {
    if (this.currentCarouselIndex == 0) {
      Share.shareFiles([this.currentImageFile!.path]);
    } else {
      // The user is sharing a filtered image. So apply the filter to full image
      // and then save to gallery.

      // Uint8List fileContent = await this.currentImageFile.readAsBytes();
      imageLib.Image? image = imageLib.decodeImage(this.currentImageContent!);

      Map<int, imageLib.Image?> imagesToBeFiltered =
          Map<int, imageLib.Image?>();
      imagesToBeFiltered[this.currentCarouselIndex] = image;
      Map<int, MemoryImage> newlyFiltered =
          await compute(applyPhotoFilter, imagesToBeFiltered);

      MemoryImage memoryImage = newlyFiltered[this.currentCarouselIndex]!;
      String newImagePath = path.join(path.dirname(this.currentImageFile!.path),
          "beauticator_filtered.jpg");
      File newImage = File(newImagePath);
      File writtenFile = await newImage.writeAsBytes(memoryImage.bytes);
      await ImageGallerySaver.saveFile(writtenFile.path);
      Share.shareFiles([writtenFile.path]).then((value) {
        // After sharing, delete the locally saved file
        if (writtenFile.existsSync()) {
          writtenFile.delete();
        }
      });
    }
  }

  void _checkTimeOnPrediction({int seconds = 60}) {
    Duration duration = Duration(seconds: seconds);
    this.predictionTimer = new Timer.periodic(duration, (Timer timer) {
      if (this._stateNotifier.currentState ==
              HomePageStateNotifier.USER_SELECT_IMAGE_SUCCESS ||
          this._stateNotifier.currentState ==
              HomePageStateNotifier.PREDICTION_IN_PROGRESS) {
        AlertDialog alert = AlertDialog(
          title: Text(
            'Beauticator taking too long...',
            style: Theme.of(context).textTheme.displaySmall,
          ),
          content: Text(
            "The reason might be that your picture is so " +
                "mesmerizing, it became speechless. Or it might just taking a nap. Would you like to continue or try again?",
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          actions: [
            TextButton(
              // textColor: Color(0xFF6200EE),
              onPressed: () {
                Navigator.pop(context);
                this.reInitAllVars();
                this.predictionTimer.cancel();
                this._stateNotifier.updateState(HomePageStateNotifier.INITIAL);
                Phoenix.rebirth(context);
              },
              child: Text(
                'CANCEL',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                this.predictionTimer.cancel();
                // this._stateNotifier.updateStateAndNotify(HomePageStateNotifier.PREDICTION_IN_PROGRESS);
              },
              child: Text(
                'CONTINUE',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
          ],
        );

        showDialog(
          context: context,
          builder: (BuildContext context) {
            return alert;
          },
        );
      }
    });
  }

  void _checkTimeOnImageFilter({int seconds = 10}) {
    Duration duration = Duration(seconds: seconds);
    this.imageFilterTimer = new Timer.periodic(duration, (Timer timer) {
      // Stop running when all the filters are applied
      if (PhotoFilters.filters.length == PhotoFilters.imagesFiltered.length) {
        this.imageFilterTimer.cancel();
        return;
      }

      // Run only when in the prediction success state
      if (this._stateNotifier.currentState !=
          HomePageStateNotifier.PREDICTION_SUCCESS) {
        this.imageFilterTimer.cancel();
        return;
      }

      this._stateNotifier.notify();
    });
  }

  Future<void> _predict() async {
    this._checkTimeOnPrediction();

    await Tflite.loadModel(
      model: AppDataProvider.getInstance(context).genderDetectionModel.file.path,
      labels: AppDataProvider.getInstance(context).genderLabelsFilePath,
      numThreads: 5,
      isAsset: false,
    );

    List? predictionGender = [];

    try {
      predictionGender = (await Tflite.runModelOnImage(
          path: this.currentImageFile!.path,
          numResults: 2,
          threshold: 0.0,
          imageMean: 127.6,
          imageStd: 127.5))!;
      Tflite.close();
    } catch (e, stacktrace) {
      Tflite.close();
      Sentry.captureException(e, stackTrace: stacktrace);
      this
          ._stateNotifier
          .updateStateAndNotify(HomePageStateNotifier.PREDICTION_ERROR);
      return;
    }

    List? predictionMale = [];
    List? predictionFemale = [];

    // Sample data for predictionGender
    // [
    //  {confidence: 0.9998794794082642, index: 1, label: male},
    //  {confidence: 0.00011273275595158339, index: 0, label: female}
    // ]

    if (predictionGender[0]['label'] == "male" &&
        predictionGender[0]['confidence'] > 0.9) {
      // Consider it as male. The gender detection tflite model is not very good and
      // it is very much skewed to male detection. So, if the male detection score
      // is not at least 90%, then consider the picture is from female
      await Tflite.loadModel(
        model: AppDataProvider.getInstance(context).maleBeauticatorModel.file.path,
        labels: AppDataProvider.getInstance(context).maleLabelsFilePath,
        numThreads: 5,
        isAsset: false,
      );

      try {
        predictionMale = (await Tflite.runModelOnImage(
            path: this.currentImageFile!.path,
            numResults: 4,
            threshold: 0.0,
            imageMean: 127.6,
            imageStd: 127.5))!;
        Tflite.close();
      } catch (e, stacktrace) {
        Tflite.close();
        Sentry.captureException(e, stackTrace: stacktrace);
        this
            ._stateNotifier
            .updateStateAndNotify(HomePageStateNotifier.PREDICTION_ERROR);
        return;
      }
    } else {
      // Consider it as female
      await Tflite.loadModel(
        model: AppDataProvider.getInstance(context).femaleBeauticatorModel.file.path,
        labels: AppDataProvider.getInstance(context).femaleLabelsFilePath,
        numThreads: 5,
        isAsset: false,
      );

      try {
        predictionFemale = (await Tflite.runModelOnImage(
            path: this.currentImageFile!.path,
            numResults: 5,
            threshold: 0.0,
            imageMean: 127.6,
            imageStd: 127.5))!;
        Tflite.close();
      } catch (e, stacktrace) {
        Tflite.close();
        Sentry.captureException(e, stackTrace: stacktrace);
        this
            ._stateNotifier
            .updateStateAndNotify(HomePageStateNotifier.PREDICTION_ERROR);
        return;
      }
    }

    // Transform separate predictions on final prediction
    this.currentPrediction = Prediction.calculateFinalPrediction(
      predictionFemale,
      predictionMale,
    );

    this.predictionTimer.cancel();

    if (this.currentPrediction == null) {
      this
          ._stateNotifier
          .updateStateAndNotify(HomePageStateNotifier.PREDICTION_ERROR);
    } else {
      this
          ._stateNotifier
          .updateStateAndNotify(HomePageStateNotifier.PREDICTION_SUCCESS);
      // Hint the user about image filters
      Future.delayed(Duration(seconds: 2), () {}).then((dynamic _) {
        Provider.of<AppDataProvider>(context, listen: false)
            .localStorage
            .read(key: "hintImageFilter")
            .then((String? value) {
          if (value == null) {
            AppUI.showStatusToast("Swipe on the image for filters.");
            Provider.of<AppDataProvider>(context, listen: false)
                .localStorage
                .write(key: "hintImageFilter", value: "shown");
          }
        });
      });

      this._checkTimeOnImageFilter();
    }
  }

  Widget buildDecoratedCircleImageBigCenter(BuildContext context) {
    Widget centerImageWithSwiper = Center(
      child: Container(
        width: this.bigCircleWidth,
        child: ClipOval(
          child: AspectRatio(
            aspectRatio: 1.0,
            child: Container(
              foregroundDecoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Color(0xFF282a57), width: 8.0),
              ),
              decoration: BoxDecoration(
                color: Colors.transparent,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                      color: Colors.black,
                      offset: Offset(4.0, 4.0),
                      blurRadius: 10.0,
                      spreadRadius: 1.0),
                  BoxShadow(
                      color: Color(0xFF19192d),
                      offset: Offset(-4.0, -4.0),
                      blurRadius: 10.0,
                      spreadRadius: 1.0),
                ],
              ),
              child: FutureBuilder(
                future: this._loadFuture(),
                builder: (dynamic futureContext, AsyncSnapshot snapshot) {
                  return Container(
                    child: CarouselSlider(
                      carouselController: this.carouselController,
                      options: CarouselOptions(
                        initialPage: this.currentCarouselIndex,
                        enlargeCenterPage: false,
                        aspectRatio: 1.0,
                        viewportFraction: 1.0,
                        onPageChanged: (index, reason) {
                          // If the user just swiped to a filtered images, then we
                          // setState to tell the small original pic preview to pop up
                          if (index == 0) {
                            // User is looking at the original pic
                            setState(() {
                              this.currentCarouselIndex = index;
                              this.showOriginalPicPreview = false;
                              this.originalPreviewMargin = EdgeInsets.all(0.0);
                              this.originalPreviewAlignment = Alignment.center;
                            });
                          } else if (this.currentCarouselIndex == 0 &&
                              index != 0) {
                            // currentCarouselIndex = 0 means user was previously looking at the original pic
                            // index != 0 means user just swiped from the original pic to first filtered
                            // pic, either left or right, index would be non-zero
                            // User is looking at a filtered pic
                            setState(() {
                              if (index == 1) {
                                // The user swiped left
                                this.originalPreviewMargin =
                                    EdgeInsets.only(top: 10.0, right: 10.0);
                                this.originalPreviewAlignment =
                                    Alignment.topRight;
                              } else {
                                // The user swiped right
                                this.originalPreviewMargin =
                                    EdgeInsets.only(top: 10.0, left: 10.0);
                                this.originalPreviewAlignment =
                                    Alignment.topLeft;
                              }
                              this.currentCarouselIndex = index;
                              this.showOriginalPicPreview = true;
                            });
                          }

                          this.currentCarouselIndex = index;

                          if (PhotoFilters.imagesFiltered.length <
                                  PhotoFilters.filters.length &&
                              !PhotoFilters.imagesFiltered
                                  .containsKey(this.currentCarouselIndex + 1)) {
                            this
                                .applyPhotoFilterIfNecessary(
                                    this.currentCarouselIndex + 1)
                                .then((value) {
                              setState(() {});
                            });
                          }
                        },
                      ),
                      items: PhotoFilters.imagesFiltered.values
                          .map((MemoryImage memoryImage) {
                        return Builder(
                          builder: (BuildContext context) {
                            return Container(
                              decoration: BoxDecoration(
                                image: DecorationImage(
                                  fit: BoxFit.fitWidth,
                                  alignment: FractionalOffset.center,
                                  image: memoryImage,
                                ),
                                // shape: BoxShape.circle,
                              ),
                            );
                          },
                        );
                      }).toList(),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );

    Widget smallOriginalPicPreview = AnimatedContainer(
      duration: Duration(milliseconds: 500),
      curve: Curves.fastOutSlowIn,
      margin: this.originalPreviewMargin,
      alignment: this.originalPreviewAlignment,
      child: GestureDetector(
        onTap: () {
          setState(() {
            this.carouselController.animateToPage(0);
          });
        },
        child: ClipOval(
          child: Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: PhotoFilters.imagesFiltered[0]!,
                fit: BoxFit.fitWidth,
                alignment: FractionalOffset.center,
              ),
            ),
          ),
        ),
      ),
    );

    List<Widget> stackedWidgets = [];

    // If the user is scrolling through the filtered images, then
    // show the smaller version of original pic for a quick selection back.
    stackedWidgets.add(smallOriginalPicPreview);
    stackedWidgets.add(centerImageWithSwiper);

    return Stack(
      alignment: this.originalPreviewAlignment,
      children: stackedWidgets,
    );
  }

  Future<void> _checkPermissions() async {
    String? permissionRequested =
        await Provider.of<AppDataProvider>(context, listen: false)
            .localStorage
            .read(key: "permissionRequested");
    if (permissionRequested == null) {
      await [
        Permission.photos,
        Permission.camera,
        Permission.storage,
      ].request();

      Provider.of<AppDataProvider>(context, listen: false)
          .localStorage
          .write(key: "permissionRequested", value: "yes");
    }

    if (Platform.isAndroid) {
      final androidInfo = await DeviceInfoPlugin().androidInfo;
      if (androidInfo.version.sdkInt <= 32) {
        /// use [Permissions.storage.status]
        PermissionStatus storagePermissionStatus =
            await Permission.storage.status;

        if (storagePermissionStatus.isDenied) {
          this
              ._stateNotifier
              .updateStateAndNotify(HomePageStateNotifier.PERMISSION_DENIED);
          return;
        }
      }
    } else {
      /// For android sdk > 32 and for iOS
      /// use [Permissions.photos.status]
      PermissionStatus photosPermissionStatus = await Permission.photos.status;

      if (photosPermissionStatus.isDenied) {
        this
            ._stateNotifier
            .updateStateAndNotify(HomePageStateNotifier.PERMISSION_DENIED);
        return;
      }
    }

    PermissionStatus cameraPermissionStatus = await Permission.camera.status;
    if (cameraPermissionStatus.isDenied) {
      this
          ._stateNotifier
          .updateStateAndNotify(HomePageStateNotifier.PERMISSION_DENIED);
    }
  }
}

class CustomButton extends StatelessWidget {
  final IconData? icon;
  final double? size;

  CustomButton({
    Key? key,
    this.icon,
    this.size,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(4),
      child: Container(
        padding: EdgeInsets.all(20),
        child: Icon(
          icon,
          size: this.size,
          color: Colors.grey[800],
        ),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          // color: Colors.grey[300],
          boxShadow: [
            BoxShadow(
                color: Colors.grey[600]!,
                offset: Offset(2.0, 2.0),
                blurRadius: 13.0,
                spreadRadius: 1.0),
            BoxShadow(
                color: Colors.grey[600]!,
                offset: Offset(-2.0, -2.0),
                blurRadius: 13.0,
                spreadRadius: 1.0),
          ],
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.grey[200]!,
              Colors.grey[600]!,
            ],
            stops: [0.1, 1],
          ),
        ),
      ),
    );
  }
}
