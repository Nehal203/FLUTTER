import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class TeacherSubmissionsPage extends StatefulWidget {
  final Map assignment;

  const TeacherSubmissionsPage({super.key, required this.assignment});

  @override
  _TeacherSubmissionsPageState createState() => _TeacherSubmissionsPageState();
}

class _TeacherSubmissionsPageState extends State<TeacherSubmissionsPage> {
  List submissions = [];

  @override
  void initState() {
    super.initState();
    fetchSubmissions();
  }

  Future<void> fetchSubmissions() async {
    final response = await http.get(
      Uri.parse("http://192.168.1.4:5000/submissions/${widget.assignment["_id"]}")
,
    );

    if (response.statusCode == 200) {
      setState(() {
        submissions = jsonDecode(response.body);
      });
    } else {
      print("❌ Failed to fetch submissions");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
  title: Text(
    "Submissions - ${widget.assignment["title"]}",
    style: const TextStyle(color: Colors.white), 
  ),
  backgroundColor: Colors.green,
  iconTheme: const IconThemeData(color: Colors.white), 
),

      body: submissions.isEmpty
          ? const Center(child: Text("No submissions yet"))
          : ListView.builder(
              itemCount: submissions.length,
              itemBuilder: (context, index) {
                final sub = submissions[index];
                String submittedAt = sub["submittedAt"] != null
                    ? DateTime.parse(sub["submittedAt"])
                        .toLocal()
                        .toString()
                    : "";

                return Card(
                  margin: const EdgeInsets.all(10),
                  child: ListTile(
                    leading: const Icon(Icons.person, color: Colors.green),
                    title: Text(sub["name"] ?? ""),
                    subtitle: Text(
                      "Enrollment: ${sub["enrollment"]}\n"
                      "File: ${sub["file"]}\n"
                      "Submitted At: $submittedAt",
                    ),
                  ),
                );
              },
            ),
    );
  }
}
