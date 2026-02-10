import 'package:flutter/material.dart';
import 'dart:math' as math;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _rotationController;
  
  // Mock data - Replace with real API data
  final String userName = "Nermine";
  final int currentMinutes = 23;
  final int targetMinutes = 60;
  final int batteryLevel = 80;
  final double currentAngle = 12.0;
  final String postureStatus = "Good";
  final bool isESP32Connected = true;
  final int packetId = 1234;
  final double temperature = 36.8;
  final String deviceId = "esp32-stm32-001";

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
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _rotationController.dispose();
    super.dispose();
  }

  Color _getPostureColor() {
    if (currentAngle <= 10) return const Color(0xFF10B981); // Excellent - Green
    if (currentAngle <= 20) return const Color(0xFF10B981); // Good - Green
    if (currentAngle <= 30) return const Color(0xFFF59E0B); // Average - Orange
    return const Color(0xFFEF4444); // Bad - Red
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
              const SizedBox(height: 16),
              if (isESP32Connected) _buildESP32DataPanel(),
              const SizedBox(height: 16),
              _buildAICoachCard(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // ==================== HEADER ====================
  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome, $userName 👋',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade900,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _todayDate(),
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
        Row(
          children: [
            if (isESP32Connected)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    AnimatedBuilder(
                      animation: _pulseController,
                      builder: (context, child) {
                        return Container(
                          width: 8,
                          height: 8,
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
                    const SizedBox(width: 6),
                    Text(
                      '#$packetId',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF10B981),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(width: 12),
            Row(
              children: [
                Text(
                  '$batteryLevel%',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade900,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.battery_charging_full,
                  color: batteryLevel > 50
                      ? const Color(0xFF10B981)
                      : batteryLevel > 20
                          ? const Color(0xFFF59E0B)
                          : const Color(0xFFEF4444),
                  size: 24,
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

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
            margin: const EdgeInsets.only(right: 12),
            child: Column(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: isToday
                        ? const Color(0xFF8B5CF6)
                        : Colors.transparent,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isToday
                          ? const Color(0xFF8B5CF6)
                          : Colors.grey.shade300,
                      width: 2,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      '${date.day}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: isToday ? Colors.white : Colors.grey[700],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _getWeekdayName(date.weekday),
                  style: TextStyle(
                    fontSize: 12,
                    color: isToday
                        ? const Color(0xFF8B5CF6)
                        : Colors.grey[600],
                    fontWeight: isToday ? FontWeight.w600 : FontWeight.w500,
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
            _buildProgressIndicator(),
            const SizedBox(height: 24),
            _buildSpineVisualization(),
            const SizedBox(height: 24),
            _buildPostureStatus(),
            const SizedBox(height: 20),
            _buildLiveMonitoringBadge(),
            const SizedBox(height: 20),
            _buildControlButtons(),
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
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF10B981).withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFF10B981).withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  return Container(
                    width: 8,
                    height: 8,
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
              const SizedBox(width: 8),
              const Text(
                'Connected',
                style: TextStyle(
                  fontSize: 12,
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
          // Background glow effect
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
          // Spine visualization
          Center(
            child: CustomPaint(
              size: const Size(200, 280),
              painter: SpinePainter(
                angle: currentAngle,
                color: Colors.white,
              ),
            ),
          ),
          // Angle indicator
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
    return Container(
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
    );
  }

  Widget _buildControlButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildControlButton(
          icon: Icons.settings_outlined,
          color: const Color(0xFF8B5CF6),
          onTap: () {},
        ),
        _buildControlButton(
          icon: Icons.vibration,
          color: const Color(0xFF8B5CF6),
          size: 48,
          onTap: () {},
        ),
        _buildControlButton(
          icon: Icons.timer_outlined,
          label: '15',
          color: const Color(0xFF8B5CF6),
          onTap: () {},
        ),
      ],
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required Color color,
    String? label,
    double size = 40,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(icon, color: color, size: size * 0.5),
            if (label != null)
              Positioned(
                bottom: size * 0.15,
                right: size * 0.15,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontSize: 8,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ==================== ESP32 DATA PANEL ====================
  Widget _buildESP32DataPanel() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'ESP32 Data',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.grey.shade900,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Packet #$packetId',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildDataCard('Temperature', '${temperature.toStringAsFixed(1)}°C'),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildDataCard('Angle', '${currentAngle.toStringAsFixed(1)}°'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildDataCard('Posture', postureStatus),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildDataCard('Device ID', deviceId, small: true),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataCard(String label, String value, {bool small = false}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF6B7280),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: small ? 12 : 18,
              fontWeight: FontWeight.w700,
              color: Colors.grey.shade900,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // ==================== AI COACH CARD ====================
  Widget _buildAICoachCard() {
    return GestureDetector(
      onTap: () {
        // Navigate to coach
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF8B5CF6),
                      Color(0xFFA78BFA),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(
                  child: Text(
                    '🤖',
                    style: TextStyle(fontSize: 24),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AI Posture Coach',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.grey.shade900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Get personalized advice',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: Color(0xFF9CA3AF),
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==================== HELPER METHODS ====================
  String _todayDate() {
    final now = DateTime.now();
    return '${_weekday(now.weekday)}, ${now.day}/${now.month}/${now.year}';
  }

  String _weekday(int day) {
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday'
    ];
    return days[day - 1];
  }

  String _getWeekdayName(int weekday) {
    const days = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    return days[weekday % 7];
  }
}

// ==================== CUSTOM SPINE PAINTER ====================
class SpinePainter extends CustomPainter {
  final double angle;
  final Color color;

  SpinePainter({required this.angle, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final glowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);

    final centerX = size.width / 2;
    final topY = 20.0;
    final bottomY = size.height - 20;

    // Calculate curvature based on angle
    final curvature = (angle / 30) * 40; // Max curvature at 30 degrees

    // Head (circle)
    final headRadius = 20.0;
    final headCenter = Offset(centerX, topY + headRadius);
    
    // Draw head outline (transparent with glow)
    glowPaint.color = color.withOpacity(0.3);
    canvas.drawCircle(headCenter, headRadius, glowPaint);
    
    paint.color = color.withOpacity(0.5);
    paint.strokeWidth = 2;
    canvas.drawCircle(headCenter, headRadius, paint);

    // Neck start
    final neckStart = Offset(centerX, topY + headRadius * 2);
    
    // Spine curve path
    final path = Path();
    path.moveTo(neckStart.dx, neckStart.dy);

    // Cervical spine (7 vertebrae) - slight forward curve
    final cervicalLength = 40.0;
    final cervicalEnd = neckStart.dy + cervicalLength;
    
    for (int i = 0; i < 7; i++) {
      final t = i / 6;
      final y = neckStart.dy + (cervicalLength * t);
      final x = centerX + (math.sin(t * math.pi) * (curvature * 0.3));
      
      if (i == 0) {
        path.lineTo(x, y);
      } else {
        path.lineTo(x, y);
      }
      
      // Draw vertebrae
      _drawVertebra(canvas, Offset(x, y), color, 6 - i * 0.3);
    }

    // Thoracic spine (12 vertebrae) - backward curve
    final thoracicLength = 80.0;
    final thoracicStart = cervicalEnd;
    final thoracicEnd = thoracicStart + thoracicLength;
    
    for (int i = 0; i < 12; i++) {
      final t = i / 11;
      final y = thoracicStart + (thoracicLength * t);
      final x = centerX + (curvature * math.sin((t + 0.3) * math.pi * 1.2));
      
      path.lineTo(x, y);
      _drawVertebra(canvas, Offset(x, y), color, 8 - i * 0.2);
    }

    // Lumbar spine (5 vertebrae) - forward curve
    final lumbarLength = 50.0;
    final lumbarStart = thoracicEnd;
    final lumbarEnd = lumbarStart + lumbarLength;
    
    for (int i = 0; i < 5; i++) {
      final t = i / 4;
      final y = lumbarStart + (lumbarLength * t);
      final x = centerX + (curvature * 0.7 * math.sin((t + 1.5) * math.pi * 0.8));
      
      path.lineTo(x, y);
      _drawVertebra(canvas, Offset(x, y), color, 9 - i * 0.3);
    }

    // Sacrum and coccyx
    final sacralLength = 30.0;
    path.lineTo(centerX, lumbarEnd + sacralLength);

    // Draw spine path with glow
    glowPaint.strokeWidth = 6;
    canvas.drawPath(path, glowPaint);
    
    paint.strokeWidth = 3;
    paint.color = color;
    canvas.drawPath(path, paint);

    // Draw shoulders (simplified)
    final shoulderY = neckStart.dy + 20;
    final shoulderWidth = 50.0;
    
    paint.strokeWidth = 2;
    paint.color = color.withOpacity(0.4);
    canvas.drawLine(
      Offset(centerX - shoulderWidth, shoulderY),
      Offset(centerX + shoulderWidth, shoulderY),
      paint,
    );

    // Draw ribs (simplified - few ribs on each side)
    for (int i = 0; i < 8; i++) {
      final ribY = thoracicStart + (i * 10.0);
      final ribWidth = 25.0 - (i * 2);
      final ribCurve = 15.0;
      
      paint.color = color.withOpacity(0.3);
      paint.strokeWidth = 1.5;
      
      // Left rib
      final leftRibPath = Path();
      leftRibPath.moveTo(centerX + curvature * 0.5, ribY);
      leftRibPath.quadraticBezierTo(
        centerX - ribWidth, ribY - ribCurve,
        centerX - ribWidth - 5, ribY,
      );
      canvas.drawPath(leftRibPath, paint);
      
      // Right rib
      final rightRibPath = Path();
      rightRibPath.moveTo(centerX + curvature * 0.5, ribY);
      rightRibPath.quadraticBezierTo(
        centerX + ribWidth + curvature, ribY - ribCurve,
        centerX + ribWidth + curvature + 5, ribY,
      );
      canvas.drawPath(rightRibPath, paint);
    }

    // Draw pelvis (simplified)
    final pelvisY = lumbarEnd + 10;
    final pelvisWidth = 40.0;
    
    paint.strokeWidth = 3;
    paint.color = color.withOpacity(0.5);
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(centerX, pelvisY),
        width: pelvisWidth * 2,
        height: 40,
      ),
      math.pi,
      math.pi,
      false,
      paint,
    );
  }

  void _drawVertebra(Canvas canvas, Offset center, Color color, double size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    
    final glowPaint = Paint()
      ..color = color.withOpacity(0.4)
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

    // Draw glow
    canvas.drawCircle(center, size, glowPaint);
    
    // Draw vertebra
    canvas.drawCircle(center, size * 0.6, paint);
    
    // Draw process (small protrusion)
    paint.color = color.withOpacity(0.8);
    canvas.drawCircle(Offset(center.dx, center.dy), size * 0.3, paint);
  }

  @override
  bool shouldRepaint(SpinePainter oldDelegate) {
    return oldDelegate.angle != angle || oldDelegate.color != color;
  }
}