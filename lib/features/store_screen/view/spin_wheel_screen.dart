import 'dart:math';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../app_config/text.dart';
import '../../home_screen/view/home_screen.dart';

/// A spin wheel screen with a gamified look, featuring a starry overlay,
/// a brightly colored wheel, and a custom pointer whose wide side
/// points into the wheel.
class SpinWheelScreen extends ConsumerStatefulWidget {
  final String spinWheelId;
  final int minReward;
  final int maxReward;
  final int spinCost;

  const SpinWheelScreen({
    Key? key,
    required this.spinWheelId,
    required this.minReward,
    required this.maxReward,
    required this.spinCost,
  }) : super(key: key);

  @override
  ConsumerState<SpinWheelScreen> createState() => _SpinWheelScreenState();
}

class _SpinWheelScreenState extends ConsumerState<SpinWheelScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  double wheelAngle = 0.0; // in degrees
  bool isSpinning = false;
  int? winningReward;

  // We'll have 8 segments on the wheel
  final int numberOfSegments = 8;
  late List<int> rewards;

  @override
  void initState() {
    super.initState();

    // Evenly distribute reward values between minReward and maxReward
    rewards = List.generate(numberOfSegments, (i) {
      final fraction = i / (numberOfSegments - 1);
      return widget.minReward +
          (fraction * (widget.maxReward - widget.minReward)).round();
    });

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Handles spinning the wheel with an 80% bias towards segments 0 or 1.
  Future<void> spinWheel() async {
    if (isSpinning) return;
    setState(() => isSpinning = true);

    final random = Random();
    int targetSegment;
    final r = random.nextDouble();
    // 80% chance: segments 0 or 1
    if (r < 0.8) {
      targetSegment = (r < 0.56) ? 0 : 1;
    } else {
      // 20% chance among segments 2..7
      targetSegment = 2 + random.nextInt(numberOfSegments - 2);
    }

    // Calculate each segment's angle in degrees
    final double segmentAngle = 360 / numberOfSegments;
    // Center angle for the target segment
    final double targetCenter = targetSegment * segmentAngle + segmentAngle / 2;

    // We want the target segment's center to align with 270° (top).
    double offset = 270 - targetCenter;
    if (offset < 0) offset += 360;
    const int fullRotations = 10;
    final double finalAngle = fullRotations * 360 + offset;

    final animation = Tween<double>(
      begin: wheelAngle,
      end: finalAngle,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutQuart),
    );

    _controller.reset();
    _controller.addListener(() {
      setState(() {
        wheelAngle = animation.value;
      });
    });
    await _controller.forward();
    _controller.removeListener(() {});

    // The winning reward is from the chosen segment
    winningReward = rewards[targetSegment];

    // Call the spin-wheel-reward API with winningReward
    try {
      final dio = Dio();
      final prefs = await SharedPreferences.getInstance();
      final authToken = prefs.getString('auth_token_v2');
      if (authToken == null) {
        throw Exception('Authentication token not found');
      }

      final response = await dio.post(
        'http://72.61.229.6/bot/index.php/spin-wheel-reward',
        data: {'reward': winningReward},
        options: Options(
          headers: {
            'auth-token': authToken,
            'Content-Type': 'multipart/form-data',
          },
        ),
      );

      if (response.statusCode == 200) {
        // Refresh coins across the app
        ref.refresh(coinsProvider);
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text('Congratulations!', style: MyTextStyle.mediumLarge),
            content: Text(
              'You have won $winningReward coins!',
              style: MyTextStyle.smallMedium,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('OK', style: MyTextStyle.smallMedium),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      setState(() => isSpinning = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Transparent AppBar over a decorated background
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          'Spin Wheel',
          style: MyTextStyle.mediumLarge.copyWith(color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Stack(
        children: [
          // 1) Gradient background
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.deepPurple.shade900, Colors.indigo.shade800],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          // 2) Starry overlay for a gamified look
          CustomPaint(
            size: Size.infinite,
            painter: _StarryOverlayPainter(),
          ),
          // 3) Main wheel & content
          LayoutBuilder(
            builder: (context, constraints) {
              // Wheel ~60% of the smaller dimension
              final double wheelSize =
                  min(constraints.maxWidth, constraints.maxHeight) * 0.6;

              return Center(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(height: 9.h),
                      Text(
                        'Spin & Win!',
                        style: MyTextStyle.mediumLarge.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 24.sp,
                        ),
                      ),
                      SizedBox(height: 1.6.h),
                      Text(
                        'Cost: ${widget.spinCost} coins',
                        style: MyTextStyle.mediumLarge.copyWith(
                          color: Colors.white70,
                        ),
                      ),
                      SizedBox(height: 0.8.h),
                      Text(
                        'Reward Range: ${widget.minReward} - ${widget.maxReward} coins',
                        style: MyTextStyle.smallMedium.copyWith(
                          color: Colors.white70,
                        ),
                      ),
                      SizedBox(height: 3.h),
                      // Stack for wheel + pointer
                      Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.center,
                        children: [
                          // Wheel
                          Container(
                            width: wheelSize,
                            height: wheelSize,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                            ),
                            child: Transform.rotate(
                              angle: wheelAngle * (pi / 180),
                              child: CustomPaint(
                                painter: EnhancedSpinWheelPainter(
                                  segments: numberOfSegments,
                                  rewards: rewards,
                                ),
                              ),
                            ),
                          ),
                          // ARROW: the wide side is the tip inside the wheel
                          Positioned(
                            top:
                                -18, // arrow is ~18px above the circle's bounding box
                            child: SizedBox(
                              width: 35,
                              height: 35,
                              child: CustomPaint(
                                painter: EnhancedPointerPainter(),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 3.h),
                      ElevatedButton(
                        onPressed: isSpinning ? null : spinWheel,
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(
                              horizontal: 12.w, vertical: 2.2.h),
                          backgroundColor: Colors.deepOrange,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          elevation: 10,
                        ),
                        child: Text(
                          isSpinning ? 'Spinning...' : 'Spin Now',
                          style: MyTextStyle.smallMedium.copyWith(
                            color: Colors.white,
                            fontSize: 16.sp,
                          ),
                        ),
                      ),
                      SizedBox(height: 10.h),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// A painter for the spin wheel, dividing it into segments with bright colors
/// and drawing each reward value in the center of its segment.
class EnhancedSpinWheelPainter extends CustomPainter {
  final int segments;
  final List<int> rewards;

  EnhancedSpinWheelPainter({required this.segments, required this.rewards});

  @override
  void paint(Canvas canvas, Size size) {
    final radius = size.width / 2;
    final center = Offset(radius, radius);
    final sweepAngle = 2 * pi / segments;

    final paint = Paint()..style = PaintingStyle.fill;
    final List<Color> colors = [
      Colors.red.shade400,
      Colors.orange.shade400,
      Colors.yellow.shade400,
      Colors.green.shade400,
      Colors.blue.shade400,
      Colors.indigo.shade400,
      Colors.purple.shade400,
      Colors.pink.shade400,
    ];

    for (int i = 0; i < segments; i++) {
      final startAngle = i * sweepAngle;
      paint.color = colors[i % colors.length];

      // Draw the segment
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        true,
        paint,
      );

      // White border around the segment
      final borderPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        true,
        borderPaint,
      );

      // Reward text
      final textAngle = startAngle + sweepAngle / 2;
      final double textRadius = radius * 0.65;
      final textOffset = Offset(
        center.dx + textRadius * cos(textAngle),
        center.dy + textRadius * sin(textAngle),
      );

      final textPainter = TextPainter(
        text: TextSpan(
          text: rewards[i].toString(),
          style: MyTextStyle.smallMedium.copyWith(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 16.sp,
            shadows: [
              Shadow(
                blurRadius: 2,
                color: Colors.white,
                offset: Offset(1, 1),
              )
            ],
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      canvas.save();
      canvas.translate(textOffset.dx, textOffset.dy);
      // Rotate so text is upright
      canvas.rotate(textAngle + pi / 2);
      textPainter.paint(
        canvas,
        Offset(-textPainter.width / 2, -textPainter.height / 2),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}

/// A painter that draws a small arrow whose wide edge is the tip, pointed inside
/// the wheel. This ensures the thick side faces the wheel, the narrower side
/// faces outward.
class EnhancedPointerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.yellowAccent;

    // The "tip" is the wide side at the bottom, pointing into the circle.
    // The top is narrow (like the tail).
    final path = Path()
      // Start near top corners
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      // bottom center is the wide tip
      ..lineTo(size.width / 2, size.height)
      ..close();

    // Subtle shadow
    canvas.drawShadow(path, Colors.black54, 4.0, true);
    // Fill arrow
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// A simple painter for adding a starry overlay to the background, for a more
/// gamified look. Draws small, faint circles in random positions.
class _StarryOverlayPainter extends CustomPainter {
  static const int starCount = 25;
  final Random _rand = Random();
  late final List<_StarData> _stars;

  _StarryOverlayPainter() {
    // Generate star positions & properties once
    _stars = List.generate(starCount, (index) {
      return _StarData(
        dx: _rand.nextDouble(), // 0..1, scaled in paint
        dy: _rand.nextDouble(),
        radius: 1.0 + _rand.nextDouble() * 2.0,
        color: Colors.white.withOpacity(0.3 + _rand.nextDouble() * 0.7),
      );
    });
  }

  @override
  void paint(Canvas canvas, Size size) {
    for (final star in _stars) {
      final paint = Paint()..color = star.color;
      final offset = Offset(star.dx * size.width, star.dy * size.height);
      canvas.drawCircle(offset, star.radius, paint);
    }
  }

  @override
  bool shouldRepaint(_StarryOverlayPainter oldDelegate) => false;
}

class _StarData {
  final double dx;
  final double dy;
  final double radius;
  final Color color;
  _StarData({
    required this.dx,
    required this.dy,
    required this.radius,
    required this.color,
  });
}
