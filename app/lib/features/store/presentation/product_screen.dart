import 'package:flutter/material.dart';

class ProductScreen extends StatelessWidget {
  const ProductScreen({super.key, required this.productId});
  final String productId;
  @override
  Widget build(BuildContext context) => Scaffold(body: Center(child: Text('Product $productId — M2')));
}
