import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:loyaltycustomer/utils.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            maybeGenerateDeviceID().then((value) {
              if (context.mounted) {
                context.push(
                  '/home/settings/qr',
                  extra: {'deviceId': value},
                );
              }
            });
          },
          child: const Text('Show My QR Code'),
        ),
      ),
    );

    // Text('Settings Page')); // TODO();
  }
}
