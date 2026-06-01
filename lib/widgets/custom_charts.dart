import 'dart:math';
import 'package:flutter/material.dart';

/// A custom circular progress indicator that displays class averages and letter grades.
class GradeCircularProgress extends StatelessWidget {
  final double percentage;
  final String letterGrade;
  final double size;

  const GradeCircularProgress({
    super.key,
    required this.percentage,
    required this.letterGrade,
    this.size = 130.0,
  });

  @override
  Widget build(BuildContext context) {
    Color progressColor;
    if (percentage >= 85.0) {
      progressColor = const Color(0xFF10B981); // Emerald Green
    } else if (percentage >= 70.0) {
      progressColor = const Color(0xFF3B82F6); // Blue
    } else if (percentage >= 60.0) {
      progressColor = const Color(0xFFF59E0B); // Amber
    } else if (percentage > 0.0) {
      progressColor = const Color(0xFFEF4444); // Red
    } else {
      progressColor = Colors.grey.shade300;
    }

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Subtle drop shadow track circle
          Container(
            width: size - 8.0,
            height: size - 8.0,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: progressColor.withOpacity(0.06),
                  blurRadius: 10.0,
                  spreadRadius: 2.0,
                ),
              ],
            ),
          ),
          CustomPaint(
            size: Size(size, size),
            painter: _CircularProgressPainter(
              percentage: percentage,
              progressColor: progressColor,
              trackColor: Colors.grey.shade100,
              strokeWidth: 9.0,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                letterGrade.isNotEmpty ? letterGrade : '-',
                style: TextStyle(
                  fontSize: size * 0.22,
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 1.0),
              Text(
                '${percentage.toStringAsFixed(1)}%',
                style: TextStyle(
                  fontSize: size * 0.09,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CircularProgressPainter extends CustomPainter {
  final double percentage;
  final Color progressColor;
  final Color trackColor;
  final double strokeWidth;

  _CircularProgressPainter({
    required this.percentage,
    required this.progressColor,
    required this.trackColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width / 2, size.height / 2) - (strokeWidth / 2);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    final double sweepAngle = (percentage / 100.0) * 2 * pi;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2, // Start at 12 o'clock
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _CircularProgressPainter oldDelegate) {
    return oldDelegate.percentage != percentage ||
        oldDelegate.progressColor != progressColor ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

/// A beautiful vertical bar chart to show the count of grades (A, B, C, D, F).
class GradeDistributionBarChart extends StatelessWidget {
  final Map<String, int> distribution;
  final double height;

  const GradeDistributionBarChart({
    super.key,
    required this.distribution,
    this.height = 180.0,
  });

  @override
  Widget build(BuildContext context) {
    final List<String> categories = ['A', 'B', 'C', 'D', 'F'];
    final List<int> counts = categories.map((cat) => distribution[cat] ?? 0).toList();
    final int maxCount = counts.reduce(max);
    final int totalCount = counts.fold(0, (a, b) => a + b);

    final Map<String, Color> barColors = {
      'A': const Color(0xFF10B981),
      'B': const Color(0xFF3B82F6),
      'C': const Color(0xFF6366F1),
      'D': const Color(0xFFF59E0B),
      'F': const Color(0xFFEF4444),
    };

    return SizedBox(
      height: height,
      child: Column(
        children: [
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(categories.length, (index) {
                final cat = categories[index];
                final count = counts[index];
                final double ratio = maxCount > 0 ? count / maxCount : 0.0;
                final barColor = barColors[cat] ?? Colors.grey;

                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      count.toString(),
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF475569),
                      ),
                    ),
                    const SizedBox(height: 6.0),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 600),
                      curve: Curves.easeOutCubic,
                      width: 22.0,
                      height: max(ratio * (height - 50), 4.0),
                      decoration: BoxDecoration(
                        color: count > 0 ? barColor : Colors.grey.shade100,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(5.0),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8.0),
                    Text(
                      cat,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF94A3B8),
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),
          if (totalCount > 0) ...[
            const SizedBox(height: 12.0),
            Text(
              'Class distribution of $totalCount students',
              style: TextStyle(
                fontSize: 10.5,
                color: Colors.grey.shade400,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A comparison bar showing Student's Score vs Class Average on a horizontal slider.
class ClassComparisonBar extends StatelessWidget {
  final double myScore;
  final double classAverage;

  const ClassComparisonBar({
    super.key,
    required this.myScore,
    required this.classAverage,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 8.0,
                  height: 8.0,
                  decoration: const BoxDecoration(
                    color: Color(0xFF4F46E5), // Indigo for student
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6.0),
                const Text(
                  'My Score',
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Color(0xFF475569)),
                ),
              ],
            ),
            Row(
              children: [
                Container(
                  width: 8.0,
                  height: 8.0,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF59E0B), // Amber for class avg
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6.0),
                const Text(
                  'Class Average',
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Color(0xFF475569)),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16.0),
        
        // Custom painted bullet indicator line
        CustomPaint(
          size: const Size(double.infinity, 32.0),
          painter: _ComparisonPainter(
            myScore: myScore,
            classAverage: classAverage,
          ),
        ),
      ],
    );
  }
}

class _ComparisonPainter extends CustomPainter {
  final double myScore;
  final double classAverage;

  _ComparisonPainter({required this.myScore, required this.classAverage});

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    
    // 1. Draw track
    final trackPaint = Paint()
      ..color = Colors.grey.shade100
      ..strokeWidth = 6.0
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(0, y), Offset(size.width, y), trackPaint);

    // 2. Draw student fill from 0 to myScore
    final double myX = (myScore / 100.0) * size.width;
    final fillPaint = Paint()
      ..color = const Color(0xFF4F46E5).withOpacity(0.2)
      ..strokeWidth = 6.0
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(0, y), Offset(myX, y), fillPaint);

    // 3. Draw class average indicator dot
    final double avgX = (classAverage / 100.0) * size.width;
    final avgPaint = Paint()
      ..color = const Color(0xFFF59E0B)
      ..style = PaintingStyle.fill;
    
    // Draw class avg outer ring and inner dot
    canvas.drawCircle(Offset(avgX, y), 8.0, Paint()..color = const Color(0xFFFEF3C7));
    canvas.drawCircle(Offset(avgX, y), 4.5, avgPaint);

    // 4. Draw student indicator dot
    final myDotPaint = Paint()
      ..color = const Color(0xFF4F46E5)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(myX, y), 9.0, Paint()..color = const Color(0xFFEEF2FF));
    canvas.drawCircle(Offset(myX, y), 5.5, myDotPaint);

    // 5. Text values below indicators
    const textStyle = TextStyle(
      color: Color(0xFF1E293B),
      fontSize: 10.0,
      fontWeight: FontWeight.bold,
    );
    
    final TextPainter tpMy = TextPainter(
      text: TextSpan(text: '${myScore.toStringAsFixed(1)}%', style: textStyle.copyWith(color: const Color(0xFF4F46E5))),
      textDirection: TextDirection.ltr,
    )..layout();

    final TextPainter tpAvg = TextPainter(
      text: TextSpan(text: '${classAverage.toStringAsFixed(1)}%', style: textStyle.copyWith(color: const Color(0xFFD97706))),
      textDirection: TextDirection.ltr,
    )..layout();

    // Prevent text collision by nudging
    double myTextX = myX - (tpMy.width / 2);
    double avgTextX = avgX - (tpAvg.width / 2);

    if ((myTextX - avgTextX).abs() < 30.0) {
      if (myX < avgX) {
        myTextX -= 12.0;
        avgTextX += 12.0;
      } else {
        myTextX += 12.0;
        avgTextX -= 12.0;
      }
    }

    tpMy.paint(canvas, Offset(myTextX.clamp(0, size.width - tpMy.width), y - 24.0));
    tpAvg.paint(canvas, Offset(avgTextX.clamp(0, size.width - tpAvg.width), y + 10.0));
  }

  @override
  bool shouldRepaint(covariant _ComparisonPainter oldDelegate) {
    return oldDelegate.myScore != myScore || oldDelegate.classAverage != classAverage;
  }
}
