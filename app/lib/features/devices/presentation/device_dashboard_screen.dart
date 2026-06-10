import 'package:flutter/material.dart';

class DeviceDashboardScreen extends StatelessWidget {
  const DeviceDashboardScreen({super.key, required this.deviceId});
  final String deviceId;
  @override
  Widget build(BuildContext context) => Scaffold(body: Center(child: Text('Device $deviceId — M5')));
}
