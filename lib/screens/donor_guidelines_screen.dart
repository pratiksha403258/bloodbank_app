import 'package:flutter/material.dart';

class DonorGuidelinesScreen extends StatelessWidget {
  final List<String> guidelines = [
    "You must be at least 18 years old.",
    "You should weigh at least 50 kg.",
    "Do not donate blood on an empty stomach.",
    "Drink plenty of water before and after donating.",
    "Avoid smoking 2 hours before and after donation.",
    "Do not consume alcohol 24 hours before donation.",
    "Ensure minimum 3 months gap between whole blood donations.",
    "You should not have fever, flu, or cold symptoms.",
    "Avoid heavy exercise for 24 hours after donation.",
    "If you recently had surgery, consult the medical team before donating."
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.redAccent,
        title: Text("Donor Guidelines"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView.builder(
          itemCount: guidelines.length,
          itemBuilder: (context, index) {
            return Card(
              elevation: 2,
              margin: EdgeInsets.symmetric(vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: ListTile(
                leading: Icon(Icons.check_circle, color: Colors.redAccent),
                title: Text(
                  guidelines[index],
                  style: TextStyle(fontSize: 16),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
