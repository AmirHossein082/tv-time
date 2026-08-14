import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/utils/persian_digits.dart';
import '../../data/models/user_data_models.dart';

class ReviewTile extends StatefulWidget {
  const ReviewTile({super.key, required this.review});

  final Review review;

  @override
  State<ReviewTile> createState() => _ReviewTileState();
}

class _ReviewTileState extends State<ReviewTile> {
  bool _showSpoiler = false;

  @override
  Widget build(BuildContext context) {
    final date = DateFormat('yyyy/MM/dd').format(widget.review.createdAt).fa;
    final hidden = widget.review.isSpoiler && !_showSpoiler;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  child: Text(widget.review.username.characters.first),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.review.username,
                          style: Theme.of(context).textTheme.titleMedium),
                      Text(date,
                          style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                if (widget.review.isSpoiler)
                  const Chip(
                    label: Text('اسپویلر'),
                    backgroundColor: Colors.orange,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (hidden)
              TextButton(
                onPressed: () => setState(() => _showSpoiler = true),
                child: const Text('نمایش نظر (حاوی اسپویلر)'),
              )
            else
              Text(widget.review.content),
          ],
        ),
      ),
    );
  }
}
