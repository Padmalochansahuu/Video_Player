import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'utils/web_permissions_stub.dart'
  if (dart.library.html) 'utils/web_permissions_web.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Enable all orientations (portrait and landscape)
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Video Player App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const VideoPlayerScreen(),
    );
  }
}

class VideoPlayerScreen extends StatefulWidget {
  const VideoPlayerScreen({super.key});

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> with SingleTickerProviderStateMixin {
  late VideoPlayerController _controller;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  bool _isInitialized = false;
  bool _hasError = false;
  String _errorMessage = '';
  bool _showWelcomeText = true;
  bool _showControls = false;
  Timer? _controlsHideTimer;

  final String overlayText = "Welcome to Infinitesimul";
  final double fontSize = 48.0;
  final Color textColor = Colors.white;
  final Color backgroundColor = Colors.black54;

  @override
  void initState() {
    super.initState();
    
    // Initialize animation controller for fade effect
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    // Create fade animation (0.0 to 1.0 and back to 0.0)
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );

    if (kIsWeb) {
      // Request audio permissions so playback can include sound once allowed
      unawaited(requestAudioPermission());
    }
    
    _initializeVideo();
    _startWelcomeAnimation();
    _showControlsTemporarily();
    // Enable wakelock to prevent screen from sleeping during video playback
    WakelockPlus.enable();
  }
  
  void _startWelcomeAnimation() async {
    // Wait a brief moment for the video to start
    await Future.delayed(const Duration(milliseconds: 500));
    
    // Fade in
    await _animationController.forward();
    
    // Stay visible for 2 seconds
    await Future.delayed(const Duration(seconds: 2));
    
    // Fade out
    await _animationController.reverse();
    
    // Hide the text completely after fade out
    setState(() {
      _showWelcomeText = false;
    });
  }

  void _showControlsTemporarily({bool triggeredByUser = false}) {
    if (!_isInitialized) return;

    setState(() {
      _showControls = true;
    });

    // Cancel any existing timer before starting a new one
    _controlsHideTimer?.cancel();
    _controlsHideTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _showControls = false;
        });
      }
    });

    // Restore audio on web only after user interaction
    if (kIsWeb && triggeredByUser) {
      unawaited(_controller.setVolume(1));
    }
  }

  Future<void> _initializeVideo() async {
    try {
      const videoAssetPath = 'assets/videos/sample_video.mp4';

      if (kIsWeb) {
        // On web we can still use asset controller, but mute to satisfy autoplay policies
        _controller = VideoPlayerController.asset(videoAssetPath);
      } else {
        // Using local asset video from assets/videos/sample_video.mp4
        _controller = VideoPlayerController.asset(videoAssetPath);
      }

      await _controller.initialize();

      if (kIsWeb) {
        // Mute video to allow autoplay without user interaction per browser policy
        await _controller.setVolume(0);
      }
      
      // Set looping
      await _controller.setLooping(true);
      
      // Auto-play the video; some browsers may block, so catch errors gracefully
      try {
        await _controller.play();
      } catch (_) {
        if (kIsWeb) {
          // Show controls so the user can manually start playback if autoplay was blocked
          setState(() {
            _showControls = true;
          });
        }
      }

      setState(() {
        _isInitialized = true;
      });

      // Show controls briefly once video is ready
      _showControlsTemporarily();
    } catch (e) {
      setState(() {
        _hasError = true;
        _errorMessage = 'Failed to load video: $e';
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _animationController.dispose();
    _controlsHideTimer?.cancel();
    WakelockPlus.disable();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_hasError) {
      return _buildErrorWidget();
    }

    if (!_isInitialized) {
      return _buildLoadingWidget();
    }

    return _buildVideoWithOverlay();
  }

  Widget _buildLoadingWidget() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            color: Colors.white,
          ),
          SizedBox(height: 20),
          Text(
            'Loading video...',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              color: Colors.red,
              size: 60,
            ),
            const SizedBox(height: 20),
            Text(
              _errorMessage,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _hasError = false;
                  _isInitialized = false;
                });
                _initializeVideo();
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoWithOverlay() {
    return GestureDetector(
      onTap: () {
        _showControlsTemporarily(triggeredByUser: true);
      },
      child: Stack(
        children: [
          // Video player - responsive to screen size
          Center(
            child: AspectRatio(
              aspectRatio: _controller.value.aspectRatio,
              child: VideoPlayer(_controller),
            ),
          ),
          
          // Text overlay with fade animation - centered with semi-transparent background
          if (_showWelcomeText)
            Center(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: _buildTextOverlay(),
              ),
            ),
          
          // Play/Pause button - appears on tap
          if (_showControls)
            Center(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    if (_controller.value.isPlaying) {
                      _controller.pause();
                    } else {
                      _controller.play();
                    }
                  });
                  _showControlsTemporarily(triggeredByUser: true);
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  padding: const EdgeInsets.all(20),
                  child: Icon(
                    _controller.value.isPlaying ? Icons.pause : Icons.play_arrow,
                    color: Colors.white,
                    size: 50,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTextOverlay() {
    // Responsive font size based on screen dimensions
    final screenSize = MediaQuery.of(context).size;
    final orientation = MediaQuery.of(context).orientation;
    final responsiveFontSize = _calculateResponsiveFontSize(screenSize, orientation);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: screenSize.width * 0.05,
        vertical: 20,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        overlayText,
        style: TextStyle(
          fontSize: responsiveFontSize,
          fontWeight: FontWeight.bold,
          color: textColor,
          letterSpacing: 1.2,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  double _calculateResponsiveFontSize(Size screenSize, Orientation orientation) {
    // Use the smaller dimension for better orientation handling
    final smallerDimension = screenSize.width < screenSize.height 
        ? screenSize.width 
        : screenSize.height;
    
    // Adjust font size based on screen size and orientation
    if (orientation == Orientation.landscape) {
      // Landscape mode - slightly smaller text for better fit
      if (smallerDimension < 400) {
        return 20.0; // Small phones in landscape
      } else if (smallerDimension < 600) {
        return 28.0; // Tablets in landscape
      } else if (smallerDimension < 800) {
        return 36.0; // Large tablets / Small TVs
      } else {
        return 48.0; // Large TVs / Desktops
      }
    } else {
      // Portrait mode - use screen width
      if (screenSize.width < 600) {
        return 24.0; // Mobile phones
      } else if (screenSize.width < 900) {
        return 36.0; // Tablets
      } else if (screenSize.width < 1200) {
        return 48.0; // Small TVs / Large tablets
      } else {
        return 64.0; // Large TVs / Desktops
      }
    }
  }
}
