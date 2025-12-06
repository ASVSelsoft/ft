import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'main.dart';

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    checkVersion();
  }

  Future<void> checkVersion() async {
    final pkg = await PackageInfo.fromPlatform();
    final current = pkg.version; // ex: 1.0.0

    final res = await http.get(Uri.parse("${ApiService.baseUrl}/GetLatestVersion"));
    final latest = json.decode(res.body)["version"];

    if (current != latest) {
      showUpdatePopup();
    } else {
      goToHome();
    }
  }

  void goToHome() {
    Future.delayed(Duration(seconds: 1), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => SelectUserLoginScreen()),
      );
    });
  }

  void showUpdatePopup() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: Text("Update Required"),
        content: Text("Please use the latest version of the app to continue."),
        actions: [
          
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: Text("Checking version...")),
    );
  }
}
