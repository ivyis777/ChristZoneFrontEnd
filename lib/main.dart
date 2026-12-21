import 'package:flutter/material.dart';
import 'presentation/screens/HomePage/homepage.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();; 
  runApp(const ChristZoneApp());
}

class ChristZoneApp extends StatelessWidget {
  const ChristZoneApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Christ Zone',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Georgia',
      ),

       home: const ChristZoneHomePage(),
    );
  }
}
