import 'package:bloodbank_app/screens/user_profile_screen.dart';
import 'package:flutter/material.dart';
import '../utils/session_manager.dart';
import 'donation_form_screen.dart';

class AppDrawer extends StatelessWidget {
  final VoidCallback? onLogout;
  AppDrawer({this.onLogout});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: Colors.redAccent),
              child: Text(
                "USER PANEL",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),

            ListTile(
              leading: Icon(Icons.dashboard),
              title: Text("Dashboard"),
              onTap: () => Navigator.pop(context),
            ),

            ListTile(
              leading: Icon(Icons.bloodtype),
              title: Text("Donate Blood"),
              onTap: () async {
                Navigator.pop(context);

                final user = await SessionManager.getUser();

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DonationFormScreen(
                      userId: user["id"].toString(),
                      name: user["name"] ?? "",
                      email: user["email"] ?? "",
                      bloodGroup: user["blood_group"] ??
                          user["bloodGroup"] ??
                          "Not Set",
                    ),
                  ),
                );
              },
            ),

            ListTile(
              leading: Icon(Icons.card_giftcard),
              title: Text("My Coupons"),
              onTap: () => Navigator.pop(context),
            ),

           ListTile(
  leading: Icon(Icons.local_offer_outlined),
  title: Text("Offers"),
  onTap: () {
    Navigator.pushNamed(context, "/offers");
  },
),


            ListTile(
              leading: Icon(Icons.logout, color: Colors.red),
              title: Text("Logout", style: TextStyle(color: Colors.red)),
              onTap: onLogout,
            ),

            ListTile(
  leading: Icon(Icons.person),
  title: Text("Profile"),
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) =>UserProfileScreen()),
    );
  },
),

          ],
        ),
      ),
    );
  }
}
