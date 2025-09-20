import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:demo1/Pages/login_page.dart';
import 'package:demo1/controller/app_state.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized(); 
  Get.put(AppState()); 
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Demo App', 
      theme: ThemeData.light(), 
      home: LoginPage(),
    );
  }
}
