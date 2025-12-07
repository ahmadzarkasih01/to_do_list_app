import 'package:flutter/material.dart';

/// StatelessWidget: Ringkasan header kecil
class HeaderSummary extends StatelessWidget {
  final int total;
  final int completed;

  const HeaderSummary({Key? key, required this.total, required this.completed}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final remaining = total - completed;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('$remaining tersisa', style: Theme.of(context).textTheme.titleMedium),
        Text('$completed selesai • $total total', style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}