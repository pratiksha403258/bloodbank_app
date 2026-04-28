import 'package:flutter/material.dart';

class BloodDonationBenefitsScreen extends StatelessWidget {
  final List<Map<String, dynamic>> benefits = [
    {
      "title": "Saves Lives",
      "desc": "A single donation can save up to three lives.",
      "icon": Icons.favorite
    },
    {
      "title": "Improves Heart Health",
      "desc": "Regular donation helps reduce iron levels and improves heart health.",
      "icon": Icons.health_and_safety
    },
    {
      "title": "Stimulates Blood Production",
      "desc": "New blood cells are generated after donation, keeping your body healthy.",
      "icon": Icons.bloodtype
    },
    {
      "title": "Free Health Checkup",
      "desc": "Every donation includes a mini health screening.",
      "icon": Icons.medical_services
    },
    {
      "title": "Helps Community",
      "desc": "Your small contribution can help hospitals and emergency cases.",
      "icon": Icons.people
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.redAccent,
        title: Text("Benefits of Blood Donation"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView.builder(
          itemCount: benefits.length,
          itemBuilder: (context, index) {
            return Card(
              elevation: 2,
              margin: EdgeInsets.symmetric(vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.redAccent.withOpacity(0.1),
                  child: Icon(
                    benefits[index]["icon"],
                    color: Colors.redAccent,
                  ),
                ),
                title: Text(
                  benefits[index]["title"],
                  style: TextStyle(
                      fontSize: 17, fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  benefits[index]["desc"],
                  style: TextStyle(fontSize: 15),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
