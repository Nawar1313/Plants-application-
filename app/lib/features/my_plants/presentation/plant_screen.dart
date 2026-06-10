import 'package:flutter/material.dart';

class PlantScreen extends StatelessWidget {
  const PlantScreen({super.key, required this.plantId});
  final String plantId;
  @override
  Widget build(BuildContext context) => Scaffold(body: Center(child: Text('Plant $plantId — M3')));
}
