import 'package:flutter/material.dart';
import 'assignments_page.dart';
import 'pdf_list_page.dart';

class AssignmentPageNew extends StatelessWidget {
  final Map<String, String> course;
  final Map<String, String> subject; 

  const AssignmentPageNew({super.key, required this.course, required this.subject});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
  title: Text(
    "${subject["name"]} Assignments & PDFs",
    style: const TextStyle(color: Colors.white),
  ),
  backgroundColor: Colors.red,
  iconTheme: const IconThemeData(color: Colors.white), 
),

      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 60),
                backgroundColor: Colors.green,
              ),
              icon: const Icon(Icons.assignment),
              label: const Text("Assignments", style: TextStyle(fontSize: 20)),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AssignmentsPage(course: course),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 60),
                backgroundColor: Colors.blue,
              ),
              icon: const Icon(Icons.picture_as_pdf),
              label: const Text("PDFs / Notes", style: TextStyle(fontSize: 20)),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PdfListPage(subject: subject), 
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
