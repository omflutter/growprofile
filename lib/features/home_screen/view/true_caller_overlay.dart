// lib/true_caller_overlay.dart
import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class TrueCallerOverlay extends StatefulWidget {
  const TrueCallerOverlay({Key? key}) : super(key: key);

  @override
  State<TrueCallerOverlay> createState() => _TrueCallerOverlayState();
}

class _TrueCallerOverlayState extends State<TrueCallerOverlay> {
  int _remainingSeconds = 60;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer(); // Timer starts when the overlay is displayed
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // Function to start the countdown timer
  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() {
          _remainingSeconds--;
        });
      } else {
        timer.cancel();
        _timerDone();
      }
    });
  }

  // Function called when timer completes
  void _timerDone() {
    log("Timer done. Closing overlay and bringing app to foreground.");
    // Close the overlay


    // Bring the app to foreground
    _bringAppToForeground();
  }

  // Function to bring the app back to foreground using platform channel
  Future<void> _bringAppToForeground() async {
    const MethodChannel _platform =
    MethodChannel('com.example.justatestproject/relaunch');
    try {
      await _platform.invokeMethod('relaunchApp');
      log("App relaunch invoked from overlay.");
    } on PlatformException catch (e) {
      log("Failed to relaunch app from overlay: ${e.message}");
    }
  }

  @override
  Widget build(BuildContext context) {
    // Overlay UI: "5 Points" on the left and timer on the right
    return Material(
      color: Colors.transparent,
      child: Align(
        alignment: Alignment.bottomCenter, // Align overlay at the bottom
        child: Container(
          margin: const EdgeInsets.all(16.0),
          padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 24.0),
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.95),
            borderRadius: BorderRadius.circular(16.0),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 10.0,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Points on the left
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    "5 Points",
                    style: TextStyle(
                        fontSize: 24.0,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87),
                  ),
                  SizedBox(height: 8.0),
                  // Additional points or details can be added here
                ],
              ),
              // Timer on the right
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    "Time Remaining:",
                    style: TextStyle(
                        fontSize: 18.0,
                        fontWeight: FontWeight.w500,
                        color: Colors.black54),
                  ),
                  Text(
                    "$_remainingSeconds",
                    style: const TextStyle(
                        fontSize: 24.0,
                        fontWeight: FontWeight.bold,
                        color: Colors.redAccent),
                  ),
                ],
              ),
              // Close button
              IconButton(
                onPressed: () async {
                  log("Overlay manually closed.");
                },
                icon: const Icon(
                  Icons.close,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
