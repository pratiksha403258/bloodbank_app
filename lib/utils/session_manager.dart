import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class SessionManager {
  static const _kUser = "user";

  // =============================
  // SAVE USER (AFTER LOGIN/REGISTER)
  // =============================
  static Future<void> saveUser(Map<String, dynamic> user) async {
    final p = await SharedPreferences.getInstance();

    String? bloodGroup =
        user["blood_group"] ?? user["bloodGroup"] ?? user["bloodgroup"];

    String? mobile =
        user["mobile"] ?? user["phone"] ?? user["contact"] ?? "";

    Map<String, dynamic> safeUser = {
      "id": "${user["id"]}",
      "name": user["name"] ?? "",
      "email": user["email"] ?? "",
      "role": user["role"] ?? "",
      "mobile": mobile ?? "",
      "blood_group": bloodGroup ?? "",
      "age": "${user["age"] ?? ""}",
      "address": user["address"] ?? "",
      "dob": user["dob"] ?? "",
      "city_id": "${user["city_id"] ?? ""}",
      "district_id": "${user["district_id"] ?? ""}",
      "state_id": "${user["state_id"] ?? ""}",
    };

    await p.setString(_kUser, jsonEncode(safeUser));
  }

  // =============================
  // GET USER DATA ANYTIME
  // =============================
  static Future<Map<String, dynamic>> getUser() async {
    final p = await SharedPreferences.getInstance();
    String? data = p.getString(_kUser);

    if (data == null) return {};
    return jsonDecode(data);
  }

  // =============================
  // LOGOUT
  // =============================
  static Future<void> logout() async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_kUser);
  }

  // =============================
  // SAVE EXTRA FIELDS
  // =============================
  static Future<void> saveUserDOB(String dob) async {
    final prefs = await SharedPreferences.getInstance();
    final user = await getUser();
    user["dob"] = dob;
    prefs.setString(_kUser, jsonEncode(user));
  }

  static Future<void> saveUserAge(String age) async {
    final prefs = await SharedPreferences.getInstance();
    final user = await getUser();
    user["age"] = age;
    prefs.setString(_kUser, jsonEncode(user));
  }

  static Future<void> saveBloodGroup(String bg) async {
    final prefs = await SharedPreferences.getInstance();
    final user = await getUser();
    user["blood_group"] = bg;
    prefs.setString(_kUser, jsonEncode(user));
  }

  // =============================
  // GETTERS
  // =============================
  static Future<String?> getUserDOB() async => (await getUser())["dob"];
  static Future<String?> getUserAge() async => (await getUser())["age"];
  static Future<String?> getSavedBloodGroup() async =>
      (await getUser())["blood_group"];

  //  ADDED CORRECTLY BELOW INSIDE CLASS
  static Future<String?> getUserMobile() async =>
      (await getUser())["mobile"];

  static Future<String?> getUserBloodGroup() async =>
      (await getUser())["blood_group"];
}
