import 'package:flutter/material.dart';

class constants {

  static final forwardingURL = 'https://7b5b732e68f4.ngrok-free.app';
  static final String url = forwardingURL;
  static final String urlStorage = forwardingURL;
  static final String urlLogin = forwardingURL;
  // static final String url = 'https://mobile.imsservice.co.id';
  // static final String urlStorage = 'https://mobile.imsservice.co.id/public';
  // static final String urlLogin = 'https://mobile.imsservice.co.id';

  static Future<void> showLoadingDialog(BuildContext context) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                CircularProgressIndicator(),
                SizedBox(width: 20),
                Text("Loading..."),
              ],
            ),
          ),
        );
      },
    );
  }

  static void showNoConnectionDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return WillPopScope(
          onWillPop: () async => false, // Disable back button
          child: AlertDialog(
            title: Text('No Internet'),
            content: SingleChildScrollView(
              child: ListBody(
                children: <Widget>[
                  Text('Please check your internet connection.'),
                ],
              ),
            ),
            actions: <Widget>[
              TextButton(
                child: Text('OK'),
                onPressed: () {
                  Navigator.of(context).pop(); // Close dialog
                  Navigator.of(context).pop(); // Close page
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
