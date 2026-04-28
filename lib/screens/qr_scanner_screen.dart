// lib/screens/qr_scanner_screen.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';

class QRScannerScreen extends StatefulWidget {
  final int userId;
  const QRScannerScreen({super.key, required this.userId});

  @override
  State<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen>
    with SingleTickerProviderStateMixin {

  bool isScanning = true;
  bool torchOn = false;
  bool scanSuccess = false;
  bool cameraReady = false;

  final MobileScannerController cameraController = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    facing: CameraFacing.back,
  );

  late AnimationController laserController;

  @override
  void initState() {
    super.initState();

    laserController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _requestPermission();
  }

  // ---------------- CAMERA PERMISSION ----------------
  Future<void> _requestPermission() async {
    final status = await Permission.camera.request();

    if (!status.isGranted) {
      if (!mounted) return;

      await showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("Camera Permission Required"),
          content: const Text("Please allow camera access to scan QR codes."),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("OK"),
            )
          ],
        ),
      );

      Navigator.pop(context);
      return;
    }

    setState(() => cameraReady = true);
  }

  @override
  void dispose() {
    isScanning = false;
    cameraController.dispose();
    laserController.dispose();
    super.dispose();
  }

  // ---------------- HANDLE SCAN ----------------
  void handleScan(String scanned) async {
    if (!isScanning) return;

    debugPrint("RAW QR => $scanned");

    try {
      final d = jsonDecode(scanned);

      final offerId = d["o"] ?? d["offer_id"];
      final shopId = d["s"] ?? d["shop_id"];
      final secret = d["k"] ?? d["secret"];

      if (offerId == null || shopId == null || secret == null) {
        throw Exception("Invalid QR format");
      }

      setState(() {
        scanSuccess = true;
        isScanning = false;
      });

      await Future.delayed(const Duration(milliseconds: 300));

      Navigator.pop(
        context,
        jsonEncode({
          "offer_id": offerId,
          "shop_id": shopId,
          "secret": secret,
        }),
      );
    } catch (e) {
      debugPrint("❌ QR ERROR => $e");

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Invalid QR Code")),
      );

      setState(() {
        scanSuccess = false;
        isScanning = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final scanBox = MediaQuery.of(context).size.width * 0.70;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("Scan Coupon"),
        backgroundColor: Colors.redAccent,
        actions: [
          IconButton(
            icon: Icon(
              torchOn ? Icons.flash_on : Icons.flash_off,
              color: Colors.white,
            ),
            onPressed: () async {
              await cameraController.toggleTorch();
              setState(() => torchOn = !torchOn);
            },
          ),
          IconButton(
            icon: const Icon(Icons.cameraswitch_rounded, color: Colors.white),
            onPressed: () async {
              await cameraController.switchCamera();
            },
          ),
        ],
      ),

      body: cameraReady
          ? Stack(
              children: [
                MobileScanner(
                  controller: cameraController,
                  onDetect: (capture) {
                    final code = capture.barcodes.first.rawValue;
                    if (code != null) {
                      handleScan(code); // ✅ IMPORTANT
                    }
                  },
                ),

                 // -------- White Border --------
          Align(
            alignment: Alignment.center,
            child: Container(
              width: scanBox,
              height: scanBox,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: scanSuccess ? Colors.greenAccent : Colors.white,
                  width: 3,
                ),
              ),
            ),
          ),

          // -------- Laser --------
          if (!scanSuccess)
            AnimatedBuilder(
              animation: laserController,
              builder: (_, __) {
                return Positioned(
                  top: (MediaQuery.of(context).size.height / 2 - scanBox / 2)
                      + (laserController.value * scanBox),
                  left: MediaQuery.of(context).size.width / 2 - scanBox / 2,
                  child: Container(
                    width: scanBox,
                    height: 3,
                    color: Colors.redAccent,
                  ),
                );
              },
            ),

              ],
            )
          : const Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
    );
  }
}
