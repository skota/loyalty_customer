import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:go_router/go_router.dart';
import 'package:loyaltycustomer/utils.dart';

class ScanPage extends StatefulWidget {
  const ScanPage({super.key});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  final MobileScannerController controller = MobileScannerController();
  final GlobalKey<_ScanPageState> myWidgetKey = GlobalKey();
  String? detectedCode;
  late String deviceId;

  String? extractLastPathSegment(String url) {
    final uri = Uri.parse(url);
    final segments = uri.pathSegments;
    return segments.isNotEmpty ? segments.last : null;
  }

  void _onDetect(BarcodeCapture capture) {
    // final barcode = capture.barcodes.first;
    String targetUrl = capture.barcodes.first.rawValue ?? '';
    final String? code = extractLastPathSegment(targetUrl);

    if (code != null && mounted) {
      debugPrint('QR code found: $code');
      setState(() {
        detectedCode = code;
      });
    }
  }

  void _onVerifyPressed() async {
    // final context = myWidgetKey.currentContext;

    if (detectedCode == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('No QR code detected yet.')));
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Center(child: CircularProgressIndicator()),
    );

    try {
      /// Getting the current context of the widget in the widget tree
      context.pop(); // remove loading spinner

      final result = await context.push('/result/${detectedCode!}', extra: {'deviceId': deviceId});
      if (result == true && mounted) {
        context.pop(true);
      }
    } catch (e) {
      context.pop(); // remove loading spinner

      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Text("Error"),
          content: Text(e.toString()),
          actions: [
            TextButton(child: Text("OK"), onPressed: () => context.pop()),
          ],
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    maybeGenerateDeviceID().then(
      (value) => {
        setState(() {
          deviceId = value;
        }),
      },
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        title: Text('Scan QR Code'),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: Stack(
        children: [
          MobileScanner(controller: controller, onDetect: _onDetect),

          // Scan Box Overlay
          Positioned(
            top: MediaQuery.of(context).size.height * 0.2,
            left: screenWidth * 0.1,
            child: Container(
              width: screenWidth * 0.8,
              height: screenWidth * 0.8,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.greenAccent, width: 3),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),

          // Bottom Panel with Verify Button
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              color: Colors.black.withOpacity(0.7),
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    detectedCode != null
                        ? "QR code detected. Press verify."
                        : "Align QR code inside the box",
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  SizedBox(height: 12),
                  ElevatedButton.icon(
                    icon: Icon(Icons.verified),
                    label: Text("Verify Now"),
                    onPressed: _onVerifyPressed,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
