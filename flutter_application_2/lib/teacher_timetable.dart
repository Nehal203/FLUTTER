import 'package:flutter/material.dart';

class TeacherTimetablePage extends StatelessWidget {
  final List<Map<String, String>> timetable = [
    {"day": "Monday", "class": "B.Tech CSE - DBMS (10:00 AM)"},
    {"day": "Tuesday", "class": "MBA - Marketing (12:00 PM)"},
    {"day": "Wednesday", "class": "MCA - Java (2:00 PM)"},
    {"day": "Thursday", "class": "BBA - HRM (11:00 AM)"},
    {"day": "Friday", "class": "B.Tech CSE - AI (9:00 AM)"},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
appBar: AppBar(
  title: const Text(
    "Timetable",
    style: TextStyle(color: Colors.white), 
  ),
  backgroundColor: Colors.teal,
  iconTheme: const IconThemeData(color: Colors.white), 
),
      body: ListView.builder(
        itemCount: timetable.length,
        itemBuilder: (context, index) {
          return Card(
            margin: EdgeInsets.all(10),
            child: ListTile(
              leading: Icon(Icons.schedule, color: Colors.teal),
              title: Text(timetable[index]["day"]!),
              subtitle: Text(timetable[index]["class"]!),
            ),
          );
        },
      ),
    );
  }
}
