import 'package:flutter/material.dart';
import '../../constant.dart';

/// Leave 36% of the container on each side of the placeholder text.
const upcomingPaddingFraction = 0.24;
const upcomingLabel = 'Up coming';

class UpcomingPlaceholder extends StatelessWidget {
  const UpcomingPlaceholder({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: FractionallySizedBox(
      widthFactor: 1 - upcomingPaddingFraction * 2,
      heightFactor: 1 - upcomingPaddingFraction * 2,
      child: FittedBox(
        fit: BoxFit.contain,
        child: Text(upcomingLabel, style: animatedPhotoStyle, maxLines: 1),
      ),
    ),
  );
}
