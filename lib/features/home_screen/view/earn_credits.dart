// lib/earn_credits_screen.dart

import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:growprofile/features/home_screen/view/overlay_functions.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:confetti/confetti.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'home_screen.dart';

// Assume coinsProvider is defined in your Riverpod setup
// import 'package:your_app/providers/coins_provider.dart';

class EarnCreditsScreen extends ConsumerStatefulWidget {
  const EarnCreditsScreen({super.key});

  @override
  ConsumerState<EarnCreditsScreen> createState() => _EarnCreditsScreenState();
}

class _EarnCreditsScreenState extends ConsumerState<EarnCreditsScreen>
    with WidgetsBindingObserver {
  List<PendingRequest> _pendingRequests = [];
  int _currentIndex = 0;
  bool _isLoading = false;
  String? _errorMessage;

  // Selected option: "watch", "subscribe", or "like"
  String? _selectedOption;

  // Variable to track if coins were earned
  bool _coinsEarned = false;

  // Flag to indicate no more videos are available
  bool _noMoreVideos = false;

  // Variables to track current action
  PendingRequest? _currentActionRequest;
  DateTime? _actionStartTime;
  bool _isWatchNowAction = false;
  int _requiredWatchTime = 20; // Will be set based on selected option

  // Loader for API calls (for complete action)
  bool _showLoader = false;

  // Confetti controller for congratulatory effect
  late ConfettiController _confettiController;

  // Flag to indicate that the next video has already been preloaded
  bool _nextItemPreloaded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 3));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _confettiController.dispose();
    super.dispose();
  }

  // Custom getter to return a message based on the selected option.
  String get noMoreMessage {
    switch (_selectedOption) {
      case "watch":
        return "No more videos to watch, please try again.";
      case "like":
        return "No more videos to like, please try again.";
      case "subscribe":
        return "No more channels to subscribe, please try again.";
      default:
        return "No more pending requests.";
    }
  }

  // When app resumes, check if the action was completed for the required time.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state == AppLifecycleState.resumed && _currentActionRequest != null) {
      final currentRequest = _currentActionRequest!;
      final elapsed =
          DateTime.now().difference(_actionStartTime ?? DateTime.now());
      if (elapsed.inSeconds < _requiredWatchTime) {
        if (_selectedOption == "subscribe") {
          _showFailureDialog("You have not subscribed to the channel.");
        } else if (_selectedOption == "like") {
          _showFailureDialog("You have not liked the video.");
        } else {
          _showFailureDialog(
              "You watched the video for ${elapsed.inSeconds} seconds.\nYou need to watch for $_requiredWatchTime seconds to earn coins.");
        }
      } else {
        String? reward = await _completeAction(currentRequest);
        if (reward != null) {
          ref.refresh(coinsProvider);
          // For subscribe and like, preload the next video before showing the dialog.
          if (_selectedOption == "subscribe" || _selectedOption == "like") {
            _showNextItem();
            _nextItemPreloaded = true;
          }
          _showSuccessDialog(
              "Congratulations!\nYou have earned $reward Coins.");
        } else {
          _showFailureDialog(
              "Failed to complete the action.\nPlease try again.");
        }
      }
      // Reset action tracking variables
      _currentActionRequest = null;
      _actionStartTime = null;
      _isWatchNowAction = false;
    }
  }

  // Call the /complete-action endpoint.
  Future<String?> _completeAction(PendingRequest request) async {
    try {
      if (request.requestId.isEmpty) {
        log("Request ID is empty. Cannot complete action.");
        return null;
      }
      int requestIdInt = int.parse(request.requestId);
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String authToken = prefs.getString('auth_token_v2') ?? '';
      String url = 'http://72.61.229.6/bot/index.php/complete-action';
      Dio dio = Dio();
      dio.options.headers = {
        'auth-token': authToken,
      };
      FormData formData = FormData.fromMap({'request_id': requestIdInt});
      setState(() {
        _showLoader = true;
      });
      var response = await dio.post(url, data: formData);
      if (response.statusCode == 200 && response.data['status'] == '1') {
        String reward =
            response.data['data']?['reward_coins'] ?? request.rewardCoins;
        log("Complete action successful for request_id: $requestIdInt, reward: $reward");
        return reward;
      } else {
        log("Failed to complete action for request_id: $requestIdInt, response: ${response.data}");
        return null;
      }
    } catch (e) {
      log("Error completing action: ${e.toString()}");
      return null;
    } finally {
      setState(() {
        _showLoader = false;
      });
    }
  }

  // Fetch pending requests based on the selected option.
  Future<void> _fetchPendingRequests() async {
    try {
      setState(() {
        _isLoading = true;
        // Reset the flag when fetching new data.
        _noMoreVideos = false;
      });
      SharedPreferences authPrefs = await SharedPreferences.getInstance();
      String authToken = authPrefs.getString('auth_token_v2') ?? '';
      var headers = {
        'auth-token': authToken,
        'Content-Type': 'application/json',
      };
      Dio dio = Dio();
      dio.options.headers = headers;
      String url = '';
      if (_selectedOption == "watch") {
        url = 'http://72.61.229.6/bot/index.php/fetch-all-pending-requests';
      } else if (_selectedOption == "like") {
        url =
            'http://72.61.229.6/bot/index.php/fetch-all-pending-requests-likes';
      } else if (_selectedOption == "subscribe") {
        url =
            'http://72.61.229.6/bot/index.php/fetch-all-pending-requests-subscribe';
      }
      var response = await dio.get(url);
      if (response.statusCode == 200) {
        var data = response.data;
        if (data['status'] == '1') {
          List<dynamic> dataList = data['data'];
          List<PendingRequest> requests =
              dataList.map((item) => PendingRequest.fromJson(item)).toList();
          setState(() {
            _pendingRequests = requests;
            _isLoading = false;
            _currentIndex = 0; // reset index when fetching new data
          });
        } else {
          setState(() {
            _isLoading = false;
            _errorMessage = data['message'] ?? 'An error occurred';
          });
        }
      } else {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Failed to fetch data';
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Error: ${e.toString()}';
      });
    }
  }

  // Determine the thumbnail URL.
  // For subscribe, use Google's favicon service.
  // If a valid URL cannot be generated, return an empty string so that the errorBuilder triggers the local asset fallback.
  String _getThumbnailUrl(PendingRequest request) {
    if (request.thumbnail.isNotEmpty) {
      return request.thumbnail;
    }
    String link = request.link;
    if (_selectedOption == "subscribe") {
      if (request.target.isNotEmpty) {
        return "https://www.google.com/s2/favicons?sz=64&domain_url=${Uri.encodeComponent(request.target)}";
      } else {
        return "";
      }
    }
    // YouTube handling
    if (link.contains('youtube.com') || link.contains('youtu.be')) {
      Uri uri = Uri.parse(link);
      String? videoId = uri.queryParameters['v'];
      if (videoId == null || videoId.isEmpty) {
        if (uri.host.contains("youtu.be") && uri.pathSegments.isNotEmpty) {
          videoId = uri.pathSegments.first;
        } else if (uri.pathSegments.isNotEmpty) {
          videoId = uri.pathSegments.last;
        }
      }
      return (videoId != null && videoId.isNotEmpty)
          ? 'https://img.youtube.com/vi/$videoId/0.jpg'
          : "";
    }
    // Instagram handling
    else if (link.contains('instagram.com') || link.contains('ig.me')) {
      Uri uri = Uri.parse(link);
      List<String> segments = uri.pathSegments;
      // Typically Instagram post URLs are in the form /p/POST_ID/
      int pIndex = segments.indexOf('p');
      if (pIndex != -1 && segments.length > pIndex + 1) {
        String postId = segments[pIndex + 1];
        return 'https://instagram.com/p/$postId/media/?size=l';
      }
      return "";
    }
    // Facebook handling (including fb.watch URLs)
    else if (link.contains('facebook.com') || link.contains('fb.watch')) {
      Uri uri = Uri.parse(link);
      // First, try to get a video ID from the 'v' query parameter
      String? videoId = uri.queryParameters['v'];
      if (videoId != null && videoId.isNotEmpty) {
        return 'https://graph.facebook.com/$videoId/picture';
      }
      // Next, look for /videos/ in the path (common in facebook.com URLs)
      List<String> segments = uri.pathSegments;
      int videoIndex = segments.indexOf('videos');
      if (videoIndex != -1 && segments.length > videoIndex + 1) {
        videoId = segments[videoIndex + 1];
        return (videoId.isNotEmpty)
            ? 'https://graph.facebook.com/$videoId/picture'
            : "";
      }
      // Lastly, handle fb.watch URLs by using the first path segment as the video ID
      if (uri.host.contains('fb.watch') && uri.pathSegments.isNotEmpty) {
        videoId = uri.pathSegments.first;
        return (videoId.isNotEmpty)
            ? 'https://graph.facebook.com/$videoId/picture'
            : "";
      }
      return "";
    }
    // If none of the above, return an empty string to trigger the local asset fallback.
    else {
      return "";
    }
  }

  // Allow the user to change the earning option.
  void _changeOption() {
    setState(() {
      _selectedOption = null;
      _pendingRequests = [];
      _errorMessage = null;
      _noMoreVideos = false;
    });
  }

  // Show the next video if available.
  void _showNextItem() {
    setState(() {
      // If there's only one video, do nothing.
      if (_pendingRequests.length == 1) {
        return;
      }
      if (_currentIndex < _pendingRequests.length - 1) {
        _currentIndex++;
      } else {
        _noMoreVideos = true;
      }
    });
  }

  // Adjust timer values based on the selected option and open the service link.
  Future<void> _performAction() async {
    if (_pendingRequests.isEmpty || _noMoreVideos) return;
    PendingRequest currentRequest = _pendingRequests[_currentIndex];
    _currentActionRequest = currentRequest;
    String link = currentRequest.link;
    if (_selectedOption == "watch") {
      _requiredWatchTime = 20;
    } else if (_selectedOption == "like" || _selectedOption == "subscribe") {
      _requiredWatchTime = 12;
    } else {
      _requiredWatchTime = 20;
    }
    _isWatchNowAction = true;
    _actionStartTime = DateTime.now();

    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('overlay_service_name', currentRequest.serviceName);

    await showOverlayAndOpenServiceLink(
        link, currentRequest.serviceName, context);
  }

  // Return the correct action button text based on selected option.
  String _getButtonText() {
    if (_selectedOption == "watch")
      return 'Watch Now';
    else if (_selectedOption == "subscribe")
      return 'Subscribe';
    else if (_selectedOption == "like")
      return 'Like Now';
    else
      return 'Watch Now';
  }

  // Show a success dialog with confetti.
  void _showSuccessDialog(String message) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    ConfettiWidget(
                      confettiController: _confettiController,
                      blastDirectionality: BlastDirectionality.explosive,
                      shouldLoop: false,
                      numberOfParticles: 20,
                      maxBlastForce: 10,
                      minBlastForce: 5,
                      emissionFrequency: 0.05,
                      colors: const [
                        Colors.green,
                        Colors.blue,
                        Colors.pink,
                        Colors.orange,
                        Colors.purple
                      ],
                    ),
                    const Icon(Icons.check_circle,
                        color: Colors.green, size: 60),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  "Congratulations!",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    // For watch, call _showNextItem here if next item wasn’t preloaded already.
                    if (!_nextItemPreloaded) {
                      _showNextItem();
                    }
                    setState(() {
                      _coinsEarned = true;
                      _nextItemPreloaded = false; // reset flag
                    });
                  },
                  child: const Text("OK"),
                ),
              ],
            ),
          ),
        );
      },
    );
    _confettiController.play();
  }

  // Show a failure dialog.
  void _showFailureDialog(String message) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error, color: Colors.red, size: 60),
                const SizedBox(height: 10),
                const Text(
                  "Action Failed",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: const Text("OK"),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Build an attractive option selection screen.
  Widget _buildOptionSelection() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Earn Credits'),
        backgroundColor: Colors.grey,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
        child: ListView(
          children: [
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              margin: EdgeInsets.symmetric(vertical: 1.h),
              child: ListTile(
                leading: const Icon(Icons.play_circle_fill,
                    size: 40, color: Colors.blueAccent),
                title: const Text("Earn Coins by Watching Videos",
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                subtitle:
                    const Text("Watch a video for 20 seconds and earn coins."),
                trailing: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8))),
                  onPressed: () {
                    setState(() {
                      _selectedOption = "watch";
                    });
                    _fetchPendingRequests();
                  },
                  child: Text(
                    "Select",
                    style: TextStyle(
                      color: _coinsEarned ? Colors.white : Colors.black,
                    ),
                  ),
                ),
              ),
            ),
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              margin: EdgeInsets.symmetric(vertical: 1.h),
              child: ListTile(
                leading: const Icon(Icons.subscriptions,
                    size: 40, color: Colors.green),
                title: const Text("Earn Coins by Subscribing to Channels",
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                subtitle: const Text("Subscribe to a channel and earn coins."),
                trailing: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8))),
                  onPressed: () {
                    setState(() {
                      _selectedOption = "subscribe";
                    });
                    _fetchPendingRequests();
                  },
                  child: Text(
                    "Select",
                    style: TextStyle(
                      color: _coinsEarned ? Colors.white : Colors.black,
                    ),
                  ),
                ),
              ),
            ),
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              margin: EdgeInsets.symmetric(vertical: 1.h),
              child: ListTile(
                leading: const Icon(Icons.thumb_up,
                    size: 40, color: Colors.redAccent),
                title: const Text("Earn Coins by Liking Videos",
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                subtitle: const Text("Like a video and earn coins."),
                trailing: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8))),
                  onPressed: () {
                    setState(() {
                      _selectedOption = "like";
                    });
                    _fetchPendingRequests();
                  },
                  child: Text(
                    "Select",
                    style: TextStyle(
                      color: _coinsEarned ? Colors.white : Colors.black,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (_selectedOption != null) {
          _changeOption();
          return false;
        }
        return true;
      },
      child: _selectedOption == null
          ? _buildOptionSelection()
          : ModalProgressHUD(
              inAsyncCall: _showLoader,
              child: _isLoading
                  ? Scaffold(
                      appBar: AppBar(
                        title: const Text('Earn Credits'),
                        backgroundColor: Colors.grey,
                      ),
                      body: const Center(child: CircularProgressIndicator()),
                    )
                  : _errorMessage != null
                      ? Scaffold(
                          appBar: AppBar(
                            title: const Text('Earn Credits'),
                            backgroundColor: Colors.grey,
                            actions: [
                              IconButton(
                                onPressed: _changeOption,
                                icon: const Icon(Icons.change_circle),
                                tooltip: "Change Option",
                              )
                            ],
                          ),
                          body: Center(
                            child: Text(
                              _errorMessage!,
                              style: const TextStyle(
                                  color: Colors.red, fontSize: 16),
                            ),
                          ),
                        )
                      : _pendingRequests.isEmpty
                          ? Scaffold(
                              appBar: AppBar(
                                title: const Text('Earn Credits'),
                                backgroundColor: Colors.grey,
                                actions: [
                                  IconButton(
                                    onPressed: _changeOption,
                                    icon: const Icon(Icons.change_circle),
                                    tooltip: "Change Option",
                                  )
                                ],
                              ),
                              body: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Text(
                                        'No pending requests available.'),
                                    const SizedBox(height: 20),
                                    ElevatedButton(
                                      onPressed: _fetchPendingRequests,
                                      child: const Text('Reload'),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : Scaffold(
                              appBar: AppBar(
                                title: const Text('Earn Credits'),
                                backgroundColor: Colors.grey,
                                actions: [
                                  IconButton(
                                    onPressed: _changeOption,
                                    icon: const Icon(Icons.change_circle),
                                    tooltip: "Change Option",
                                  )
                                ],
                              ),
                              body: Padding(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 4.w, vertical: 2.h),
                                child: _noMoreVideos
                                    ? Center(
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              noMoreMessage,
                                              style: TextStyle(
                                                fontSize: 18.sp,
                                                color: Colors.black54,
                                                fontWeight: FontWeight.bold,
                                              ),
                                              textAlign: TextAlign.center,
                                            ),
                                            const SizedBox(height: 20),
                                            ElevatedButton(
                                              onPressed: _fetchPendingRequests,
                                              child: const Text('Reload'),
                                            ),
                                          ],
                                        ),
                                      )
                                    : Column(
                                        children: [
                                          // Display the video thumbnail.
                                          Stack(
                                            children: [
                                              Image.network(
                                                _getThumbnailUrl(
                                                    _pendingRequests[
                                                        _currentIndex]),
                                                height: 30.h,
                                                width: double.infinity,
                                                fit: BoxFit.cover,
                                                errorBuilder: (context, error,
                                                    stackTrace) {
                                                  final link = _pendingRequests[
                                                          _currentIndex]
                                                      .link
                                                      .toLowerCase();
                                                  String fallbackAsset = "";
                                                  if (link.contains(
                                                          'facebook') ||
                                                      link.contains(
                                                          'fb.watch')) {
                                                    fallbackAsset =
                                                        "images/facebook.png";
                                                  } else if (link.contains(
                                                          'instagram') ||
                                                      link.contains('ig.me')) {
                                                    fallbackAsset =
                                                        "images/instgram.png";
                                                  } else if (link.contains(
                                                          'youtube') ||
                                                      link.contains(
                                                          'youtu.be')) {
                                                    fallbackAsset =
                                                        "images/youtube.jpg.jpg";
                                                  } else {
                                                    fallbackAsset =
                                                        "images/logo.png";
                                                  }
                                                  return Image.asset(
                                                    fallbackAsset,
                                                    height: 30.h,
                                                    width: double.infinity,
                                                    fit: BoxFit.cover,
                                                    errorBuilder: (context,
                                                        error, stackTrace) {
                                                      return Image.asset(
                                                        "assets/images/logo.png",
                                                        height: 30.h,
                                                        width: double.infinity,
                                                        fit: BoxFit.cover,
                                                      );
                                                    },
                                                  );
                                                },
                                              ),
                                              Positioned(
                                                top: 2.h,
                                                left: 2.w,
                                                child: Container(
                                                  padding: EdgeInsets.symmetric(
                                                      horizontal: 4.w,
                                                      vertical: 1.h),
                                                  decoration: BoxDecoration(
                                                    color: Colors.black54,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            8),
                                                  ),
                                                  child: Text(
                                                    '+${_pendingRequests[_currentIndex].rewardCoins} Coins',
                                                    style: TextStyle(
                                                      fontSize: 16.sp,
                                                      color: Colors.white,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              if (_selectedOption == "watch")
                                                Positioned(
                                                  top: 2.h,
                                                  right: 2.w,
                                                  child: Container(
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                            horizontal: 4.w,
                                                            vertical: 1.h),
                                                    decoration: BoxDecoration(
                                                      color: Colors.black54,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              8),
                                                    ),
                                                    child: Row(
                                                      children: [
                                                        const Icon(Icons.timer,
                                                            color:
                                                                Colors.white),
                                                        SizedBox(width: 1.w),
                                                        Text(
                                                          '20S s',
                                                          style:
                                                              const TextStyle(
                                                            fontSize: 16,
                                                            color: Colors.white,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                            ],
                                          ),
                                          SizedBox(height: 4.h),
                                          // Buttons row for "See Others" and the action button.
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceEvenly,
                                            children: [
                                              FittedBox(
                                                fit: BoxFit.fitWidth,
                                                child: ElevatedButton(
                                                  style:
                                                      ElevatedButton.styleFrom(
                                                    backgroundColor:
                                                        Colors.redAccent,
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                            horizontal: 10.w,
                                                            vertical: 2.h),
                                                  ),
                                                  onPressed: _showNextItem,
                                                  child: Text(
                                                    'See Others',
                                                    style: TextStyle(
                                                        fontSize: 18.sp,
                                                        color: Colors.white),
                                                  ),
                                                ),
                                              ),
                                              ElevatedButton(
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: Colors.green,
                                                  padding: EdgeInsets.symmetric(
                                                      horizontal: 10.w,
                                                      vertical: 2.h),
                                                ),
                                                onPressed: _performAction,
                                                child: Text(
                                                  _getButtonText(),
                                                  style: TextStyle(
                                                      fontSize: 18.sp,
                                                      color: Colors.white),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                              ),
                            ),
            ),
    );
  }
}

class PendingRequest {
  final String requestId;
  final String userId;
  final String link;
  final String target;
  final String bufferedCount;
  final String remainingCount;
  final String serviceId;
  final String serviceName;
  final String rewardCoins;
  final String createdAt;
  final String thumbnail;

  PendingRequest({
    required this.requestId,
    required this.userId,
    required this.link,
    required this.target,
    required this.bufferedCount,
    required this.remainingCount,
    required this.serviceId,
    required this.serviceName,
    required this.rewardCoins,
    required this.createdAt,
    required this.thumbnail,
  });

  factory PendingRequest.fromJson(Map<String, dynamic> json) {
    return PendingRequest(
      requestId: json['request_id'] ?? '',
      userId: json['user_id'] ?? '',
      link: json['link'] ?? '',
      target: json['target'] ?? '',
      bufferedCount: json['buffered_count'] ?? '',
      remainingCount: json['remaining_count'] ?? '',
      serviceId: json['service_id'] ?? '',
      serviceName: json['service_name'] ?? '',
      rewardCoins: json['reward_coins'] ?? '',
      createdAt: json['created_at'] ?? '',
      thumbnail: json['thumbnail'] ?? '',
    );
  }
}
