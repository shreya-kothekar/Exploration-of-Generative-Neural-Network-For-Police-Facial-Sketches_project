import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ai_face_sketch/models/SketchModel.dart';

class SketchSharedPrefs {
  static const String _key = 'sketch_list';

  // Create (Add) Sketch to list
  static Future<void> create(SketchModel sketch) async {
    final prefs = await SharedPreferences.getInstance();
    List<SketchModel> sketches = await getList();
    
    // Prevent duplicate IDs
    sketches.removeWhere((s) => s.id == sketch.id);
    sketches.add(sketch);

    final encodedList = sketches.map((s) => s.toMap()).toList();
    await prefs.setString(_key, json.encode(encodedList));
  }

  // Get all sketches
  static Future<List<SketchModel>> getList() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_key);
    if (data == null) return [];
    
    final List<dynamic> decoded = json.decode(data);
    return decoded.map((item) => SketchModel.fromMap(item)).toList();
  }

  // Get sketch by ID
static Future<SketchModel?> getById(String id) async {
  final sketches = await getList();
  try {
    return sketches.firstWhere((sketch) => sketch.id == id);
  } catch (e) {
    return null;
  }
}


  // Update sketch (same as create)
  static Future<void> update(SketchModel sketch) async {
    await create(sketch);
  }

  // Delete sketch by ID
  static Future<void> deleteById(String id) async {
    final prefs = await SharedPreferences.getInstance();
    List<SketchModel> sketches = await getList();

    sketches.removeWhere((sketch) => sketch.id == id);
    final encodedList = sketches.map((s) => s.toMap()).toList();
    await prefs.setString(_key, json.encode(encodedList));
  }

  // Clear all sketches
  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
