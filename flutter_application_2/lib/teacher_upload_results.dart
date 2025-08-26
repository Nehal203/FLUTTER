import 'package:flutter/material.dart';

class TeacherUploadResultsPage extends StatelessWidget {
  final List<String> results = [
    "B.Tech CSE - Mid Term",
    "MBA - Internal Assessment",
    "BBA - Final Exam",
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
appBar: AppBar(
  title: const Text(
    "Upload Results",
    style: TextStyle(color: Colors.white),
  ),
  backgroundColor: Colors.orange,
  iconTheme: const IconThemeData(color: Colors.white), 
),
      body: ListView.builder(
        itemCount: results.length,
        itemBuilder: (context, index) {
          return Card(
            margin: EdgeInsets.all(10),
            child: ListTile(
              leading: Icon(Icons.assessment, color: Colors.orange),
              title: Text(results[index]),
              trailing: ElevatedButton(
                onPressed: () {},
                child: Text("Upload"),
              ),
            ),
          );
        },
      ),
    );
  }
}
