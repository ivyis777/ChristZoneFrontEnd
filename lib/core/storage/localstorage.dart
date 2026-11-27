import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class SavedDeliveryAddress {
  final String id;
  final String name;
  final String mobile;
  final String building;
  final String landmark;
  final String city;
  final String state;
  final String country;

  const SavedDeliveryAddress({
    required this.id,
    required this.name,
    required this.mobile,
    required this.building,
    required this.landmark,
    required this.city,
    required this.state,
    required this.country,
  });

  factory SavedDeliveryAddress.fromJson(Map<String, dynamic> json) {
    return SavedDeliveryAddress(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      mobile: json['mobile']?.toString() ?? '',
      building: json['building']?.toString() ?? '',
      landmark: json['landmark']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      state: json['state']?.toString() ?? '',
      country: json['country']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'mobile': mobile,
        'building': building,
        'landmark': landmark,
        'city': city,
        'state': state,
        'country': country,
      };

  String get formattedAddress => [
        name,
        mobile,
        building,
        if (landmark.trim().isNotEmpty) landmark,
        city,
        state,
        country,
      ].where((value) => value.trim().isNotEmpty).join('\n');

  // Compact location-only text for the address selection popup.
  // Name and mobile are already shown in the popup title.
  String get locationSummary => [
        building,
        landmark,
        city,
        state,
        country,
      ].where((value) => value.trim().isNotEmpty).join(', ');

  String get displayAddress => formattedAddress;
}

class LocalAddressStorage {
  String _addressesKey(String userId) =>
      'christ_zone_saved_delivery_addresses_$userId';

  String _selectedAddressKey(String userId) =>
      'christ_zone_selected_delivery_address_$userId';

  Future<List<SavedDeliveryAddress>> getAddresses(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_addressesKey(userId));

    if (raw == null || raw.isEmpty) return [];

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(SavedDeliveryAddress.fromJson)
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<String?> getSelectedAddressId(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_selectedAddressKey(userId));
  }

  Future<void> saveAddress(
    String userId,
    SavedDeliveryAddress address, {
    bool select = true,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final addresses = await getAddresses(userId);

    addresses.removeWhere((item) => item.id == address.id);
    addresses.add(address);

    await prefs.setString(
      _addressesKey(userId),
      jsonEncode(addresses.map((item) => item.toJson()).toList()),
    );

    if (select) {
      await prefs.setString(_selectedAddressKey(userId), address.id);
    }
  }

  Future<void> selectAddress(String userId, String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_selectedAddressKey(userId), id);
  }
}
