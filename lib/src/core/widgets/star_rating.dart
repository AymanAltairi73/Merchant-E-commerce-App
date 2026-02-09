import 'package:flutter/material.dart';

class StarRating extends StatelessWidget {
  final double rating;
  final int starCount;
  final double size;
  final Color color;
  final bool isInteractive;
  final Function(double)? onRatingChanged;

  const StarRating({
    super.key,
    this.rating = 0.0,
    this.starCount = 5,
    this.size = 24.0,
    this.color = Colors.amber,
    this.isInteractive = false,
    this.onRatingChanged,
  });

  Widget _buildStar(BuildContext context, int index) {
    IconData icon;
    if (index >= rating) {
      icon = Icons.star_border;
    } else if (index > rating - 1 && index < rating) {
      icon = Icons.star_half;
    } else {
      icon = Icons.star;
    }

    final starIcon = Icon(icon, size: size, color: color);

    if (isInteractive && onRatingChanged != null) {
      return GestureDetector(
        onTap: () {
          onRatingChanged!(index + 1.0);
        },
        child: starIcon,
      );
    }
    return starIcon;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(starCount, (index) => _buildStar(context, index)),
    );
  }
}
