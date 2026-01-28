import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsPage extends StatefulWidget {
  static const String routeName = "/settings";
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool notif = true;
  bool darkMode = false;
  String language = "English";

  @override
  void initState() {
    super.initState();
    loadSettings();
  }

  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString("appSettings");

    if (data != null && data.isNotEmpty) {
      final json = jsonDecode(data);
      notif = json["notif"];
      darkMode = json["darkMode"];
      language = json["language"];
    }

    setState(() {});
  }

  Future<void> saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      "appSettings",
      jsonEncode({
        "notif": notif,
        "darkMode": darkMode,
        "language": language,
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.cyan.shade50,
      appBar: AppBar(
        backgroundColor: Colors.cyan,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Settings",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _switchTile(
              icon: Icons.notifications_none,
              title: "Notifications",
              value: notif,
              onChanged: (val) async {
                notif = val;
                await saveSettings();
                setState(() {});
              },
            ),
            const SizedBox(height: 12),
            _switchTile(
              icon: Icons.dark_mode_outlined,
              title: "Dark Mode",
              value: darkMode,
              onChanged: (val) async {
                darkMode = val;
                await saveSettings();
                setState(() {});
              },
            ),
            const SizedBox(height: 12),

            //  Language Dropdown
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.cyan.withOpacity(0.12),
                    blurRadius: 8,
                    spreadRadius: 2,
                    offset: const Offset(0, 4),
                  )
                ],
              ),
              child: Row(
                children: [
                  const Icon(Icons.language, color: Colors.cyan),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      "Language",
                      style:
                      TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                    ),
                  ),
                  DropdownButton<String>(
                    value: language,
                    underline: const SizedBox(),
                    items: const [
                      DropdownMenuItem(value: "English", child: Text("English")),
                      DropdownMenuItem(value: "Khmer", child: Text("Khmer")),
                    ],
                    onChanged: (value) async {
                      language = value!;
                      await saveSettings();
                      setState(() {});
                    },
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _switchTile({
    required IconData icon,
    required String title,
    required bool value,
    required Function(bool) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.cyan.withOpacity(0.12),
            blurRadius: 8,
            spreadRadius: 2,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.cyan),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            ),
          ),
          Switch(
            value: value,
            activeColor: Colors.cyan,
            onChanged: onChanged,
          )
        ],
      ),
    );
  }
}
