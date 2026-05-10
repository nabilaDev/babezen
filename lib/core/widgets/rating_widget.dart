import 'package:flutter/material.dart';

class RatingWidget extends StatefulWidget {
  final double rating;
  final int maxRating;
  final double size;
  final Color? activeColor;
  final Color? inactiveColor;
  final bool allowRating;
  final Function(double)? onRatingChanged;
  
  const RatingWidget({
    super.key,
    required this.rating,
    this.maxRating = 5,
    this.size = 20.0,
    this.activeColor,
    this.inactiveColor,
    this.allowRating = false,
    this.onRatingChanged,
  });

  @override
  State<RatingWidget> createState() => _RatingWidgetState();
}

class _RatingWidgetState extends State<RatingWidget> {
  late double _currentRating;

  @override
  void initState() {
    super.initState();
    _currentRating = widget.rating;
  }

  @override
  void didUpdateWidget(RatingWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.rating != widget.rating) {
      _currentRating = widget.rating;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(widget.maxRating, (index) {
        final starIndex = index + 1;
        final isActive = starIndex <= _currentRating;
        final isHalf = starIndex - 0.5 <= _currentRating && _currentRating < starIndex;
        
        return GestureDetector(
          onTap: widget.allowRating ? () => _updateRating(starIndex.toDouble()) : null,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 2),
            child: Icon(
              isHalf ? Icons.star_half : Icons.star,
              size: widget.size,
              color: isActive || isHalf
                  ? (widget.activeColor ?? Colors.amber)
                  : (widget.inactiveColor ?? Colors.grey.shade300),
            ),
          ),
        );
      }),
    );
  }

  void _updateRating(double rating) {
    setState(() {
      _currentRating = rating;
    });
    widget.onRatingChanged?.call(rating);
  }
}