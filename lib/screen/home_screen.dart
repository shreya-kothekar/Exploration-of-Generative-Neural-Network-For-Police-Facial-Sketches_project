import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:ai_face_sketch/data/address_prefs.dart';
import 'package:ai_face_sketch/data/sketch_shared_prefs.dart';
import 'package:ai_face_sketch/models/SketchModel.dart';
import 'package:ai_face_sketch/services/voice_services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:path_provider/path_provider.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:get/get.dart';
import '../utils/app_colors.dart';
import '../controllers/theme_controller.dart';
import '../utils/widgets/animated_popup_from_tap_posi.dart';
import 'package:http/http.dart' as http;
import 'package:permission_handler/permission_handler.dart';

class LiveSketchScreen extends StatefulWidget {
  const LiveSketchScreen({Key? key}) : super(key: key);

  @override
  State<LiveSketchScreen> createState() => _LiveSketchScreenState();
}

class _LiveSketchScreenState extends State<LiveSketchScreen> {
  WebSocketChannel? channel;
  StreamSubscription? _channelSubscription;
  final TextEditingController _queryController = TextEditingController();

  final List<String> _incomingSvgQueue = [];
  final List<String> _svgPaths = [];

  final StreamController<String> _svgStreamController =
      StreamController<String>.broadcast();
  Timer? _svgTimer;

  // State management for loading and error
  bool _isLoading = false;
  bool _isGenerating = false;
  String? _errorMessage;
  String? _successMessage;
  OverlayEntry? _analyzingOverlay;
  Timer? _svgStreamTimeout;
  File? sketchFile;
  String? queryText;
  String _savedIP = '';

  Future<void> _loadIPAddress() async {
    final ip = await AddressPrefs.getIPAddress();
    setState(() {
      _savedIP = ip ?? '';
    });

    _connectWebSocket();

    showAnimatedPopupFromCorner(
      context: context,
      title: Text("server is starting.."),
      body: CircularProgressIndicator(color: AppColors.primaryOrange),
      action: SizedBox.shrink(),
      barrierDismissible: false,
    );

    await http
        .get(Uri.parse("https://stt-server-ldow.onrender.com"))
        .then((res) => Navigator.pop(context));
  }

  void _connectWebSocket() {
    _channelSubscription?.cancel();
    channel?.sink.close();

    final ip = _savedIP.trim().isNotEmpty ? _savedIP.trim() : "127.0.0.1";
    final wsUri = Uri.parse("ws://$ip:8765");
    debugPrint("🔌 Connecting to WebSocket server at $wsUri");

    channel = WebSocketChannel.connect(wsUri);
    _channelSubscription = channel!.stream.listen(
      (event) async {
        try {
          final data = jsonDecode(event.toString());

          if (data['event'] == 'image') {
            final String base64Image = data['data'];

            // Decode image from base64
            final decodedBytes = base64Decode(base64Image);

            // Generate filename with datetime
            final now = DateTime.now();
            final formattedTime =
                now
                    .toIso8601String()
                    .replaceAll(":", "-")
                    .replaceAll("T", "_")
                    .split(".")
                    .first;
            final fileName = "Ai Face Sketch _ $formattedTime.png";

            // Get Downloads directory (for Android)
            var downloadsDir = Directory('/storage/emulated/0/Download');
            if (!await downloadsDir.exists()) {
              debugPrint("❌ Downloads folder not found. Saving to temp.");
              final fallbackDir = await getTemporaryDirectory();
              downloadsDir = fallbackDir;
            }

            final filePath = '${downloadsDir.path}/$fileName';
            final file = File(filePath);
            await file.writeAsBytes(decodedBytes);
            debugPrint("✅ PNG file saved at: $filePath");

            // Save sketch data
            SketchModel sketchModel = SketchModel(
              id: now.millisecondsSinceEpoch.toString(),
              createdAt: now,
              svgPath: filePath,
              query: queryText ?? "",
              updatedAt: now,
            );
            SketchSharedPrefs.create(sketchModel);

            // Update UI
            if (mounted) {
              _hideAnalyzingPopup();
              setState(() {
                sketchFile = file;
                _successMessage = "Sketch generation completed!";
                _isGenerating = false;
                _isLoading = false;
              });
            }

            Future.delayed(const Duration(seconds: 3), () {
              if (mounted) {
                setState(() {
                  _successMessage = null;
                });
              }
            });
          } else if (data['event'] == 'error') {
            if (mounted) {
              _hideAnalyzingPopup();
              setState(() {
                _isGenerating = false;
                _isLoading = false;
                _errorMessage = data['data']?.toString() ?? 'Server error';
              });
            }
          }
        } catch (e) {
          debugPrint("❌ Error parsing WebSocket data: $e");
          if (mounted) {
            _hideAnalyzingPopup();
            setState(() {
              _isGenerating = false;
              _isLoading = false;
              _errorMessage = "Failed to parse server response.";
            });
          }
        }
      },
      onError: (error) {
        debugPrint("❌ WebSocket error: $error");
        if (mounted) {
          setState(() {
            _isGenerating = false;
            _isLoading = false;
          });
          _hideAnalyzingPopup();
        }
      },
      onDone: () {
        debugPrint("❗ WebSocket connection closed.");
        if (mounted) {
          setState(() {
            _isGenerating = false;
            _isLoading = false;
          });
          _hideAnalyzingPopup();
        }
      },
    );
  }

