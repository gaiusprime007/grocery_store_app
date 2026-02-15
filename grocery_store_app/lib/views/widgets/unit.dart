import 'package:flutter/material.dart';

class UnitWidget extends StatelessWidget {
  final String unit;
  const UnitWidget({super.key, required this.unit});

  @override
  Widget build(BuildContext context) {
    return Text(
      ' per $unit',
      style: const TextStyle(fontSize: 16, color: Colors.grey),
    );
  }
}
