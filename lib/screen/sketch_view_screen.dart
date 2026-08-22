import 'dart:io';
import 'package:ai_face_sketch/models/SketchModel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../utils/app_colors.dart';
import '../controllers/theme_controller.dart';

class SketchViewScreen extends StatefulWidget {
  final SketchModel sketch;

  const SketchViewScreen({Key? key, required this.sketch}) : super(key: key);

  @override
  State<SketchViewScreen> createState() => _SketchViewScreenState();
}

class _SketchViewScreenState extends State<SketchViewScreen> {
  bool _isLiked = false;
  bool _isSaved = false;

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
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(
                          Icons.arrow_back,
                          color: AppColors.getTextSecondary(isDark),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'Sketch Details',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.getTextPrimary(isDark),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      IconButton(
                        onPressed: _showShareDialog,
                        icon: Icon(
                          Icons.share,
                          color: AppColors.getTextSecondary(isDark),
                        ),
                      ),
                    ],
                  ),
                ),

                // Sketch Image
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
                      child: Image.file(
                              File(widget.sketch.svgPath),
                              fit: BoxFit.cover,
                              width: double.infinity,
                            ),
                    ),
                  ),
                ),

                // Sketch Details
                Container(
                  margin: const EdgeInsets.all(20),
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title and Actions
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              widget.sketch.query ?? 'Untitled Sketch',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: AppColors.getTextPrimary(isDark),
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              setState(() {
                                _isLiked = !_isLiked;
                              });
                            },
                            icon: Icon(
                              _isLiked
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: _isLiked
                                  ? AppColors.error
                                  : AppColors.getTextSecondary(isDark),
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              setState(() {
                                _isSaved = !_isSaved;
                              });
                            },
                            icon: Icon(
                              _isSaved
                                  ? Icons.bookmark
                                  : Icons.bookmark_border,
                              color: _isSaved
                                  ? AppColors.primaryOrange
                                  : AppColors.getTextSecondary(isDark),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // Description
                      Text(
                        'This is an AI-generated sketch from your input query.',
                        style: TextStyle(
                          fontSize: 16,
                          color: AppColors.getTextSecondary(isDark),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Details Row
                      Row(
                        children: [
                          _buildDetailItem(
                            Icons.access_time,
                            _formatDate(widget.sketch.createdAt),
                            AppColors.getTextLight(isDark),
                          ),
                          const SizedBox(width: 24),
                          _buildDetailItem(
                            Icons.brush,
                            'AI Generated',
                            AppColors.primaryOrange,
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Action Buttons
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _showDownloadDialog,
                              icon: Icon(
                                Icons.download,
                                color: AppColors.primaryOrange,
                              ),
                              label: Text(
                                'Download',
                                style: TextStyle(
                                  color: AppColors.primaryOrange,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                side: BorderSide(
                                  color: AppColors.primaryOrange,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _showEditDialog,
                              icon: Icon(Icons.edit, color: AppColors.backgroundWhite),
                              label: Text(
                                'Edit',
                                style: TextStyle(
                                  color: AppColors.backgroundWhite,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryOrange,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${_pad(date.month)}-${_pad(date.day)} ${_pad(date.hour)}:${_pad(date.minute)}:${_pad(date.second)}';
  }

  String _pad(int n) => n.toString().padLeft(2, '0');

  Widget _buildDetailItem(IconData icon, String text, Color color) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 6),
        Text(text, style: TextStyle(fontSize: 14, color: color)),
      ],
    );
  }

  void _showShareDialog() { /* Same as your existing code */ }

  void _showDownloadDialog() { /* Same as your existing code */ }

  void _showEditDialog() { /* Same as your existing code */ }
}
