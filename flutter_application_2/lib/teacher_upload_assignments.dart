import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'teacher_submissions_page.dart';

const String baseUrl = "http://192.168.1.4:5000";

class TeacherUploadAssignmentsPage extends StatefulWidget {
  @override
  _TeacherUploadAssignmentsPageState createState() =>
      _TeacherUploadAssignmentsPageState();
}

class _TeacherUploadAssignmentsPageState
    extends State<TeacherUploadAssignmentsPage> {
  List assignments = [];

  @override
  void initState() {
    super.initState();
    fetchAssignments();
  }

  Future<void> uploadAssignment(Map<String, String> assignment) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/assignments"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(assignment),
      );

      if (response.statusCode == 200) {
        fetchAssignments();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Assignment uploaded & students notified")),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Upload failed: ${response.body}")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Network error: $e")),
      );
    }
  }

  Future<void> fetchAssignments() async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/assignments"));
      if (response.statusCode == 200) {
        setState(() {
          assignments = jsonDecode(response.body);
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Fetch failed: ${response.body}")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Network error: $e")),
      );
    }
  }

  void _addAssignmentDialog() {
    final titleController = TextEditingController();
    final subjectController = TextEditingController();
    final dueDateController = TextEditingController();
    String? pickedFile;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text("Add New Assignment"),
              content: SingleChildScrollView(
                child: Column(
                  children: [
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: "Assignment Title",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: subjectController,
                      decoration: const InputDecoration(
                        labelText: "Subject Name",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: dueDateController,
                      decoration: const InputDecoration(
                        labelText: "Due Date (e.g. 10 Sep 2025)",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 15),
                    ElevatedButton.icon(
                      onPressed: () async {
                        FilePickerResult? result =
                            await FilePicker.platform.pickFiles(
                          type: FileType.custom,
                          allowedExtensions: ['pdf'],
                        );
                        if (result != null) {
                          setStateDialog(() {
                            pickedFile = result.files.single.name;
                          });
                        }
                      },
                      icon: const Icon(Icons.attach_file),
                      label: Text(
                        pickedFile == null ? "Select PDF File" : pickedFile!,
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (titleController.text.isNotEmpty &&
                        subjectController.text.isNotEmpty &&
                        dueDateController.text.isNotEmpty &&
                        pickedFile != null) {
                      uploadAssignment({
                        "title": titleController.text,
                        "subject": subjectController.text,
                        "due": dueDateController.text,
                        "file": pickedFile!,
                      });
                      Navigator.pop(context);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Please fill all fields & select PDF"),
                        ),
                      );
                    }
                  },
                  child: const Text("Add"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
  title: const Text(
    "Upload Assignments",
    style: TextStyle(color: Colors.white), 
  ),
  backgroundColor: Colors.blue,
  iconTheme: const IconThemeData(color: Colors.white), 
  actions: [
    IconButton(
      icon: const Icon(Icons.add, color: Colors.white), 
      onPressed: _addAssignmentDialog,
    ),
  ],
),

      body: assignments.isEmpty
          ? const Center(child: Text("No assignments yet"))
          : ListView.builder(
              itemCount: assignments.length,
              itemBuilder: (context, index) {
                final assignment = assignments[index];
                return Card(
                  margin: const EdgeInsets.all(10),
                  child: ListTile(
                    leading: const Icon(Icons.upload_file, color: Colors.blue),
                    title: Text("${assignment["title"]} - ${assignment["subject"]}"),
                    subtitle: Text("Due: ${assignment["due"]}\nFile: ${assignment["file"]}"),
                    trailing: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => TeacherSubmissionsPage(assignment: assignment),
                          ),
                        );
                      },
                      child: const Text("View Submissions"),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
