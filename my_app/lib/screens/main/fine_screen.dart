// lib/screens/fine_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import '../../services/posture_service.dart';

class FineScreen extends StatefulWidget {
  const FineScreen({super.key});

  @override
  State<FineScreen> createState() => _FineScreenState();
}

class _FineScreenState extends State<FineScreen> {
  final PostureService _postureService = PostureService();

  Map<String, dynamic>? _latestPosture;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Fetch immediately
    _fetchLatestPosture();
    // Then schedule every 2 seconds
    _timer = Timer.periodic(const Duration(seconds: 2), (timer) {
      _fetchLatestPosture();
    });
  }

  @override
  void dispose() {
    _timer?.cancel(); // Cancel the timer when leaving the screen
    super.dispose();
  }

  Future<void> _fetchLatestPosture() async {
    final data = await _postureService.getLatestPosture();
    if (data != null) {
      setState(() {
        _latestPosture = data;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final angle = _latestPosture?['angle'] ?? 0;
    final posture = _latestPosture?['posture'] ?? '-';
    final createdAt = _latestPosture?['createdAt'] != null
        ? DateTime.parse(_latestPosture!['createdAt']).toLocal()
        : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Posture Monitor'),
      ),
      body: Center(
        child: _latestPosture == null
            ? const CircularProgressIndicator()
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Angle: $angle°',
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Posture: $posture',
                    style: const TextStyle(fontSize: 22),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Time: ${createdAt != null ? createdAt.toString() : '-'}',
                    style: const TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
      ),
    );
  }
}
