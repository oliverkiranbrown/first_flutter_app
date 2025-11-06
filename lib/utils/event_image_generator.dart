import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class EventImage extends StatelessWidget {
  final String title;
  final String location;
  final String time;
  final Color backgroundColor;
  final IconData eventIcon;

  const EventImage({
    super.key,
    required this.title,
    required this.location,
    required this.time,
    required this.backgroundColor,
    required this.eventIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 400,
      height: 200,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        children: [
          // background icon (faint, like a watermark)
          Align(
            alignment: Alignment.centerRight,
            child: Icon(
              eventIcon, // choose any Google icon here
              size: 120,
              color: Colors.white.withValues(alpha: 0.5),
            ),
          ),

          // foreground text
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(
                      Icons.access_time,
                      color: Colors.white,
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    Text(time, style: const TextStyle(color: Colors.white)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.place, color: Colors.white, size: 18),
                    const SizedBox(width: 6),
                    Text(location, style: const TextStyle(color: Colors.white)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
