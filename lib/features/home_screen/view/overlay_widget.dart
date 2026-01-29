// lib/overlay_widget.dart

import 'dart:async';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OverlayWidget extends StatefulWidget {
  const OverlayWidget({Key? key}) : super(key: key);

  @override
  State<OverlayWidget> createState() => _OverlayWidgetState();
}

class _OverlayWidgetState extends State<OverlayWidget> {
  Timer? _timer;
  int _start = 20; // Fixed watch time of 20 seconds

  String serviceName = '';

  @override
  void initState() {
    super.initState();
    _initializeOverlay();
  }

  Future<void> _initializeOverlay() async {
    await _getServiceName();
    _startTimer();
  }

  Future<void> _getServiceName() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? storedServiceName = prefs.getString('overlay_service_name');
      setState(() {
        serviceName = storedServiceName ?? '';
      });
      log("Service Name in Overlay: $serviceName");

      // Optionally, clear the service name after fetching
      await prefs.remove('overlay_service_name');
    } catch (e) {
      log("Error fetching service name: $e");
    }
  }

  void _startTimer() {
    _start = 20; // Reset the timer to 20 seconds
    const oneSec = Duration(seconds: 1);
    _timer = Timer.periodic(oneSec, (Timer timer) {
      if (_start == 0) {
        timer.cancel();
        // Close the overlay after timer ends
      } else {
        setState(() {
          _start--;
        });
      }
    });
  }

  String _getActionMessage(String serviceName) {
    if (serviceName.contains('Views')) {
      return 'Please watch the video for 20 seconds';
    } else if (serviceName.contains('Subscribers') ||
        serviceName.contains('Followers')) {
      return 'Please subscribe to the channel';
    } else if (serviceName.contains('Likes')) {
      return 'Please like the video';
    } else {
      return 'Please perform the required action';
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String actionMessage = _getActionMessage(serviceName);

    return Material(
      type: MaterialType.transparency,
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(16),
          margin: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.black87,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                serviceName, // Display the service name
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                actionMessage,
                style:
                const TextStyle(color: Colors.white, fontSize: 18),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                'Time remaining: $_start seconds',
                style:
                const TextStyle(color: Colors.white, fontSize: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
