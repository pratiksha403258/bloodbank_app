// lib/screens/my_coupons_screen.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../api/api_service.dart';
import '../utils/session_manager.dart';
import 'qr_scanner_screen.dart';

class MyCouponsScreen extends StatefulWidget {
  final int userId;
  const MyCouponsScreen({super.key, required this.userId});

  @override
  State<MyCouponsScreen> createState() => _MyCouponsScreenState();
}

class _MyCouponsScreenState extends State<MyCouponsScreen> {
  List<dynamic> coupons = [];
  bool loading = true;

  String formatDate(String date) {
    try {
      return DateFormat('dd/MM/yyyy ').format(DateTime.parse(date));
    } catch (e) {
      return date;
    }
  }

  @override
  void initState() {
    super.initState();
    loadCoupons();
  }

  Future<void> loadCoupons() async {
    setState(() => loading = true);

    final user = await SessionManager.getUser();
    final userId = user["id"].toString();

    final data = await ApiService.getUserCoupons(userId);

    // debug print to check backend output
    debugPrint("SERVER COUPONS => $data");

    setState(() {
      coupons = data;
      loading = false;
    });
  }

  bool detectUsed(Map c) {
    final status = (c["status"] ?? "").toString().toLowerCase();
    final updatedAt = c["updated_at"];
    final createdAt = c["created_at"];

    if (status == "used") return true;

    if (updatedAt != null && createdAt != null && updatedAt != createdAt) {
      return true;
    }
    return false;
  }

  Future<void> verifyCoupon(String scannedJson) async {

    debugPrint("SCANNED RAW => $scannedJson");

    Map<String, dynamic> qr;

    try {

      qr = jsonDecode(scannedJson);

    } catch (e) {

      ScaffoldMessenger.of(context).showSnackBar(

        const SnackBar(content: Text("Invalid QR Code")),

      );

      return;

    }

    // ✅ SUPPORT BOTH FORMATS

    final offerId = qr["o"] ?? qr["offer_id"];

    final shopId = qr["s"] ?? qr["shop_id"];

    final secret = qr["k"] ?? qr["secret"];

    if (offerId == null || shopId == null || secret == null) {

      debugPrint("QR PARSE FAILED => $qr");

      ScaffoldMessenger.of(context).showSnackBar(

        const SnackBar(content: Text("Invalid QR Data")),

      );

      return;

    }

    final user = await SessionManager.getUser();

    final payload = {

      "user_id": user["id"],

      "offer_id": offerId,

      "shopkeeper_id": shopId,

      "secret": secret,

    };

    debugPrint("FINAL PAYLOAD => $payload");

    final response = await ApiService.verifyShopkeeperCoupon(payload);

    debugPrint("VERIFY RESPONSE => $response");

    if (!mounted) return;

    if (response["success"] == true) {

      ScaffoldMessenger.of(context).showSnackBar(

        const SnackBar(content: Text("Coupon Redeemed Successfully!")),

      );

      await loadCoupons();

    } else {

      ScaffoldMessenger.of(context).showSnackBar(

        SnackBar(content: Text(response["message"] ?? "Failed")),

      );

    }

  }




  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Coupons"),
        backgroundColor: Colors.redAccent,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : coupons.isEmpty
              ? const Center(child: Text("No coupons available"))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: coupons.length,
                  itemBuilder: (context, index) {
                    final c = Map<String, dynamic>.from(coupons[index]);
                    final isUsed = detectUsed(c);

                    return Card(
                      margin: const EdgeInsets.only(bottom: 20),
                      elevation: 4,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: Opacity(
                        opacity: isUsed ? 0.40 : 1.0,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16)),
                              child: Image.network(
                                ApiService.baseImageUrl + (c["banner_image"] ?? ""),
                                height: 150, width: double.infinity, fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported, size: 80),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Center(child: Text(c["title"] ?? "", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
                            const SizedBox(height: 10),
                            Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("CODE: ${c["code"]}"),
                                  Text("Shop: ${c["shop_name"]}"),
                                  Text("City: ${c["shop_city"]}"),
                                  Text("Valid Till: ${formatDate(c["valid_to"] ?? "")}"),
                                  const SizedBox(height: 6),
                                  Text("Status: ${isUsed ? "used" : c["status"]}", style: TextStyle(fontWeight: FontWeight.bold, color: isUsed ? Colors.red : Colors.green)),
                                  if (isUsed) ...[
                                    const SizedBox(height: 12),
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(12)),
                                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                        const Text("Redeemed Details:", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                                        const SizedBox(height: 6),
                                        Text("Redeemed On: ${formatDate(c["updated_at"] ?? "")}"),
                                      ]),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.redAccent,
        icon: const Icon(Icons.qr_code_scanner),
        label: const Text("Scan Coupon"),
        onPressed: () async {
          final scanned = await Navigator.push(context, MaterialPageRoute(builder: (_) => QRScannerScreen(userId: widget.userId)));
          if (scanned != null) await verifyCoupon(scanned);
        },
      ),
    );
  }
}