  @override
  void initState() {
    super.initState();
    _loadIPAddress();
  }

  void _showAnalyzingPopup() {
    final isDark = ThemeController.to.isDarkMode;

    _analyzingOverlay = OverlayEntry(
      builder:
          (context) => Material(
            color: Colors.black54,
            child: Center(
              child: Container(
                width: 280,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.getCardColor(isDark),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.getShadow(isDark),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: const CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.backgroundWhite,
                        ),
                        strokeWidth: 3,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Analyzing...',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.getTextPrimary(isDark),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Processing your description and preparing to generate your sketch',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.getTextSecondary(isDark),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.getSurfaceColor(isDark),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColors.getTextLight(isDark),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: AppColors.primaryOrange,
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'This may take a few moments. Please wait...',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.getTextSecondary(isDark),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
    );

    Overlay.of(context).insert(_analyzingOverlay!);
  }

  void _hideAnalyzingPopup() {
    _analyzingOverlay?.remove();
    _analyzingOverlay = null;
  }

  void _showCancelConfirmationPopup() {
    final isDark = ThemeController.to.isDarkMode;

    AnimatedPopupFromCorner(
      context: context,
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.warning,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.warning_amber,
              color: AppColors.backgroundWhite,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'Cancel Generation',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.getTextPrimary(isDark),
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Are you sure you want to cancel the sketch generation? This action cannot be undone.',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.getTextSecondary(isDark),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.warning.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.warning.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: AppColors.warning, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'The current generation process will be stopped and you\'ll need to start over.',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.getTextSecondary(isDark),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      action: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          GestureDetector(
            onTap: () {
              Navigator.pop(context);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.getSurfaceColor(isDark),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.getTextLight(isDark)),
              ),
              child: Text(
                'Continue',
                style: TextStyle(
                  color: AppColors.getTextSecondary(isDark),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: () {
              _cancelGeneration();
              // The popup will close automatically when the overlay is dismissed
              Navigator.pop(context);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.warning,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: AppColors.backgroundWhite,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    ).show();
  }

  void _cancelGeneration() {
    setState(() {
      _isGenerating = false;
      _isLoading = false;
    });

    _hideAnalyzingPopup();

    // Clear any ongoing generation
    _svgPaths.clear();
    _incomingSvgQueue.clear();
    _svgStreamController.add("");

    // Show cancellation message
    setState(() {
      _successMessage = "Generation cancelled successfully.";
    });

    // Clear message after 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _successMessage = null;
        });
      }
    });
  }

