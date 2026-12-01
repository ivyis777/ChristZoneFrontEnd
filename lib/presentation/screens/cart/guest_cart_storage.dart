
// import 'dart:convert';

// import 'package:shared_preferences/shared_preferences.dart';

// class GuestCartStorage {
//   GuestCartStorage._();

//   static final GuestCartStorage instance = GuestCartStorage._();

//   static const String _storageKey = 'christ_zone_guest_cart';

//   Future<List<Map<String, dynamic>>> loadCart() async {
//     final preferences = await SharedPreferences.getInstance();
//     final savedData = preferences.getString(_storageKey);

//     if (savedData == null || savedData.isEmpty) {
//       return [];
//     }

//     try {
//       final decoded = jsonDecode(savedData);

//       if (decoded is! List) return [];

//       return decoded
//           .whereType<Map>()
//           .map((item) => Map<String, dynamic>.from(item))
//           .toList();
//     } catch (error) {
//       // Do not crash the app if saved cart data is invalid.
//       return [];
//     }
//   }

//   Future<void> saveCart(List<Map<String, dynamic>> items) async {
//     final preferences = await SharedPreferences.getInstance();

//     await preferences.setString(
//       _storageKey,
//       jsonEncode(items),
//     );
//   }

//   Future<void> clearCart() async {
//     final preferences = await SharedPreferences.getInstance();
//     await preferences.remove(_storageKey);
//   }
// }
