import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

/// 1刻みの星評価ウィジェット
class StarRatingWidget extends StatelessWidget {
  const StarRatingWidget({
    super.key,
    required this.rating,
    this.onRatingUpdate,
    this.size = 40,
    this.readOnly = false,
  });

  final double rating;
  final ValueChanged<double>? onRatingUpdate;
  final double size;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    return RatingBar.builder(
      initialRating: rating,
      minRating: 1,
      direction: Axis.horizontal,
      allowHalfRating: false,
      itemCount: 5,
      itemSize: size,
      ignoreGestures: readOnly,
      unratedColor: Colors.grey.withAlpha(76),
      itemBuilder: (context, _) =>
          const Icon(Icons.star_rounded, color: Colors.amber),
      onRatingUpdate: (value) {
        onRatingUpdate?.call(value);
      },
    );
  }
}
