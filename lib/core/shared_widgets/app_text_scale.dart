import 'package:flutter/material.dart';

/// Respeta el tamaño de letra de Android hasta [max] (CORE-030). Por encima,
/// importes, fechas y nombres no cabrían en tarjetas y botones.
class AppTextScale extends StatelessWidget {
  const AppTextScale({super.key, required this.child});

  static const double max = 1.3;

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      MediaQuery.withClampedTextScaling(maxScaleFactor: max, child: child);
}
