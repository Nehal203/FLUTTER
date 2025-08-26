import 'package:flutter/material.dart';
import 'teacher_courses.dart';
import 'teacher_events.dart';
import 'teacher_upload_results.dart';
import 'teacher_notifications.dart';
import 'teacher_timetable.dart';

class TeacherHomePage extends StatelessWidget {
  final List<Map<String, dynamic>> teacherMenu = [
    {"title": "My Courses", "icon": Icons.book, "color": Colors.red, "page": TeacherCoursesPage()},
    {"title": "Events", "icon": Icons.event, "color": Colors.green, "page": TeacherEventsPage()},
    {"title": "Upload Results", "icon": Icons.assessment, "color": Colors.orange, "page": TeacherUploadResultsPage()},
    {"title": "Notifications", "icon": Icons.notifications, "color": Colors.purple, "page": TeacherNotificationsPage()},
    {"title": "Timetable", "icon": Icons.schedule, "color": Colors.teal, "page": TeacherTimetablePage()},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
  title: const Text(
    "Teacher Dashboard",
    style: TextStyle(color: Colors.white),
  ),
  backgroundColor: Colors.red,
  iconTheme: const IconThemeData(color: Colors.white), 
),

      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Colors.red),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Icon(Icons.person, size: 60, color: Colors.white),
                  SizedBox(height: 10),
                  Text("Teacher Name",
                      style: TextStyle(color: Colors.white, fontSize: 18)),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text("Profile"),
              onTap: () {},
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text("Settings"),
              onTap: () {},
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text("Logout"),
              onTap: () {
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Image.asset("assets/pcte_logo.png", height: 70),
            const Text("Where Practice Meets Theory",
                style: TextStyle(fontStyle: FontStyle.italic)),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: teacherMenu.length,
                itemBuilder: (context, index) {
                  return DashboardButton(
                    title: teacherMenu[index]["title"],
                    icon: teacherMenu[index]["icon"],
                    color: teacherMenu[index]["color"],
                    page: teacherMenu[index]["page"],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DashboardButton extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final Widget page;

  DashboardButton({
    required this.title,
    required this.icon,
    required this.color,
    required this.page,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Icon(icon, color: Colors.white),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => page),
          );
        },
      ),
    );
  }
}
