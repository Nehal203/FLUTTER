import 'package:flutter/material.dart';

class StudentTimetablePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Timetable",
          style: TextStyle(color: Colors.white), 
        ),
        backgroundColor: Colors.red,
        iconTheme: const IconThemeData(color: Colors.white), 
      ),
      body: const Center(child: Text("Timetable will be shown here.")),
    );
  }
}
