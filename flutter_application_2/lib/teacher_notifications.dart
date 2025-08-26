import 'package:flutter/material.dart';

class TeacherNotificationsPage extends StatelessWidget {
  final List<String> notifications = [
    "New Assignment submission pending",
    "Meeting scheduled for 20th Aug",
    "Result uploading deadline 30th Aug",
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
appBar: AppBar(
  title: const Text(
    "Notifications",
    style: TextStyle(color: Colors.white), 
  ),
  backgroundColor: Colors.purple,
  iconTheme: const IconThemeData(color: Colors.white), 
),
      body: ListView.builder(
        itemCount: notifications.length,
        itemBuilder: (context, index) {
          return Card(
            margin: EdgeInsets.all(10),
            child: ListTile(
              leading: Icon(Icons.notifications, color: Colors.purple),
              title: Text(notifications[index]),
            ),
          );
        },
      ),
    );
  }
}
