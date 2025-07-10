import 'package:flutter/material.dart';

class NotificationSettingsPage extends StatelessWidget {
  final String prayerName;

  const NotificationSettingsPage({super.key, required this.prayerName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('$prayerName uchun bildirishnoma'),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black,
      ),
      body: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.volume_up, color: Colors.green),
            title: const Text('Oddiy ovoz', style: TextStyle(color: Colors.black)),
            onTap: () {
              // implement simple sound
            },
          ),
          ListTile(
            leading: const Icon(Icons.surround_sound, color: Colors.blue),
            title: const Text('Azon', style: TextStyle(color: Colors.black)),
            onTap: () {
              // implement azan sound
            },
          ),
          ListTile(
            leading: const Icon(Icons.volume_off, color: Colors.red),
            title: const Text('Ovozsiz', style: TextStyle(color: Colors.black)),
            onTap: () {
              // implement mute
            },
          ),
        ],
      ),
    );
  }
}
