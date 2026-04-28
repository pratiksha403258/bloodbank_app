import 'package:flutter/material.dart';
import '../api/api_service.dart';

class UserOffersScreen extends StatefulWidget {
  @override
  State<UserOffersScreen> createState() => _UserOffersScreenState();
}

class _UserOffersScreenState extends State<UserOffersScreen> {
  List offers = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadOffers();
  }

  Future<void> loadOffers() async {
    try {
      final resp = await ApiService.getOffers();
      setState(() {
        offers = resp;
      });
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Failed to load offers")));
    } finally {
      loading = false;
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Available Offers"),
        backgroundColor: Colors.red,
      ),

      body: loading
          ? Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: EdgeInsets.all(15),
              itemCount: offers.length,
              itemBuilder: (context, index) {
                final o = offers[index];

                return Card(
                  elevation: 5,
                  margin: EdgeInsets.only(bottom: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Banner Image
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            "${ApiService.baseImageUrl}${o['banner_image'] ?? ''}",
                            height: 150,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stack) =>
                                Icon(Icons.image_not_supported, size: 80),
                          ),
                        ),

                        SizedBox(height: 10),

                        // Title
                        Text(
                          o["title"] ?? "No Title",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        SizedBox(height: 5),

                        // Description
                        Text(
                          o["description"] ?? "No description available.",
                          style: TextStyle(color: Colors.grey.shade700),
                        ),

                        SizedBox(height: 10),

                        // Discount
                        Text(
                          "Discount: ${o["discount"] ?? ""} ${o["discount_type"] ?? ""}",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                          ),
                        ),

                        SizedBox(height: 10),

                        // Shop Name + City
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("Shop: ${o["shop_name"] ?? "N/A"}"),
                            Text("City: ${o["city_name"] ?? "N/A"}"),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
