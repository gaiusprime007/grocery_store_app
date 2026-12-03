import 'package:flutter/material.dart' show CircularProgressIndicator;
import '../../core/theme/theme_x.dart';
import 'package:flutter/widgets.dart';


class CustomProgressIndicator extends StatelessWidget {
 

  const CustomProgressIndicator({
  super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              context.surface,
                            ),
                          ),
                        );
  }
}