
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../utils/session_manager.dart';
import '../api/api_service.dart';
import 'donation_form_screen.dart';
import 'drawer_widget.dart';
import 'login_screen.dart';

class DashboardScreen extends StatefulWidget {
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String? userId;
  String name = "";
  String email = "";
  String bloodGroup = "Not Set";
  int totalDonations = 0;
  int activeCoupons = 0;
  DateTime? lastDonation;
  DateTime? nextEligible;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() async {
    final u = await SessionManager.getUser();
    setState(() {
      userId = u['id'];
      name = (u['name'] ?? "");
      email = (u['email'] ?? "");
    });
    await _fetchDashboardData();
  }

 Future<void> _fetchDashboardData() async {
  if (userId == null) return;

  setState(() => loading = true);

  try {
    
    //  FIXED LAST DONATION LOGIC
    
    final lastResp = await ApiService.getTotalDonations(userId!);

    final rawDate = lastResp['lastDonation'];

    if (rawDate != null && rawDate.toString().isNotEmpty) {
      lastDonation = DateTime.tryParse(rawDate.toString());

      if (lastDonation != null) {
        nextEligible = lastDonation!.add(Duration(days: 90));
      }
    } else {
      lastDonation = null;
      nextEligible = null;
    }

    
    // TOTAL DONATIONS
    
    final totalResp = await ApiService.getTotalDonations(userId!);
    totalDonations = (totalResp['total'] ?? 0);

    
    final couponList = await ApiService.getUserCoupons(userId!);
activeCoupons = couponList.length;


    
    // USER PROFILE FOR BLOOD GROUP
   
    try {
      final profile = await ApiService.getUserProfileIfExists();
      if (profile != null && profile['user'] != null) {
        bloodGroup = profile['user']['blood_group']
            ?? profile['user']['bloodGroup']
            ?? bloodGroup;
      }
    } catch (_) {}

  } catch (e) {
    print("Dashboard error: $e");
  } finally {
    setState(() => loading = false);
  }
}


  String _formatDate(DateTime? d) {
    if (d == null) return "You can donate again on:";
    final f = DateFormat('dd MMM yyyy');
    return "You can donate again on: ${f.format(d)}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: AppDrawer(onLogout: () async {
        await SessionManager.logout();
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginScreen()));
      }),
      appBar: AppBar(
        title: Text("Welcome \$name"),
        backgroundColor: Colors.deepOrange,
        actions: [Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Center(child: Text("Donation Request Status:")))],
      ),
      body: loading ? Center(child: CircularProgressIndicator()) : SingleChildScrollView(
        padding: EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // banner
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [Colors.red.shade300, Colors.red.shade200]),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0,4))],
              ),
              child: Text("Save Lives, Donate Blood", style: TextStyle(fontSize: 20, color: Colors.white, fontWeight: FontWeight.bold)),
            ),
            SizedBox(height: 12),
            // cards row
            Row(
              children: [
                Expanded(child: InfoCard(title: "Your Blood Group", value: bloodGroup, color: Colors.pink.shade50)),
                SizedBox(width: 8),
                Expanded(child: InfoCard(title: "Total Donations", value: totalDonations.toString(), color: Colors.pink.shade50)),
                SizedBox(width: 8),
                Expanded(child: InfoCard(title: "Active Coupons", value: activeCoupons.toString(), color: Colors.orange.shade50)),
              ],
            ),
            SizedBox(height: 12),
            Text("Your Next Eligible Donation Date", style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 6),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Text(nextEligible == null ? "You can donate again on:" : _formatDate(nextEligible)),
              ),
            ),
            SizedBox(height: 14),
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => DonationFormScreen(userId: userId!, name: name, email: email, bloodGroup: bloodGroup)));
                  },
                  icon: Icon(Icons.bloodtype),
                  label: Text("Donate Blood"),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, padding: EdgeInsets.symmetric(vertical:12, horizontal:16)),
                ),
                SizedBox(width: 12),
                OutlinedButton.icon(onPressed: _fetchDashboardData, icon: Icon(Icons.refresh), label: Text("Refresh"))
              ],
            ),
            SizedBox(height: 20),
            // Placeholder for "Why Your Blood Matters" etc.
            Card(
              child: Padding(
                padding: EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Why Your Blood Matters", style: TextStyle(fontWeight: FontWeight.bold)),
                    SizedBox(height:8),
                    Text("One donation can save up to 3 lives. Keep track of your donations and get notified when you are eligible again."),
                  ],
                ),
              ),
            )
            
          ],
        ),
      ),
    );
  }
}

class InfoCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;
  InfoCard({required this.title, required this.value, this.color = Colors.white});
  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 4,
      child: Container(
        padding: EdgeInsets.symmetric(vertical:18, horizontal:12),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
        child: Column(
          children: [
            Text(title, style: TextStyle(fontSize: 14)),
            SizedBox(height: 8),
            Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold))
          ],
        ),
      ),
    );
  }
}
