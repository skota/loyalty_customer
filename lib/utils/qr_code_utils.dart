import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_gallery_saver/image_gallery_saver.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:ui' as ui;

class QrCodeUtil {
  static Future<String?> generateAndSaveQrCode({
    required String data,
    required String fileName,
    required BuildContext context,
    double size = 200.0,
    bool saveToGallery = true,
  }) async {
    // 1. Request storage permissions if saving to gallery
    if (saveToGallery) {
      var status = await Permission.storage.request();
      if (!status.isGranted) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Storage permission denied. Cannot save QR code.'),
            ),
          );
        }
        return null;
      }
    }

    try {
      // 2. Generate the QR code image bytes directly using QrPainter
      final QrPainter painter = QrPainter(
        data: data,
        version: QrVersions.auto,
        gapless: true,
        dataModuleStyle: const QrDataModuleStyle(
          dataModuleShape: QrDataModuleShape.square,
          color: Colors.black,
        ),
        eyeStyle: const QrEyeStyle(
          eyeShape: QrEyeShape.square,
          color: Colors.black,
        ),
      );

      final ui.Image image = await painter.toImage(size);
      final ByteData? byteData = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );
      final Uint8List? pngBytes = byteData?.buffer.asUint8List();

      if (pngBytes == null) {
        throw Exception("Failed to convert QR code to PNG bytes.");
      }

      // 3. Save the image to a persistent file
      final directory = await getApplicationDocumentsDirectory();
      final filePath = '${directory.path}/$fileName.png';
      final file = File(filePath);
      await file.writeAsBytes(pngBytes);

      // 4. Save to gallery if requested
      if (saveToGallery) {
        final result = await ImageGallerySaver.saveFile(file.path);
        print('Gallery Save Result: $result');
      }

      return filePath;
    } catch (e) {
      print('Error generating or saving QR code: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving QR code: ${e.toString()}')),
        );
      }
      return null;
    }
  }
}

