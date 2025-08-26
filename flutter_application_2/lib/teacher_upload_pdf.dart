import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;

class TeacherUploadPDFPage extends StatefulWidget {
  const TeacherUploadPDFPage({super.key});

  @override
  State<TeacherUploadPDFPage> createState() => _TeacherUploadPDFPageState();
}

class _TeacherUploadPDFPageState extends State<TeacherUploadPDFPage> {
  List<Map<String, dynamic>> uploadedPDFs = [];
  final String baseUrl = "http://192.168.1.4:5000";

  @override
  void initState() {
    super.initState();
    fetchUploadedPDFs();
  }

  Future<void> fetchUploadedPDFs() async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/pdfs'));
      if (res.statusCode == 200) {
        final List<dynamic> data = jsonDecode(res.body);
        setState(() {
          uploadedPDFs = List<Map<String, dynamic>>.from(data);
        });
      } else {
        print("Failed to load PDFs: ${res.body}");
      }
    } catch (e) {
      print("Error fetching PDFs: $e");
    }
  }

  Future<void> pickPDF() async {
    final result = await FilePicker.platform.pickFiles(
        type: FileType.custom, allowedExtensions: ['pdf']);

    if (result != null && result.files.single.path != null) {
      final filePath = result.files.single.path!;
      final fileName = result.files.single.name;

      String? title;
      String? subject;

      await showDialog(
        context: context,
        builder: (context) {
          final titleController = TextEditingController();
          final subjectController = TextEditingController();
          return AlertDialog(
            title: const Text("Enter PDF Info"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: "Title"),
                ),
                TextField(
                  controller: subjectController,
                  decoration: const InputDecoration(labelText: "Subject"),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  title = titleController.text.trim();
                  subject = subjectController.text.trim();
                  Navigator.of(context).pop();
                },
                child: const Text("Upload"),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text("Cancel"),
              ),
            ],
          );
        },
      );

      if (title == null ||
          subject == null ||
          title!.isEmpty ||
          subject!.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Upload cancelled or fields empty")),
        );
        return;
      }

      var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/upload'));
      request.fields['title'] = title!;
      request.fields['subject'] = subject!;
      request.files.add(await http.MultipartFile.fromPath('pdf', filePath));

      try {
        final streamedResponse = await request.send();
        final response = await http.Response.fromStream(streamedResponse);

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);

          setState(() {
            uploadedPDFs.insert(0, data['data']); 
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Uploaded $fileName successfully")),
          );

          fetchUploadedPDFs();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Upload failed: ${response.body}")),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
  title: const Text(
    "Upload / View PDFs",
    style: TextStyle(color: Colors.white), 
  ),
  backgroundColor: Colors.deepPurple,
  iconTheme: const IconThemeData(color: Colors.white),
),

      body: Column(
        children: [
          Expanded(
            child: uploadedPDFs.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.picture_as_pdf, size: 80, color: Colors.red),
                        SizedBox(height: 20),
                        Text("No PDFs uploaded yet",
                            style: TextStyle(fontSize: 20)),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: uploadedPDFs.length,
                    itemBuilder: (context, index) {
                      final item = uploadedPDFs[index];
                      final fileUrl = "$baseUrl/uploads/${item['file']}";
                      return ListTile(
                        leading:
                            const Icon(Icons.picture_as_pdf, color: Colors.red),
                        title: Text(item['title']),
                        subtitle: Text(item['subject']),
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text("Opening: ${item['title']}")),
                          );
                        },
                      );
                    },
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                backgroundColor: Colors.deepPurple,
              ),
              icon: const Icon(Icons.upload_file),
              label: const Text("Upload PDF", style: TextStyle(fontSize: 18)),
              onPressed: pickPDF,
            ),
          ),
        ],
      ),
    );
  }
}
