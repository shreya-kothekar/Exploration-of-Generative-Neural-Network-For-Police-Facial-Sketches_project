import 'dart:io';
import 'package:ai_face_sketch/data/sketch_shared_prefs.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../utils/app_colors.dart';
import '../controllers/theme_controller.dart';
import 'sketch_view_screen.dart';
import '../models/SketchModel.dart';
import 'package:intl/intl.dart';

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({Key? key}) : super(key: key);

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  List<SketchModel> _sketches = [];

  @override
  void initState() {
    super.initState();
    _loadSketches();
  }

  Future<void> _loadSketches() async {
    final sketches = await SketchSharedPrefs.getList();
    sketches.sort((a, b) => b.createdAt.compareTo(a.createdAt)); // Newest first
    setState(() {
      _sketches = sketches;
    });
  }

  String formatTimestamp(DateTime dt) {
    return DateFormat('yyyy-MM-dd – kk:mm:ss').format(dt);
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
                      Icon(
                        Icons.history,
                        color: AppColors.primaryOrange,
                        size: 28,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Activity',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.getTextPrimary(isDark),
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () {
                          // Add filtering if needed
                        },
                        icon: Icon(
                          Icons.filter_list,
                          color: AppColors.getTextSecondary(isDark),
                        ),
                      ),
                    ],
                  ),
                ),

                // Activity List
                Expanded(
                  child: _sketches.isEmpty
                      ? Center(
                          child: Text(
                            'No sketches found',
                            style: TextStyle(
                              color: AppColors.getTextSecondary(isDark),
                            ),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: _sketches.length,
                          itemBuilder: (context, index) {
                            final sketch = _sketches[index];
                            return GestureDetector(
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) => SketchViewScreen(sketch: sketch),
                                  ),
                                );
                              },
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 16),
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
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Row(
                                    children: [
                                      // Thumbnail
                                      Container(
                                        width: 60,
                                        height: 60,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(12),
                                          image: sketch.svgPath.isNotEmpty && File(sketch.svgPath).existsSync()
                                              ? DecorationImage(
                                                  image: FileImage(File(sketch.svgPath)),
                                                  fit: BoxFit.cover,
                                                )
                                              : null,
                                          color: Colors.grey.shade300,
                                        ),
                                        child: sketch.svgPath.isEmpty || !File(sketch.svgPath).existsSync()
                                            ? const Icon(Icons.image_not_supported)
                                            : null,
                                      ),
                                      const SizedBox(width: 16),
                                      // Details
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              sketch.query ?? 'No Title',
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                                color: AppColors.getTextPrimary(isDark),
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              'AI Generated Sketch',
                                              style: TextStyle(
                                                fontSize: 14,
                                                color: AppColors.getTextSecondary(isDark),
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            Row(
                                              children: [
                                                Icon(
                                                  Icons.access_time,
                                                  size: 14,
                                                  color: AppColors.getTextLight(isDark),
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  formatTimestamp(sketch.createdAt),
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: AppColors.getTextLight(isDark),
                                                  ),
                                                ),
                                                const Spacer(),
                                                Container(
                                                  padding: const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 4,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: AppColors.success.withOpacity(0.1),
                                                    borderRadius: BorderRadius.circular(8),
                                                  ),
                                                  child: Text(
                                                    'Completed',
                                                    style: TextStyle(
                                                      fontSize: 10,
                                                      color: AppColors.success,
                                                      fontWeight: FontWeight.w500,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      Icon(
                                        Icons.arrow_forward_ios,
                                        color: AppColors.getTextLight(isDark),
                                        size: 16,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}
