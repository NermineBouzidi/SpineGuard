import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dart:async';
import '../../services/auth_service.dart';
import '../../services/posture_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _rotationController;

  // Dynamic user data
  String userName = "User"; // Default value
  bool isLoading = true; // Loading state

  // Live posture data
  double currentAngle = 0.0;
  String postureStatus = "Unknown";
  Timer? _postureTimer;
  final PostureService _postureService = PostureService();

  // Mock/static data
  final int currentMinutes = 23;
  final int targetMinutes = 60;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();

    _rotationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();

    // Load user profile
    _loadUserProfile();

    // Start polling posture
    _startPosturePolling();
  }

  void _startPosturePolling() {
    _postureTimer = Timer.periodic(const Duration(seconds: 2), (timer) async {
      final data = await _postureService.getLatestPosture();
      if (data != null && mounted) {
        setState(() {
          currentAngle = (data["angle"] ?? 0).toDouble();
          postureStatus = (data["posture"] ?? "Unknown");
        });
      }
    });
  }

  Future<void> _loadUserProfile() async {
    final authService = AuthService();
    final response = await authService.getUserProfile();

    if (response["success"] == true && response["user"] != null) {
      setState(() {
        userName = response["user"]["name"] ?? "User";
        isLoading = false;
      });
    } else {
      setState(() {
        isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response["message"] ?? "Failed to load profile"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _rotationController.dispose();
    _postureTimer?.cancel();
    super.dispose();
  }

  Color _getPostureColor() {
    if (currentAngle <= 10) return const Color(0xFF10B981); // Excellent
    if (currentAngle <= 20) return const Color(0xFF10B981); // Good
    if (currentAngle <= 30) return const Color(0xFFF59E0B); // Average
    return const Color(0xFFEF4444); // Bad
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              _buildHeader(),
              const SizedBox(height: 30),
              _buildWeeklyCalendar(),
              const SizedBox(height: 30),
              _buildMainCard(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // ==================== HEADER ====================
// ==================== HEADER ====================
Widget _buildHeader() {
  String firstName = "User";
  if (!isLoading && userName.contains(' ')) {
    firstName = userName.split(' ')[0];
  } else if (!isLoading) {
    firstName = userName;
  }

  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFF0F0F0),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.person,
              color: Color(0xFF7C3AED),
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isLoading ? 'Welcome User' : 'Welcome $firstName',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF111827),
                ),
              ),
              Text(
                _todayDate(),
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF6B7280),
                ),
              ),
            ],
          ),
        ],
      ),
      // Removed battery container
    ],
  );
}


  // ==================== WEEKLY CALENDAR ====================
   // ==================== WEEKLY CALENDAR ====================
  Widget _buildWeeklyCalendar() {
    final today = DateTime.now();
    final weekDays = List.generate(7, (index) {
      final date = today.subtract(Duration(days: today.weekday - 1 - index));
      return date;
    });

    return SizedBox(
      height: 80,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 7,
        itemBuilder: (context, index) {
          final date = weekDays[index];
          final isToday = date.day == today.day;

          return Container(
            width: 50,
            margin: const EdgeInsets.only(right: 8),
            child: Column(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: isToday
                        ? const Color(0xFF7C3AED)
                        : Colors.transparent,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isToday
                          ? const Color(0xFF7C3AED)
                          : const Color(0xFFE5E7EB),
                      width: 1.5,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      '${date.day}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isToday ? Colors.white : const Color(0xFF374151),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _getWeekdayShort(date.weekday),
                  style: TextStyle(
                    fontSize: 11,
                    color: isToday
                        ? const Color(0xFF7C3AED)
                        : const Color(0xFF6B7280),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
  // ==================== MAIN CARD ====================
  Widget _buildMainCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.purple.withOpacity(0.15),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            _buildLiveMonitoringBadge(),
            const SizedBox(height: 24),
            _buildSpineVisualization(),
            const SizedBox(height: 24),
            _buildPostureStatus(),
            const SizedBox(height: 20),
            _buildProgressIndicator(),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: const Color(0xFF8B5CF6).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: AnimatedBuilder(
                animation: _rotationController,
                builder: (context, child) {
                  return Transform.rotate(
                    angle: _rotationController.value * 2 * math.pi,
                    child: const Icon(
                      Icons.arrow_upward,
                      color: Color(0xFF8B5CF6),
                      size: 18,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: '$currentMinutes',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF8B5CF6),
                    ),
                  ),
                  TextSpan(
                    text: '/$targetMinutes min',
                    style: const TextStyle(
                      fontSize: 16,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ==================== SPINE VISUALIZATION ====================
  Widget _buildSpineVisualization() {
    return Container(
      width: double.infinity,
      height: 300,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF8B5CF6),
            Color(0xFFA78BFA),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.purple.withOpacity(0.3),
            blurRadius: 25,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  colors: [
                    _getPostureColor().withOpacity(0.2),
                    Colors.transparent,
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          Center(
            child: CustomPaint(
              size: const Size(200, 280),
              painter: SpinePainter(
                angle: currentAngle,
                color: Colors.white,
                spineWidth: 6.0,
              ),
            ),
          ),
          Positioned(
            bottom: 20,
            left: 0,
            right: 0,
            child: Center(
              child: Column(
                children: [
                  Text(
                    '${currentAngle.toStringAsFixed(0)}°',
                    style: const TextStyle(
                      fontSize: 42,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -1,
                    ),
                  ),
                  const Text(
                    'INCLINATION',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.white70,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPostureStatus() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: _getPostureColor(),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              postureStatus,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: _getPostureColor(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Posture quality • ${currentAngle.toStringAsFixed(1)}° angle',
          style: const TextStyle(
            fontSize: 13,
            color: Color(0xFF6B7280),
          ),
        ),
      ],
    );
  }

  Widget _buildLiveMonitoringBadge() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start, // Align to the left
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            border: Border.all(
              color: const Color(0xFF10B981).withOpacity(0.3),
              width: 1.5,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  return Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF10B981).withOpacity(
                            0.5 + (_pulseController.value * 0.5),
                          ),
                          blurRadius: 8,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(width: 10),
              const Text(
                'Live monitoring',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF10B981),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ==================== HELPERS ====================
  String _todayDate() {
    final now = DateTime.now();
    final weekday = _getFullWeekdayName(now.weekday);
    final month = _getFullMonthName(now.month);
    return "$weekday, $month ${now.day}, ${now.year}";
  }

  String _getFullMonthName(int month) {
    const months = [
      "January", "February", "March", "April", "May", "June",
      "July", "August", "September", "October", "November", "December"
    ];
    return months[month - 1];
  }

  String _getFullWeekdayName(int weekday) {
    const days = [
      "Monday", "Tuesday", "Wednesday", "Thursday",
      "Friday", "Saturday", "Sunday"
    ];
    return days[weekday - 1];
  }
  String _getWeekdayShort(int weekday) {
    const days = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];
    return days[weekday - 1];
  }

  String _getMonthName(int month) {
    const months = [
      "Jan", "Feb", "Mar", "Apr", "May", "Jun",
      "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"
    ];
    return months[month - 1];
  }

  String _getWeekdayName(int weekday) {
    const days = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];
    return days[weekday - 1];
  }
}

// ==================== ENHANCED SPINE PAINTER ====================
class SpinePainter extends CustomPainter {
  final double angle;
  final Color color;
  final double spineWidth;

  SpinePainter({
    required this.angle,
    required this.color,
    this.spineWidth = 6.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Create paints for different parts
    final vertebraPaint = Paint()
      ..color = color.withOpacity(0.9)
      ..style = PaintingStyle.fill;

    // Calculate spine points with natural S-curve and angle influence
    final List<Offset> spinePoints = [];
    final centerX = size.width / 2;
    
    // Parameters for the spine curve
    final double spineHeight = size.height * 0.85;
    final double headRadius = 20.0;
    final double startY = headRadius + 10;
    
    // Create spine points
    for (double i = 0; i <= spineHeight; i += 3) {
      double progress = i / spineHeight;
      double x = centerX;
      
      // Natural S-curve
      if (progress < 0.25) {
        // Cervical (neck) - slight curve
        x += math.sin(progress * math.pi * 4) * 8;
      } else if (progress < 0.65) {
        // Thoracic (upper back) - outward curve
        x += math.sin((progress - 0.25) * math.pi * 2) * 15;
      } else {
        // Lumbar (lower back) - inward curve
        x -= math.sin((progress - 0.65) * math.pi * 2.5) * 12;
      }
      
      // Add angle influence (affects upper spine more)
      double angleInfluence = (1 - progress) * (angle / 90.0) * 25;
      x += angleInfluence;
      
      spinePoints.add(Offset(x, startY + i));
    }

    // Draw the head (circle at top)
    final headCenter = Offset(centerX + (angle / 90.0) * 15, startY - 5);
    canvas.drawCircle(
      headCenter,
      headRadius,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill,
    );

    // Draw vertebrae (curved segments along spine)
    final int vertebraCount = 24;
    for (int i = 0; i < vertebraCount; i++) {
      final double t = i / (vertebraCount - 1);
      final int pointIndex = (t * (spinePoints.length - 1)).toInt();
      
      if (pointIndex < spinePoints.length - 1) {
        final point = spinePoints[pointIndex];
        final nextPoint = spinePoints[math.min(pointIndex + 5, spinePoints.length - 1)];
        
        // Calculate angle for this vertebra
        double segmentAngle = math.atan2(
          nextPoint.dy - point.dy,
          nextPoint.dx - point.dx,
        );
        
        // Draw curved vertebra shape
        canvas.save();
        canvas.translate(point.dx, point.dy);
        canvas.rotate(segmentAngle);
        
        // Create curved vertebra path
        final vertebraPath = Path();
        final curveWidth = 12.0 - (i / vertebraCount) * 3; // Taper toward bottom
        final curveHeight = 6.0;
        
        // Left side curve
        vertebraPath.moveTo(-curveWidth, -curveHeight / 2);
        vertebraPath.quadraticBezierTo(
          -curveWidth * 1.3, 0,
          -curveWidth, curveHeight / 2,
        );
        
        // Bottom
        vertebraPath.lineTo(curveWidth, curveHeight / 2);
        
        // Right side curve
        vertebraPath.quadraticBezierTo(
          curveWidth * 1.3, 0,
          curveWidth, -curveHeight / 2,
        );
        
        vertebraPath.close();
        
        canvas.drawPath(vertebraPath, vertebraPaint);
        canvas.restore();
      }
    }

    // Draw central spine line
    final spinePath = Path();
    if (spinePoints.isNotEmpty) {
      spinePath.moveTo(spinePoints.first.dx, spinePoints.first.dy);
      
      // Use quadratic curves for smoother appearance
      for (int i = 1; i < spinePoints.length - 1; i += 2) {
        final current = spinePoints[i];
        final next = spinePoints[math.min(i + 1, spinePoints.length - 1)];
        spinePath.quadraticBezierTo(
          current.dx, current.dy,
          next.dx, next.dy,
        );
      }
    }
    
    canvas.drawPath(
      spinePath,
      Paint()
        ..color = color
        ..strokeWidth = 4.0
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );

    // Draw pelvis at bottom
    if (spinePoints.isNotEmpty) {
      final basePoint = spinePoints.last;
      final pelvisPath = Path();
      
      // Curved pelvis shape
      pelvisPath.moveTo(basePoint.dx - 30, basePoint.dy);
      pelvisPath.quadraticBezierTo(
        basePoint.dx - 25, basePoint.dy + 15,
        basePoint.dx - 15, basePoint.dy + 20,
      );
      pelvisPath.lineTo(basePoint.dx + 15, basePoint.dy + 20);
      pelvisPath.quadraticBezierTo(
        basePoint.dx + 25, basePoint.dy + 15,
        basePoint.dx + 30, basePoint.dy,
      );
      pelvisPath.close();
      
      canvas.drawPath(
        pelvisPath,
        Paint()
          ..color = color.withOpacity(0.9)
          ..style = PaintingStyle.fill,
      );
    }
  }

  @override
  bool shouldRepaint(covariant SpinePainter oldDelegate) {
    return oldDelegate.angle != angle ||
           oldDelegate.color != color ||
           oldDelegate.spineWidth != spineWidth;
  }
}