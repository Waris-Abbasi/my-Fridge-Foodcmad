import 'package:flutter/material.dart';
import 'loginscreen.dart';

void main() {
  runApp(const MyFridgeApp());
}

class MyFridgeApp extends StatelessWidget {
  const MyFridgeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'My Fridge Food',
      home: LoginScreen(),
    );
  }
}
