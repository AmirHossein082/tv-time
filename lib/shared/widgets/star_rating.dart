import 'package:flutter/material.dart';

import '../../core/utils/persian_digits.dart';

class StarRating extends StatelessWidget {
  const StarRating({
    super.key,
    required this.value,
    this.onChanged,
    this.size = 28,
  });

  final int value;
  final ValueChanged<int>? onChanged;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final starValue = index + 1;
        return IconButton(
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
          onPressed: onChanged == null ? null : () => onChanged!(starValue),
          icon: Icon(
            starValue <= value ? Icons.star : Icons.star_border,
            color: Colors.amber,
            size: size,
          ),
        );
      }),
    );
  }
}

class StarDistribution extends StatelessWidget {
  const StarDistribution({
    super.key,
    required this.percentages,
  });

  final Map<int, double> percentages;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(5, (index) {
        final stars = 5 - index;
        final percent = percentages[stars] ?? 0;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            children: [
              Text(stars.fa),
              const Icon(Icons.star, color: Colors.amber, size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: LinearProgressIndicator(
                  value: percent / 100,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(width: 8),
              Text('${percent.faFixed(0)}٪'),
            ],
          ),
        );
      }),
    );
  }
}
