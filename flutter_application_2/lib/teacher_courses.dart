import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'teacher_course_detail_page.dart';

class TeacherCoursesPage extends StatefulWidget {
  @override
  _TeacherCoursesPageState createState() => _TeacherCoursesPageState();
}

class _TeacherCoursesPageState extends State<TeacherCoursesPage> {
  List<Map<String, dynamic>> courses = [];
  final TextEditingController nameController = TextEditingController();
  final TextEditingController codeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadCourses();
  }

  Future<void> _saveCourses() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String data = jsonEncode(courses);
    await prefs.setString("courses", data);
  }

  Future<void> _loadCourses() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? data = prefs.getString("courses");
    if (data != null) {
      setState(() {
        courses = List<Map<String, dynamic>>.from(jsonDecode(data));
      });
    }
  }

  void _addCourse() {
    if (nameController.text.isNotEmpty && codeController.text.isNotEmpty) {
      setState(() {
        courses.add({
          "name": nameController.text,
          "code": codeController.text,
        });
      });
      _saveCourses();
      nameController.clear();
      codeController.clear();
      Navigator.pop(context);
    }
  }

  void _showAddDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Add New Course"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: "Subject Name",
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 10),
              TextField(
                controller: codeController,
                decoration: InputDecoration(
                  labelText: "Subject Code",
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                nameController.clear();
                codeController.clear();
                Navigator.pop(context);
              },
              child: Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: _addCourse,
              child: Text("Add"),
            ),
          ],
        );
      },
    );
  }

  Future<void> _refreshCourses() async {
    await _loadCourses();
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
  iconTheme: const IconThemeData(color: Colors.white), 
  actions: [
    IconButton(
      icon: const Icon(Icons.add, color: Colors.white), 
      onPressed: _showAddDialog,
    ),
  ],
),

      body: courses.isEmpty
          ? Center(child: Text("No courses added yet"))
          : RefreshIndicator(
              onRefresh: _refreshCourses,
              child: ListView.builder(
                itemCount: courses.length,
                itemBuilder: (context, index) {
                  return Card(
                    margin: EdgeInsets.all(10),
                    child: ListTile(
                      leading: Icon(Icons.book, color: Colors.red),
                      title: Text(courses[index]["name"]),
                      subtitle: Text("Code: ${courses[index]["code"]}"),
                      trailing: Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => TeacherCourseDetailPage(
                                course: courses[index]),
                          ),
                        );
                        _refreshCourses(); 
                      },
                    ),
                  );
                },
              ),
            ),
    );
  }
}
