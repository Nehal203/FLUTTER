import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AssignmentDetailPage extends StatefulWidget {
  final Map assignment;

  const AssignmentDetailPage({super.key, required this.assignment});

  @override
  State<AssignmentDetailPage> createState() => _AssignmentDetailPageState();
}

class _AssignmentDetailPageState extends State<AssignmentDetailPage> {
  List submissions = [];

  Future<void> fetchSubmissions() async {
    final response = await http.get(
Uri.parse("http://192.168.1.4:5000/submissions/${widget.assignment["_id"]}")
    );

    if (response.statusCode == 200) {
      setState(() {
        submissions = jsonDecode(response.body);
      });
    }
  }

  Future<void> uploadSubmission(
      BuildContext context, String enrollment, String name, String file) async {
    final response = await http.post(
Uri.parse("http://192.168.1.4:5000/submissions"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "assignmentId": widget.assignment["_id"],
        "enrollment": enrollment,
        "name": name,
        "file": file,
      }),
    );

    if (response.statusCode == 200) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("✅ Assignment uploaded successfully"),
          backgroundColor: Colors.green,
        ),
      );
      fetchSubmissions(); 
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("❌ Upload failed"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  /// ✅ Upload Dialog
  void _openUploadDialog(BuildContext context) {
    final TextEditingController enrollmentController = TextEditingController();
    final TextEditingController nameController = TextEditingController();
    String? pickedFile;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text("Upload Assignment"),
              content: SingleChildScrollView(
                child: Column(
                  children: [
                    TextField(
                      controller: enrollmentController,
                      decoration: const InputDecoration(
                        labelText: "Enrollment Number",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: "Name",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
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
                    if (enrollmentController.text.isNotEmpty &&
                        nameController.text.isNotEmpty &&
                        pickedFile != null) {
                      uploadSubmission(
                        context,
                        enrollmentController.text,
                        nameController.text,
                        pickedFile!,
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content:
                              Text("⚠️ Please fill all fields & select file"),
                        ),
                      );
                    }
                  },
                  child: const Text("Upload"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    fetchSubmissions();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.assignment["title"] ?? "Assignment",
            style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.red,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              margin: const EdgeInsets.only(bottom: 16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.assignment["title"] ?? "",
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.assignment["subject"] ?? "",
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Due Date: ${widget.assignment["due"]}",
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                    Text(
                      "File: ${widget.assignment["file"]}",
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 10),

            const Text("Submissions:",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),

            Expanded(
              child: submissions.isEmpty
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
                          child: ListTile(
                            leading: const Icon(Icons.person, color: Colors.red),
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
            ),

            const SizedBox(height: 10),

            Center(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () => _openUploadDialog(context),
                icon: const Icon(Icons.upload_file),
                label: const Text(
                  "Upload Your Assignment",
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
