import 'package:flutter/material.dart';
import 'tabs/settings_tab.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: SettingsTab());
  }
}
