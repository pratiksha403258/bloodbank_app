//import 'dart:ui';
import 'package:flutter/material.dart';
import '../api/api_service.dart';
import '../utils/session_manager.dart';

class RedeemHistoryScreen extends StatefulWidget {
  const RedeemHistoryScreen({super.key});

  @override
  State<RedeemHistoryScreen> createState() => _RedeemHistoryScreenState();
}

class _RedeemHistoryScreenState extends State<RedeemHistoryScreen> {
  List<dynamic> history = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadRedeemHistory();
  }

  Future<void> loadRedeemHistory() async {
    setState(() => loading = true);

    final user = await SessionManager.getUser();
    final String userId = user["id"].toString();

    try {
      // GET USED COUPONS ONLY
     final data = await ApiService.getUserCoupons(userId);

      setState(() {
        history = data;
      });
    } catch (e) {
      print("Error loading redeem history: $e");
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Redeem History"),
        backgroundColor: Colors.red.shade600,
      ),

      body: loading
          ? Center(child: CircularProgressIndicator())
          : history.isEmpty
              ? Center(
                  child: Text(
                    "No redeem history available",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                )

              // ⭐ SHOW USED COUPONS
              : ListView.builder(
                  padding: EdgeInsets.all(16),
                  itemCount: history.length,
                  itemBuilder: (context, index) {
                    final c = history[index];

                    return Container(
                      margin: EdgeInsets.only(bottom: 20),
                      padding: EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 10,
                            offset: Offset(0, 4),
                          )
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Banner Image
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              "${ApiService.baseImageUrl}${c["banner_image"]}",
                              height: 140,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),

                          SizedBox(height: 10),

                          // Title
                          Text(
                            c["title"] ?? "",
                            style: TextStyle(
                                fontSize: 20, fontWeight: FontWeight.bold),
                          ),

                          SizedBox(height: 6),

                          // Discount
                          Text(
                            "${c["discount"]} ${c["discount_type"]}",
                            style: TextStyle(
                                fontSize: 16,
                                color: Colors.red,
                                fontWeight: FontWeight.bold),
                          ),

                          SizedBox(height: 10),

                          // Coupon Code
                          Container(
                            padding: EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Center(
                              child: Text(
                                "Coupon Code: ${c["code"]}",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16),
                              ),
                            ),
                          ),

                          SizedBox(height: 10),

                          // Status
                          Text(
                            "Status: Used",
                            style: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}
