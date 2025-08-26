import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert'; 
import 'course_detail_page.dart';

class StudentCoursesPage extends StatefulWidget {
  @override
  _StudentCoursesPageState createState() => _StudentCoursesPageState();
}

class _StudentCoursesPageState extends State<StudentCoursesPage> {
  List<Map<String, String>> enrolledCourses = [];

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadCourses(); 
  }

  Future<void> _loadCourses() async {
    final prefs = await SharedPreferences.getInstance();
    final String? coursesData = prefs.getString("enrolledCourses");
    if (coursesData != null) {
      final List decoded = jsonDecode(coursesData);
      setState(() {
        enrolledCourses = decoded
            .map((item) => Map<String, String>.from(item))
            .toList();
      });
    }
  }

  Future<void> _saveCourses() async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = jsonEncode(enrolledCourses);
    await prefs.setString("enrolledCourses", encoded);
  }

  void _showEnrollDialog() {
    _titleController.clear();
    _codeController.clear();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Enroll New Course"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: "Course Title",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _codeController,
                decoration: const InputDecoration(
                  labelText: "Course Code",
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context); 
              },
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                final title = _titleController.text.trim();
                final code = _codeController.text.trim();

                if (title.isNotEmpty && code.isNotEmpty) {
                  setState(() {
                    enrolledCourses.add({"title": title, "code": code});
                  });
                  await _saveCourses(); 
                  Navigator.pop(context);
                }
              },
              child: const Text("Enroll"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "My Courses",
          style: TextStyle(color: Colors.white), 
        ),
        backgroundColor: Colors.red,
        iconTheme: const IconThemeData(
          color: Colors.white,
        ), 
        actions: [
          IconButton(icon: const Icon(Icons.add), onPressed: _showEnrollDialog),
        ],
      ),

      body: enrolledCourses.isEmpty
          ? const Center(
              child: Text(
                "No courses enrolled yet.\nClick + to add a course.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: enrolledCourses.length,
              itemBuilder: (context, index) {
                final course = enrolledCourses[index];
                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: ListTile(
                    leading: const Icon(Icons.book, color: Colors.red),
                    title: Text(
                      course["title"]!,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text("Course Code: ${course["code"]}"),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              CourseDetailPage(course: course),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}
