import 'package:flutter/material.dart';

import '../../core/utils/persian_digits.dart';
import '../../data/models/user_data_models.dart';

Color seriesProgressFillColor(SeriesProgressColor color) {
  return switch (color) {
    SeriesProgressColor.grey => Colors.transparent,
    SeriesProgressColor.green => const Color(0xFF2E7D32),
    SeriesProgressColor.purple => const Color(0xFF7B1FA2),
    SeriesProgressColor.red => const Color(0xFFC62828),
    SeriesProgressColor.yellow => const Color(0xFFF9A825),
  };
}

class SeriesProgressBar extends StatelessWidget {
  const SeriesProgressBar({
    super.key,
    required this.info,
    this.showLabel = true,
    this.height = 6,
  });

  final SeriesProgressInfo info;
  final bool showLabel;
  final double height;

  @override
  Widget build(BuildContext context) {
    final fraction = (info.percent / 100).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: SizedBox(
            height: height,
            child: Stack(
              fit: StackFit.expand,
              children: [
                const ColoredBox(color: Colors.black),
                FractionallySizedBox(
                  widthFactor: fraction,
                  alignment: Alignment.centerRight,
                  child: ColoredBox(
                    color: seriesProgressFillColor(info.color),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (showLabel) ...[
          const SizedBox(height: 6),
          Text(
            'پیشرفت تماشا: ${info.percent.faFixed(0)}٪ '
            '(${info.watchedCount.fa} از ${info.totalCount.fa} قسمت)',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          Text(
            info.colorLabel,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: seriesProgressFillColor(info.color) == Colors.transparent
                      ? Colors.grey
                      : seriesProgressFillColor(info.color),
                ),
          ),
        ],
      ],
    );
  }
}

class SeriesProgressLegend extends StatelessWidget {
  const SeriesProgressLegend({super.key});

  @override
  Widget build(BuildContext context) {
    const items = [
      (Colors.black, 'بی‌رنگ یا مشکی: هنوز قسمتی مشاهده نشده است'),
      (Color(0xFFF9A825), 'زرد: قسمت دیده‌نشده باقی مانده'),
      (Color(0xFF2E7D32), 'سبز: همه قسمت‌های فعلی دیده شده؛ سریال ادامه دارد'),
      (Color(0xFF7B1FA2), 'بنفش: سریال تمام شده و کامل دیده شده'),
      (Color(0xFFC62828), 'قرمز: تماشا متوقف شده و سریال تمام نشده'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('راهنمای رنگ پیشرفت', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        ...items.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              children: [
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: item.$1,
                    borderRadius: BorderRadius.circular(3),
                    border: Border.all(color: Colors.white24),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    item.$2,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
