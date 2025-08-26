import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'syllabus_page.dart';
import 'attendance_page.dart';
import 'result_page.dart';
import 'student_notifications_page.dart';



class CourseDetailPage extends StatefulWidget {
  final Map<String, String> course;

  const CourseDetailPage({super.key, required this.course});

  @override
  State<CourseDetailPage> createState() => _CourseDetailPageState();
}

class _CourseDetailPageState extends State<CourseDetailPage> {
  int notificationCount = 0;
  final String baseUrl = "http://192.168.1.4:5000";

  @override
  void initState() {
    super.initState();
    fetchNotificationCount();
  }

  Future<void> fetchNotificationCount() async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/notifications"));
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        setState(() {
          notificationCount = data.length; // count of notifications
        });
      } else {
        print("Error: ${response.body}");
      }
    } catch (e) {
      print("Network error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
  title: Text(
    widget.course["title"] ?? "Course Detail",
    style: const TextStyle(color: Colors.white), 
  ),
  backgroundColor: Colors.red,
  iconTheme: const IconThemeData(color: Colors.white),
  actions: [
    Stack(
      children: [
        IconButton(
          icon: const Icon(Icons.notifications, color: Colors.white), 
          onPressed: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => StudentNotificationsPage(),
              ),
            );
            fetchNotificationCount();
          },
        ),
        if (notificationCount > 0)
          Positioned(
            right: 10,
            top: 10,
            child: Container(
              padding: const EdgeInsets.all(1),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(10),
              ),
              constraints: const BoxConstraints(
                minWidth: 14,
                minHeight: 14,
              ),
              child: Center(
                child: Text(
                  "$notificationCount",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
      ],
    ),
  ],
),

      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.course["title"] ?? "",
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "Course Code: ${widget.course["code"]}",
                      style: const TextStyle(fontSize: 18),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                children: [
                  _buildOptionCard(
                    context,
                    icon: Icons.menu_book,
                    title: "Syllabus",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              SyllabusPage(course: widget.course),
                        ),
                      );
                    },
                  ),
                  _buildOptionCard(
                    context,
                    icon: Icons.bar_chart,
                    title: "Attendance",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              AttendancePage(course: widget.course),
                        ),
                      );
                    },
                  ),
                  _buildOptionCard(
                    context,
                    icon: Icons.grade,
                    title: "Result",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ResultPage(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 40, color: Colors.red),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
