// qr_display_page.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:loyaltycustomer/utils/qr_code_utils.dart';
// Adjust import path as needed

class QrDisplayPage extends StatefulWidget {
  final String deviceId;

  const QrDisplayPage({super.key, required this.deviceId});

  @override
  State<QrDisplayPage> createState() => _QrDisplayPageState();
}

class _QrDisplayPageState extends State<QrDisplayPage> {
  String? _qrImagePath;
  bool _isLoading = false;
  String _statusMessage = 'Initializing...';

  @override
  void initState() {
    super.initState();
    _generateAndShowQrCode();
  }

  Future<void> _generateAndShowQrCode() async {
    setState(() {
      _isLoading = true;
      _statusMessage = 'Searching for existing QR code...';
    });

    final String qrData = widget.deviceId;
    final String fileName = 'device_qr_${widget.deviceId.substring(0, 8)}';

    // Check if the QR code image already exists in persistent storage
    final directory = await getApplicationDocumentsDirectory();
    final String filePath = '${directory.path}/$fileName.png';
    
    await Future.delayed(const Duration(milliseconds: 800));
    final bool exists = await File(filePath).exists();

    if (exists) {
      setState(() {
        _qrImagePath = filePath;
        _isLoading = false;
        _statusMessage = 'Existing QR found.';
      });
      return; // DO NOT generate a new one
    }

    setState(() => _statusMessage = 'No existing QR found. Generating one...');

    // If it does not exist, a QR code should be generated and saved
    final String? path = await QrCodeUtil.generateAndSaveQrCode(
      data: qrData,
      fileName: fileName,
      context: context,
      size: 250.0,
      saveToGallery: true, // Save to gallery if generating for the first time
    );

    setState(() {
      _qrImagePath = path;
      _isLoading = false;
    });
  }




  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My QR Code')),
      body: Center(
        child: _isLoading
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(_statusMessage),
                ],
              )
            : _qrImagePath != null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Scan this QR code:',
                    style: TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 20),
                  // Display the QR code from the generated image path
                  Image.file(
                    File(_qrImagePath!),
                    width: 250,
                    height: 250,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 20),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Failed to generate QR Code.',
                    style: TextStyle(color: Colors.red, fontSize: 16),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _generateAndShowQrCode,
                    child: const Text('Try Again'),
                  ),
                ],
              ),
      ),
    );
  }
}