  void _sendQuery(String? voiceQuery) {
    final query = voiceQuery ?? _queryController.text.trim();
    if (query.isNotEmpty) {
      setState(() {
        _isLoading = true;
        _isGenerating = true;
        _errorMessage = null;
        _successMessage = null;
        queryText = query;
      });

      // Show analyzing popup
      _showAnalyzingPopup();

      try {
        if (channel == null) {
          _connectWebSocket();
        }

        final message = jsonEncode({"event": "query", "data": query});
        channel!.sink.add(message);
        debugPrint("📤 Sent query: $query");
      } catch (e) {
        _hideAnalyzingPopup();
        setState(() {
          _isLoading = false;
          _isGenerating = false;
          _errorMessage = "Failed to send request. Please try again.";
        });

        // Show error popup
        _showErrorPopup("Failed to send request. Please try again.");

        // Clear error message after 5 seconds
        Future.delayed(const Duration(seconds: 5), () {
          if (mounted) {
            setState(() {
              _errorMessage = null;
            });
          }
        });

        debugPrint("❌ Error sending query: $e");
      }
    } else {
      setState(() {
        _errorMessage = "Please enter a description for your sketch.";
      });

      // Show error popup
      _showErrorPopup("Please enter a description for your sketch.");

      // Clear error message after 3 seconds
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) {
          setState(() {
            _errorMessage = null;
          });
        }
      });
    }
  }

  void _showVoiceInputPopup() async {
    var status = await Permission.microphone.status;

    if (status.isDenied || status.isPermanentlyDenied) {
      status = await Permission.microphone.request();
    }

    if (status.isDenied || status.isPermanentlyDenied) {
      return;
    }

    final isDark = ThemeController.to.isDarkMode;

    showAnimatedPopupFromCorner(
      context: context,
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.mic, color: AppColors.backgroundWhite, size: 20),
          ),
          const SizedBox(width: 12),
          Text(
            'Voice Input',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.getTextPrimary(isDark),
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tap and hold the microphone to record your description',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.getTextSecondary(isDark),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: GestureDetector(
              onTap: () async {
                String? query = await VoiceServices().init();
                if (query != null) {
                  Navigator.pop(context);
                  _sendQuery(query);
                } else {}
              },

              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(40),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryOrange.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.mic,
                  color: AppColors.backgroundWhite,
                  size: 32,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.getSurfaceColor(isDark),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.getTextLight(isDark),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: AppColors.primaryOrange,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Speak clearly and describe what you want to sketch',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.getTextSecondary(isDark),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      action: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          'Close',
          style: TextStyle(
            color: AppColors.backgroundWhite,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  void _showSuccessPopup() {
    final isDark = ThemeController.to.isDarkMode;

    AnimatedPopupFromCorner(
      context: context,
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.success,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.check,
              color: AppColors.backgroundWhite,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'Success!',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.getTextPrimary(isDark),
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your sketch request has been sent successfully. The AI is now generating your sketch based on your description.',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.getTextSecondary(isDark),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.success.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: AppColors.success, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'The sketch will appear in the display area below once generation is complete.',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.getTextSecondary(isDark),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      action: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.success,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          'Got it!',
          style: TextStyle(
            color: AppColors.backgroundWhite,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ).show();
  }

  void _showErrorPopup(String error) {
    final isDark = ThemeController.to.isDarkMode;

    AnimatedPopupFromCorner(
      context: context,
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.error,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.error_outline,
              color: AppColors.backgroundWhite,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'Error',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.getTextPrimary(isDark),
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            error,
            style: TextStyle(
              fontSize: 14,
              color: AppColors.getTextSecondary(isDark),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.error.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.error.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.lightbulb_outline, color: AppColors.error, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Please check your connection and try again. Make sure to provide a clear description.',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.getTextSecondary(isDark),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      action: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.error,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          'Try Again',
          style: TextStyle(
            color: AppColors.backgroundWhite,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ).show();
  }

  @override
  void dispose() {
    _hideAnalyzingPopup();
    _svgTimer?.cancel();
    _svgStreamController.close();
    _channelSubscription?.cancel();
    channel?.sink.close();
    _queryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isDark = ThemeController.to.isDarkMode;

      return Scaffold(
        backgroundColor: AppColors.getBackgroundColor(isDark),
        body: Container(
          decoration: BoxDecoration(
            gradient: AppColors.getBackgroundGradient(isDark),
          ),
          child: SafeArea(
            child: Column(
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.brush,
                          color: AppColors.backgroundWhite,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'AI Face Sketch',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: AppColors.getTextPrimary(isDark),
                              ),
                            ),
                            Text(
                              'Create amazing sketches with AI',
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColors.getTextSecondary(isDark),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          // Profile or menu options
                        },
                        icon: Icon(
                          Icons.person,
                          color: AppColors.getTextSecondary(isDark),
                          size: 24,
                        ),
                      ),
                    ],
                  ),
                ),

                // Input Section
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.getCardColor(isDark),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.getShadow(isDark),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _queryController,
                              decoration: InputDecoration(
                                labelText: "Describe your sketch...",
                                hintText:
                                    "e.g., A beautiful portrait of a woman",
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: AppColors.getTextLight(isDark),
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: AppColors.primaryOrange,
                                    width: 2,
                                  ),
                                ),
                                filled: true,
                                fillColor: AppColors.getSurfaceColor(isDark),
                                prefixIcon: Icon(
                                  Icons.edit,
                                  color: AppColors.primaryOrange,
                                ),
                              ),
                              maxLines: 3,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            decoration: BoxDecoration(
                              gradient: AppColors.primaryGradient,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primaryOrange.withOpacity(
                                    0.3,
                                  ),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: _showVoiceInputPopup,
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  padding: const EdgeInsets.all(16),
                                  child: Icon(
                                    Icons.mic,
                                    color: AppColors.backgroundWhite,
                                    size: 24,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 50,
                              child: ElevatedButton(
                                onPressed:
                                    _isLoading || _isGenerating
                                        ? null
                                        : () => _sendQuery(null),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      _isGenerating
                                          ? AppColors.getTextLight(isDark)
                                          : AppColors.primaryOrange,
                                  foregroundColor: AppColors.backgroundWhite,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  elevation: _isGenerating ? 0 : 2,
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    if (_isLoading)
                                      SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                AppColors.backgroundWhite,
                                              ),
                                        ),
                                      )
                                    else if (_isGenerating)
                                      Icon(Icons.hourglass_empty, size: 20)
                                    else
                                      Icon(Icons.auto_awesome, size: 20),
                                    const SizedBox(width: 8),
                                    Text(
                                      _isLoading
                                          ? 'Analyzing...'
                                          : _isGenerating
                                          ? 'Generating...'
                                          : 'Generate Sketch',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          if (_isGenerating) ...[
                            const SizedBox(width: 12),
                            SizedBox(
                              height: 50,
                              child: ElevatedButton(
                                onPressed: _cancelGeneration,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.error,
                                  foregroundColor: AppColors.backgroundWhite,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 16,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  elevation: 2,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.cancel, size: 20),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Cancel',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Sketch Display Section
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(
                      color: AppColors.getCardColor(isDark),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.getShadow(isDark),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child:
                          sketchFile != null
                              ? Image.file(sketchFile!)
                              : _isGenerating
                              ? Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SizedBox(
                                      width: 42,
                                      height: 42,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 3,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                              AppColors.primaryOrange,
                                            ),
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    Text(
                                      'Generating sketch...',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.getTextPrimary(isDark),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'Please wait while we process your request.',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: AppColors.getTextSecondary(
                                          isDark,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              )
                              : Center(
                                child: Text(
                                  'Your generated sketch will appear here',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: AppColors.getTextSecondary(isDark),
                                  ),
                                ),
                              ),
                    ),
                  ),
                ),

                // Status Messages
                if (_successMessage != null)
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.success.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppColors.success.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.check_circle,
                          color: AppColors.success,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _successMessage!,
                            style: TextStyle(
                              color: AppColors.success,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                if (_errorMessage != null)
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.error.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppColors.error.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.error_outline,
                          color: AppColors.error,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: TextStyle(
                              color: AppColors.error,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      );
    });
  }
}
