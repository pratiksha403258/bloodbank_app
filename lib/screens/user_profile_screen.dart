import 'package:flutter/material.dart';
import '../utils/session_manager.dart';

class UserProfileScreen extends StatefulWidget {
  @override
  _UserProfileScreenState createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  String name = "";
  String email = "";
  String mobile = "";
  String bloodGroup = "";
  String age = "";
  String address = "";

  @override
  void initState() {
    super.initState();
    loadUserProfile();
  }

  Future<void> loadUserProfile() async {
    final user = await SessionManager.getUser();
    final savedBg = await SessionManager.getSavedBloodGroup();
    final savedAge = await SessionManager.getUserAge();

    setState(() {
      name = user["name"] ?? "";
      email = user["email"] ?? "";
      mobile = user["mobile"] ?? "Not Available";

      bloodGroup = (savedBg != null && savedBg.isNotEmpty)
    ? savedBg
    : (user["blood_group"] ?? "Not Set");


      age = savedAge ?? user["age"] ?? "Not Available";

      address = user["address"] ?? "";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black.withOpacity(0.4),

      body: Center(
        child: Container(
          width: MediaQuery.of(context).size.width * 0.88,
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Text(
                "My Profile",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              SizedBox(height: 20),

              profileRow("Name", name),
              profileRow("Email", email),
              profileRow("Mobile", mobile),
              profileRow("Blood Group", bloodGroup),
              profileRow("Age", age),
              profileRow("Address", address),

              SizedBox(height: 25),

              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {

                        final updated = await Navigator.pushNamed(
                          context,
                          "/editProfile",
                        );

                        if (updated != null && updated is Map) {
                          setState(() {
                            name = updated["name"] ?? name;
                            email = updated["email"] ?? email;
                            mobile = updated["mobile"] ?? mobile;
                            bloodGroup = updated["bloodGroup"] ?? bloodGroup;
                            age = updated["age"] ?? age;
                            address = updated["address"] ?? address;
                          });
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        padding: EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text("Edit Profile",
                          style: TextStyle(color: Colors.white, fontSize: 16)),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey.shade700,
                        padding: EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text("Close",
                          style: TextStyle(color: Colors.white, fontSize: 16)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget profileRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Text(
            "$title:",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              value.isEmpty ? "Not Provided" : value,
              style: TextStyle(fontSize: 16),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
