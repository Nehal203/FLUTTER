import 'package:flutter/material.dart';
import 'student_courses.dart';
import 'student_fees.dart';
import 'student_events.dart';
import 'student_timetable.dart';
import 'profile_page.dart';

class StudentHomePage extends StatelessWidget {
  final List<Map<String, dynamic>> studentMenu = [
    {
      "title": "My Courses",
      "icon": Icons.book,
      "color": Colors.red,
      "page": StudentCoursesPage(),
    },
    {
      "title": "Fees",
      "icon": Icons.attach_money,
      "color": Colors.blue,
      "page": StudentFeesPage(),
    },
    {
      "title": "Event",
      "icon": Icons.event,
      "color": Colors.grey,
      "page": StudentEventsPage(),
    },
    {
      "title": "Timetable",
      "icon": Icons.calendar_today,
      "color": Colors.orange,
      "page": StudentTimetablePage(),
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
  title: const Text(
    "Academia - Student",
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
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.account_circle, size: 80, color: Colors.white),
                  SizedBox(height: 10),
                  Text(
                    "Student Name",
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text("Profile"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ProfilePage()),
                );
              },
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
            const Text(
              "Where Practice Meets Theory",
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: studentMenu.length,
                itemBuilder: (context, index) {
                  return DashboardButton(
                    title: studentMenu[index]["title"],
                    icon: studentMenu[index]["icon"],
                    color: studentMenu[index]["color"],
                    page: studentMenu[index]["page"],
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

  const DashboardButton({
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
            MaterialPageRoute(builder: (context) => page),
          );
        },
      ),
    );
  }
}
