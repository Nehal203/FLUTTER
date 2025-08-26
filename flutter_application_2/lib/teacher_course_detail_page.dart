import 'package:flutter/material.dart';
import 'teacher_upload_assignments.dart';
import 'teacher_upload_pdf.dart'; 

class TeacherCourseDetailPage extends StatelessWidget {
  final Map<String, dynamic> course;

  const TeacherCourseDetailPage({super.key, required this.course});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
  title: Text(
    course["name"] ?? "Course Detail",
    style: const TextStyle(color: Colors.white), 
  ),
  backgroundColor: Colors.deepPurple,
  iconTheme: const IconThemeData(color: Colors.white), 
),

      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      course["name"] ?? "No Course Name",
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Course Code: ${course["code"] ?? "N/A"}",
                      style: const TextStyle(fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              "Course Options",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            ListTile(
              leading: const Icon(Icons.assignment, color: Colors.blue),
              title: const Text("Assignments"),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TeacherUploadAssignmentsPage(),
                  ),
                );
              },
            ),

            ListTile(
              leading: const Icon(Icons.people, color: Colors.green),
              title: const Text("Students"),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {},
            ),
  
            ListTile(
              leading: const Icon(Icons.check_circle, color: Colors.orange),
              title: const Text("Attendance"),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {},
            ),

            ListTile(
              leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
              title: const Text("PDF"),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TeacherUploadPDFPage(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
