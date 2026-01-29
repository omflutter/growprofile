// lib/video_screen.dart

import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:growprofile/features/home_screen/view/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

// Make sure to import your coinsProvider from your Riverpod setup
// import 'package:your_app/providers/coins_provider.dart';

class AdsScreen extends ConsumerStatefulWidget {
  const AdsScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<AdsScreen> createState() => _AdsScreenState();
}

class _AdsScreenState extends ConsumerState<AdsScreen> {
  VideoPlayerController? _controller;
  bool _showCloseButton = false;
  bool _showOverlay = false;
  Timer? _closeButtonTimer;
  Timer? _watchAdTimer;
  Ad? _currentAd;
  bool _apiCalled = false;
  String? _rewardCoins; // Real reward coins from the API or fallback

  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 3));
    _fetchAndPlayAd();
  }

  Future<void> _fetchAndPlayAd() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = prefs.getString('auth_token_v2');
    try {
      // Fetch ads from the API
      final response = await http.get(
        Uri.parse('http://72.61.229.6/bot/index.php/get-ads'),
        headers: {
          'auth-token': authToken ?? '',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        List<dynamic> adsList = data['details'];

        if (adsList.isNotEmpty) {
          // Select one ad randomly
          final random = Random();
          final selectedAdData = adsList[random.nextInt(adsList.length)];
          final ad = Ad.fromJson(selectedAdData);

          setState(() {
            _currentAd = ad;
            _apiCalled = false; // Reset flag each time a new ad is loaded
            _rewardCoins = null;
          });

          // Initialize VideoPlayerController with the ad's video URL
          _controller = VideoPlayerController.network(ad.file)
            ..initialize().then((_) {
              setState(() {});
              _controller!.play();
              _startTimers();
            });

          // Listen for video end
          _controller!.addListener(_videoListener);
        } else {
          _showError('No ads available.');
        }
      } else {
        _showError('Failed to load ads. Status code: ${response.statusCode}');
      }
    } catch (e) {
      _showError('An error occurred while fetching ads.');
      print(e);
    }
  }

  void _videoListener() {
    if (_controller == null) return;
    if (_controller!.value.position >= _controller!.value.duration) {
      // Video has ended
      _onAdComplete();
    }
  }

  void _startTimers() {
    // Timer to show the close button after 5 seconds
    _closeButtonTimer = Timer(const Duration(seconds: 5), () {
      setState(() {
        _showCloseButton = true;
      });
    });

    // Timer to auto-complete ad watch after 10 seconds
    _watchAdTimer = Timer(const Duration(seconds: 10), () {
      _onAdComplete();
    });
  }

  Future<void> _onAdComplete() async {
    if (_apiCalled || _currentAd == null) return;

    _apiCalled = true;
    _closeButtonTimer?.cancel();
    _watchAdTimer?.cancel();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = prefs.getString('auth_token_v2');

    // Call the watch-ads API
    try {
      final response = await http.post(
        Uri.parse('http://72.61.229.6/bot/index.php/watch-ads'),
        headers: {
          'auth-token': authToken ?? '',
        },
        body: {'ad_id': _currentAd!.id},
      );

      if (response.statusCode == 200) {
        final resData = json.decode(response.body);
        if (resData["status"] == "1") {
          // Use the API returned reward or fallback to the ad's watch_credit
          _rewardCoins =
              resData["data"]?["reward_coins"] ?? _currentAd!.watchCredit;
          ref.refresh(coinsProvider);
          print('Ad watch recorded successfully. Reward: $_rewardCoins');
        } else {
          print('API error: ${response.body}');
          _rewardCoins = _currentAd!.watchCredit;
        }
      } else {
        print('Failed to record ad watch. Status code: ${response.statusCode}');
        _rewardCoins = _currentAd!.watchCredit;
      }
    } catch (e) {
      print('An error occurred while recording ad watch.');
      print(e);
      _rewardCoins = _currentAd!.watchCredit;
    }

    // Show the overlay dialog with the reward details and play confetti
    if (mounted) {
      setState(() {
        _showOverlay = true;
      });
      _confettiController.play();
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }

  void _onVideoTap() async {
    if (_currentAd == null) return;
    final url = _currentAd!.url;
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not launch the ad URL.')),
        );
      }
    }
  }

  void _onCloseButtonPressed() {
    if (_apiCalled || _currentAd == null) {
      Navigator.pop(context);
      return;
    }
    _onAdComplete();
  }

  void _onGoToLinkPressed() async {
    if (_currentAd == null) return;
    final url = _currentAd!.url;
    if (await canLaunch(url)) {
      await launch(url);
      // Optionally, you can load a new ad after navigating to the link.
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not launch the ad URL.')),
        );
      }
    }
  }

  @override
  void dispose() {
    _closeButtonTimer?.cancel();
    _watchAdTimer?.cancel();
    _controller?.removeListener(_videoListener);
    _controller?.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Prevent back navigation with the system back button
      body: WillPopScope(
        onWillPop: () async => false,
        child: Stack(
          children: [
            // Background video
            Center(
              child: _currentAd == null
                  ? const CircularProgressIndicator()
                  : GestureDetector(
                      onTap: _onVideoTap,
                      child: _controller != null &&
                              _controller!.value.isInitialized
                          ? AspectRatio(
                              aspectRatio: _controller!.value.aspectRatio,
                              child: VideoPlayer(_controller!),
                            )
                          : const CircularProgressIndicator(),
                    ),
            ),
            // Close button (after 5 seconds)
            if (_showCloseButton)
              Positioned(
                top: MediaQuery.of(context).padding.top + 10,
                right: 10,
                child: GestureDetector(
                  onTap: _onCloseButtonPressed,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black45,
                      shape: BoxShape.circle,
                    ),
                    padding: const EdgeInsets.all(8),
                    child: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                ),
              ),
            // Overlay dialog (after ad completion)
            if (_showOverlay)
              Positioned.fill(
                child: Container(
                  color: Colors.black54,
                  child: Stack(
                    children: [
                      // Overlay close button
                      Positioned(
                        top: MediaQuery.of(context).padding.top + 10,
                        right: 10,
                        child: GestureDetector(
                          onTap: () {
                            Navigator.pop(context);
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.black45,
                              shape: BoxShape.circle,
                            ),
                            padding: const EdgeInsets.all(8),
                            child: const Icon(
                              Icons.close,
                              color: Colors.white,
                              size: 30,
                            ),
                          ),
                        ),
                      ),
                      // Centered Success Dialog with confetti
                      Center(
                        child: Container(
                          width: double.infinity,
                          margin: const EdgeInsets.symmetric(horizontal: 30),
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 10,
                                offset: Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Confetti and Success Icon
                              Stack(
                                alignment: Alignment.center,
                                children: [
                                  ConfettiWidget(
                                    confettiController: _confettiController,
                                    blastDirectionality:
                                        BlastDirectionality.explosive,
                                    shouldLoop: false,
                                    numberOfParticles: 30,
                                    maxBlastForce: 20,
                                    minBlastForce: 5,
                                    emissionFrequency: 0.05,
                                    colors: const [
                                      Colors.green,
                                      Colors.blue,
                                      Colors.purple,
                                      Colors.orange
                                    ],
                                  ),
                                  const Icon(Icons.check_circle_outline,
                                      color: Colors.green, size: 60),
                                ],
                              ),
                              const SizedBox(height: 20),
                              const Text(
                                'Congratulations!',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'You have earned ${_rewardCoins ?? "0"} coins!',
                                style: const TextStyle(fontSize: 18),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 20),
                              ElevatedButton(
                                onPressed: _onGoToLinkPressed,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 30, vertical: 15),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: const Text(
                                  'Go to the link',
                                  style: TextStyle(fontSize: 16),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
      backgroundColor: Colors.black,
    );
  }
}

class Ad {
  final String id;
  final String file;
  final String url;
  final String thumbnail;
  final String title;
  final String watchCredit; // Amount of credit given

  Ad({
    required this.id,
    required this.file,
    required this.url,
    required this.thumbnail,
    required this.title,
    required this.watchCredit,
  });

  factory Ad.fromJson(Map<String, dynamic> json) {
    return Ad(
      id: json['id'].toString(),
      file: json['file'] as String,
      url: json['url'] as String,
      thumbnail: json['thumbnail'] as String,
      title: json['title'] as String,
      watchCredit: json['watch_credit'].toString(),
    );
  }
}
