import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class PdfListPage extends StatefulWidget {
  final Map<String, String> subject; 
  const PdfListPage({super.key, required this.subject});

  @override
  State<PdfListPage> createState() => _PdfListPageState();
}

class _PdfListPageState extends State<PdfListPage> {
  final String baseUrl = "http://192.168.1.4:5000";
  List<dynamic> pdfs = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchPdfs();
  }

  Future<void> fetchPdfs() async {
    setState(() => isLoading = true);
    try {
      final response = await http.get(Uri.parse('$baseUrl/pdfs'));
      if (response.statusCode == 200) {
        final allPdfs = jsonDecode(response.body);
        final filtered = allPdfs.where((pdf) {
          final subj = (pdf['subject'] ?? '').toString().toLowerCase();
          return subj == (widget.subject["name"] ?? "").toLowerCase(); 
        }).toList();
        setState(() {
          pdfs = filtered;
          isLoading = false;
        });
      } else {
        setState(() {
          pdfs = [];
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        pdfs = [];
        isLoading = false;
      });
      print("Error fetching PDFs: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final subjectName = widget.subject["name"] ?? "Unknown";

    return Scaffold(
      appBar: AppBar(
  title: Text(
    "$subjectName PDFs",
    style: const TextStyle(color: Colors.white), 
  ),
  backgroundColor: Colors.blue,
  iconTheme: const IconThemeData(color: Colors.white), 
),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : pdfs.isEmpty
              ? Center(
                  child: Text(
                    "No PDFs found for '$subjectName'",
                    style: const TextStyle(fontSize: 18),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: pdfs.length,
                  itemBuilder: (context, index) {
                    final item = pdfs[index];
                    return Card(
                      elevation: 2,
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      child: ListTile(
                        leading: const Icon(Icons.picture_as_pdf,
                            color: Colors.blue),
                        title: Text(item["title"] ?? "Unknown"),
                        subtitle: Text(item["subject"] ?? "N/A"),
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text("${item["title"]} tapped")),
                          );
                        },
                      ),
                    );
                  },
                ),
    );
  }
}
