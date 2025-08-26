import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'assignment_page_new.dart';

class SyllabusPage extends StatefulWidget {
  final Map<String, String> course;

  const SyllabusPage({super.key, required this.course});

  @override
  _SyllabusPageState createState() => _SyllabusPageState();
}

class _SyllabusPageState extends State<SyllabusPage> {
  List<Map<String, String>> syllabusList = [];

  @override
  void initState() {
    super.initState();
    _loadSyllabus();
  }

  void _loadSyllabus() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('syllabus_${widget.course["title"]}');
    if (data != null) {
      setState(() {
        syllabusList = List<Map<String, String>>.from(
          (json.decode(data) as List<dynamic>).map(
            (e) => Map<String, String>.from(e),
          ),
        );
      });
    }
  }

  void _saveSyllabus() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString(
      'syllabus_${widget.course["title"]}',
      json.encode(syllabusList),
    );
  }

  void _addSubjectDialog() {
    final subjectController = TextEditingController();
    final codeController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Add Subject"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: subjectController,
                decoration: const InputDecoration(
                  labelText: "Subject Name",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: codeController,
                decoration: const InputDecoration(
                  labelText: "Subject Code",
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                if (subjectController.text.isNotEmpty &&
                    codeController.text.isNotEmpty) {
                  setState(() {
                    syllabusList.add({
                      "name": subjectController.text,
                      "code": codeController.text,
                    });
                  });
                  _saveSyllabus();
                  Navigator.pop(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Please fill all fields")),
                  );
                }
              },
              child: const Text("Add"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.course["title"] ?? "Syllabus";

    return Scaffold(
      appBar: AppBar(
  title: Text(
    "$title - Syllabus",
    style: const TextStyle(color: Colors.white),
  ),
  backgroundColor: Colors.red,
  iconTheme: const IconThemeData(color: Colors.white), 
  actions: [
    IconButton(
      icon: const Icon(Icons.add, color: Colors.white),
      onPressed: _addSubjectDialog,
    ),
  ],
),


      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: syllabusList.isEmpty ? 1 : syllabusList.length,
        itemBuilder: (context, index) {
          if (syllabusList.isEmpty) {
            return const Center(
              child: Text(
                "No subjects added yet",
                style: TextStyle(fontSize: 16),
              ),
            );
          }
          final subject = syllabusList[index];
          return Card(
            elevation: 2,
            margin: const EdgeInsets.symmetric(vertical: 6),
            child: ListTile(
              leading: const Icon(Icons.book, color: Colors.red),
              title: Text(
                subject["name"] ?? "Unknown Subject",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text("Code: ${subject["code"] ?? "N/A"}"),
              trailing: IconButton(
                icon: const Icon(Icons.arrow_forward),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AssignmentPageNew(
                        course: widget.course,
                        subject: subject,
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
