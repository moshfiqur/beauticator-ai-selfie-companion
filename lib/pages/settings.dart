import 'package:beauticator/pages/companyhome.dart';
import 'package:beauticator/pages/privacy.dart';
import 'package:beauticator/utils/apptheme.dart';
import 'package:beauticator/utils/apputil.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:toast/toast.dart';

class SettingsPage extends StatefulWidget {
  static const routeName = 'settings';

  SettingsPage();

  @override
  State<StatefulWidget> createState() {
    return new SettingsPageState();
  }
}

class SettingsPageState extends State<SettingsPage> {
  static const routeName = 'settings';

  final GlobalKey scaffoldStateKey = new GlobalKey<ScaffoldState>();
  bool isDarkThemeActivated = false;

  SettingsPageState();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: SingleChildScrollView(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                  colors: [Color(0xFF282a57), Colors.black],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight),
            ),
            child: Container(
              padding: EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Container(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: Icon(Icons.close_outlined,
                          color: AppTheme.lightColor.shade100),
                    ),
                    alignment: Alignment.centerRight,
                  ),
                  SizedBox(
                    height: 50.0,
                  ),
                  Container(
                    width: 280.0,
                    child: Center(
                      child: Image.asset(
                        "assets/images/logo/beauticator_white.png",
                        width: 200.0,
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 50.0,
                  ),
                  Container(
                    margin: EdgeInsets.only(bottom: 20.0),
                    child: Text(
                      "About the App",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  Container(
                    child: Text(
                      "Introducing Beauticator - the revolutionary mobile app that uses advanced AI computer vision technology to help you take the perfect selfie!\n\n" +
                      "Our app has analyzed thousands of social media profile pictures and selfies to understand what makes a great photo. Using this knowledge, we have trained an AI model that can predict the quality of your selfie and offer guidance on how to improve it.\n\n" +
                      "It's important to note that Beauticator is not designed to measure physical appearance or beauty - it simply provides suggestions on how to take a more aesthetically pleasing photo.\n\n" +
                      "We understand that not everyone is a professional photographer, which is why we created Beauticator to help anyone take a great photo. While our predictions may not always be perfect, we strive to provide helpful advice to make your selfies more engaging and fun.\n\n" +
                      "We take your privacy seriously, which is why Beauticator only analyzes photos on your device - we never store or share your images with anyone else. So go ahead and experiment with your selfies without worrying about anyone else seeing them - it's just between you and Beauticator.\n\n" +
                      "Join the millions of satisfied users who have improved their selfies with Beauticator.\n\n",
                      style: Theme.of(context).textTheme.headlineMedium,
                      textAlign: TextAlign.left,
                    ),
                  ),
                  SizedBox(
                    height: 50.0,
                  ),
                  Container(
                    margin: EdgeInsets.only(bottom: 20.0),
                    child: Text(
                      "Privacy Policy",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  Container(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.pushNamed(context, PrivacyPage.routeName);
                      },
                      child: Text(
                        "Read about Beauticator's privacy policy here.",
                        style: Theme.of(context).textTheme.headlineMedium,
                        textAlign: TextAlign.justify,
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 50.0,
                  ),
                  // Removed image attribution section; third-party images are no longer bundled.
                  SizedBox(
                    height: 50.0,
                  ),
                  Container(
                    margin: EdgeInsets.only(bottom: 20.0),
                    child: Text(
                      "Contact",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: MediaQuery.of(context).size.width,
                                padding: EdgeInsets.only(top: 8, bottom: 8),
                                child: GestureDetector(
                                  onTap: () {
                                    Navigator.of(context).pop();
                                    Navigator.push(
                                      context,
                                      new MaterialPageRoute(builder: (context) {
                                        return CompanyHomePage();
                                      }),
                                    );
                                  },
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Image.asset(
                                        "assets/images/logo/intelicue_logo@1024@2x.png"),
                                  ),
                                ),
                              ),
                              Container(
                                width: MediaQuery.of(context).size.width,
                                padding: const EdgeInsets.only(bottom: 8),
                                child: GestureDetector(
                                  onTap: () {
                                    Navigator.of(context).pop();
                                    Navigator.push(
                                      context,
                                      new MaterialPageRoute(builder: (context) {
                                        return CompanyHomePage();
                                      }),
                                    );
                                  },
                                  child: Text("Web: https://myawesomeweb.com",
                                      style: TextStyle(fontSize: 20.0),
                                      textAlign: TextAlign.center),
                                ),
                              ),
                              Container(
                                width: MediaQuery.of(context).size.width,
                                padding: EdgeInsets.only(bottom: 8),
                                child: GestureDetector(
                                  onTap: () {
                                    Clipboard.setData(
                                      ClipboardData(
                                          text: "webmaster@myawesomeweb.com"),
                                    );
                                    Toast.show(
                                        "Email address is copied to clipboard.",
                                        duration: 3,
                                        gravity: 0);
                                  },
                                  child: Text(
                                    "Email: webmaster@myawesomeweb.com",
                                    style: TextStyle(fontSize: 20.0),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // No longer needed as we don't bundle third-party images.
}
