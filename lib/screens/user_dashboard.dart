import 'package:bloodbank_app/screens/donation_form_screen.dart';
import 'package:bloodbank_app/screens/user_coupons_screen.dart';
import 'package:bloodbank_app/screens/user_offers.dart';
import 'package:bloodbank_app/screens/user_profile_screen.dart';
import 'package:flutter/material.dart';
import '../api/api_service.dart';
import '../utils/session_manager.dart';

class UserDashboardScreen extends StatefulWidget {
  @override
  State<UserDashboardScreen> createState() => _UserDashboardScreenState();
}

class _UserDashboardScreenState extends State<UserDashboardScreen> {
  String name = "";
  String bloodGroup = "Not Set";
  int totalDonations = 0;
  int activeCoupons = 0;
  String nextDonationDate = "--";
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadDashboard();
  }

  // INFO ICON
  Widget _infoIcon(IconData icon, String label) {
    return Column(
      children: [
        CircleAvatar(
          radius: 26,
          backgroundColor: Colors.red.shade100,
          child: Icon(icon, size: 28, color: Colors.red.shade600),
        ),
        SizedBox(height: 6),
        Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Future<void> loadDashboard() async {
    final user = await SessionManager.getUser();
    final String userId = user["id"] ?? "";

    name = user["name"] ?? "";

    try {
      final last = await ApiService.getTotalDonations(userId);
      final total = await ApiService.getTotalDonations(userId);
      final couponList = await ApiService.getUserCoupons(userId);

      setState(() {
        bloodGroup = user["bloodGroup"] ?? "Not Set";
        totalDonations = total["total"] ?? 0;
        activeCoupons = couponList.where((c) => c["status"] == "active").length;
        nextDonationDate = last["nextDonationDate"] ?? "--";
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xfff5f6fa),

      drawer: Drawer(
        child: ListView(
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: Colors.red.shade600),
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Text("USER PANEL",
                    style: TextStyle(color: Colors.white, fontSize: 22)),
              ),
            ),

            ListTile(
              leading: Icon(Icons.dashboard),
              title: Text("Dashboard"),
            ),

            ListTile(
              leading: Icon(Icons.person),
              title: Text("Profile"),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => UserProfileScreen()),
                );
              },
            ),

            ListTile(
              leading: Icon(Icons.logout, color: Colors.red),
              title: Text("Logout", style: TextStyle(color: Colors.red)),
              onTap: () {
                SessionManager.logout();
                Navigator.pushReplacementNamed(context, "/login");
              },
            ),
          ],
        ),
      ),

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        iconTheme: IconThemeData(color: Colors.black),
        title: Text("Welcome $name", style: TextStyle(color: Colors.black)),
      ),

      body: loading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // Header Banner
                  Container(
                    padding: EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.red.shade400, Colors.red.shade300],
                      ),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Save Lives, Donate Blood",
                            style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.white)),
                        SizedBox(height: 4),
                        Text("Your one donation can save up to 3 lives.",
                            style: TextStyle(color: Colors.white70)),
                      ],
                    ),
                  ),

                  SizedBox(height: 20),

                  // Info Box
                  Container(
                    padding: EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black12,
                            blurRadius: 8,
                            offset: Offset(0, 4))
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Why Donating Blood Matters ❤️",
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                        SizedBox(height: 12),

                        Text(
                          "Every blood donation can save up to three lives. "
                          "Your contribution helps accident victims, surgery patients, "
                          "newborn babies, and people fighting cancer.",
                          style: TextStyle(fontSize: 15, height: 1.5),
                        ),

                        SizedBox(height: 18),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _infoIcon(Icons.favorite, "Save Lives"),
                            _infoIcon(Icons.health_and_safety, "Help Patients"),
                            _infoIcon(Icons.volunteer_activism, "Be a Hero"),
                          ],
                        ),

                        SizedBox(height: 14),

                        Text(
                          "Be proud of your decision. Someone is alive today because "
                          "a donor like you chose to help. ❤️",
                          style: TextStyle(fontSize: 14, color: Colors.black87),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 25),

                  // DONATION FORM BUTTON
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        final user = await SessionManager.getUser();

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DonationFormScreen(
                              userId: user["id"].toString(),
                              name: user["name"] ?? "",
                              email: user["email"] ?? "",
                              bloodGroup: user["bloodGroup"] ?? "Not Set",
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: Colors.red.shade600,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text("Fill Donation Form",
                          style: TextStyle(
                              fontSize: 18,
                              color: Colors.white,
                              fontWeight: FontWeight.bold)),
                    ),
                  ),

                  SizedBox(height: 16),

                  // MY COUPONS BUTTON (FIXED)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        final user = await SessionManager.getUser();
                        final int userId = int.parse(user["id"]);

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MyCouponsScreen(userId: userId),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: Colors.green.shade600,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        "My Coupons",
                        style: TextStyle(
                            fontSize: 18,
                            color: Colors.white,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),

                  SizedBox(height: 16),

                  // VIEW OFFERS BUTTON
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => UserOffersScreen()),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: Colors.orange.shade600,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text("View Offers",
                          style: TextStyle(
                              fontSize: 18,
                              color: Colors.white,
                              fontWeight: FontWeight.bold)),
                    ),
                  ),

                  SizedBox(height: 20),
                ],
              ),
            ),
    );
  }
}
