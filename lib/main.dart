
// import 'package:flutter/material.dart';
// import 'presentation/screens/HomePage/homepage.dart';

// void main() {
//   WidgetsFlutterBinding.ensureInitialized();
//   runApp(const ChristZoneApp());
// }

// class ChristZoneApp extends StatelessWidget {
//   const ChristZoneApp({super.key});

//   // Christ Zone theme colors
//   static const Color burgundy = Color(0xFF4A1028);
//   static const Color gold = Color(0xFFD6A64F);
//   static const Color cream = Color(0xFFFFF8F1);

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,

//       title: 'Christ Zone',

//       theme: ThemeData(
//         useMaterial3: true,
//         scaffoldBackgroundColor: cream,
//         fontFamily: 'Georgia',

//         colorScheme: ColorScheme.fromSeed(
//           seedColor: burgundy,
//           primary: burgundy,
//           secondary: gold,
//           surface: cream,
//         ),

//         appBarTheme: const AppBarTheme(
//           backgroundColor: cream,
//           foregroundColor: burgundy,
//           elevation: 0,
//         ),

//         elevatedButtonTheme: ElevatedButtonThemeData(
//           style: ElevatedButton.styleFrom(
//             backgroundColor: burgundy,
//             foregroundColor: Colors.white,
//             elevation: 3,
//             padding: const EdgeInsets.symmetric(
//               horizontal: 28,
//               vertical: 16,
//             ),
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(30),
//             ),
//           ),
//         ),
//       ),

//       home: const ChristZoneHomePage(),
//     );
//   }
// }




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
      // home: const ChristZoneHomePage(),
       home: const ChristZoneHomePage(),
    );
  }
}
