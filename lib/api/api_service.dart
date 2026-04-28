import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  /// Your local server IP
  static const String baseUrl = "http://192.168.1.82:5000";

  /// Banner image path
  static const String baseImageUrl = "$baseUrl/uploads/offers/";

  // -----------------------------------------------------
  // AUTH
  // -----------------------------------------------------
  static Future<Map<String, dynamic>> login(String email, String password) async {
    final uri = Uri.parse("$baseUrl/api/auth/login");
    final response = await http.post(
      uri,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"email": email, "password": password}),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> register(Map<String, dynamic> body) async {
    final uri = Uri.parse("$baseUrl/api/auth/register");
    final resp = await http.post(
      uri,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(body),
    );
    return jsonDecode(resp.body);
  }

  // -----------------------------------------------------
  // DONATION API
  // -----------------------------------------------------
  static Future<Map<String, dynamic>> submitDonation(Map<String, dynamic> body) async {
    final uri = Uri.parse("$baseUrl/api/donation/submit");
    final resp = await http.post(
      uri,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(body),
    );
    return jsonDecode(resp.body);
  }

  static Future<Map<String, dynamic>> getTotalDonations(String userId) async {
    final uri = Uri.parse("$baseUrl/api/donation/total/$userId");
    final resp = await http.get(uri);
    return jsonDecode(resp.body);
  }

  static Future<Map<String, dynamic>> getLastDonation(String userId) async {
    final uri = Uri.parse("$baseUrl/api/donation/last/$userId");
    final resp = await http.get(uri);
    return jsonDecode(resp.body);
  }

  // -----------------------------------------------------
  // BLOOD BANKS
  // -----------------------------------------------------
  static Future<List<dynamic>> getBloodBanks() async {
    final uri = Uri.parse("$baseUrl/api/bloodbanks");
    final resp = await http.get(uri);
    return jsonDecode(resp.body);
  }

  static Future<List<dynamic>> getBanks(String cityId) async {
    final uri = Uri.parse("$baseUrl/api/donation/bloodbanks/by-city/$cityId");
    final resp = await http.get(uri);

    if (resp.statusCode == 200) {
      return jsonDecode(resp.body);
    } else {
      print("⚠ Failed banks: ${resp.statusCode}");
      return [];
    }
  }

  // -----------------------------------------------------
  // LOCATION
  // -----------------------------------------------------
  static Future<List<dynamic>> getCities() async {
    final uri = Uri.parse("$baseUrl/api/location/cities");
    final resp = await http.get(uri);
    return jsonDecode(resp.body);
  }

  // -----------------------------------------------------
  // OFFERS
  // -----------------------------------------------------
  static Future<List<dynamic>> getOffers() async {
    final uri = Uri.parse("$baseUrl/api/offers/all");
    final resp = await http.get(uri);
    return jsonDecode(resp.body);
  }

  // -----------------------------------------------------
  // USER PROFILE
  // -----------------------------------------------------
  static Future<Map<String, dynamic>?> getUserProfileIfExists() async {
    try {
      final uri = Uri.parse("$baseUrl/api/user/profile");
      final resp = await http.get(uri);
      return jsonDecode(resp.body);
    } catch (e) {
      return null;
    }
  }

  // COUPONS - FETCH USER COUPONS

  static Future<List<dynamic>> getUserCoupons(String userId) async {
    final url = Uri.parse("$baseUrl/api/coupons/user/$userId");

    final resp = await http.get(url);

    if (resp.statusCode == 200) {
      try {
        final data = jsonDecode(resp.body);
        if (data is List) {
          return data;
        }
        return [];
      } catch (e) {
        print(" JSON PARSE ERROR: $e");
        return [];
      }
    } else {
      print(" API ERROR: ${resp.statusCode}");
      return [];
    }
  }

  // -----------------------------------------------------
  //  SHOPKEEPER QR VERIFY (FINAL CORRECT API)
  // -----------------------------------------------------
  static Future<Map<String, dynamic>> verifyShopkeeperCoupon(
      Map<String, dynamic> payload) async {
    final url = Uri.parse("$baseUrl/api/shopkeepers/verify-coupon");

    print(" VERIFY PAYLOAD => $payload");

    final resp = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(payload),
    );

    print(" VERIFY RESPONSE => ${resp.body}");

    return jsonDecode(resp.body);
  }

  // -----------------------------------------------------
  // FINAL APPROVE (Creates Coupon)
  // -----------------------------------------------------
  static Future<Map<String, dynamic>> finalApproveDonation({
    required String donationId,
    required String userId,
    required String offerId,
  }) async {
    final url = Uri.parse("$baseUrl/api/bank/final-approve");

    final resp = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "donationId": donationId,
        "userId": userId,
        "offerId": offerId,
      }),
    );

    return jsonDecode(resp.body);
  }
}