import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

const String baseUrl = "http://192.168.1.4:5000";

class StudentNotificationsPage extends StatefulWidget {
  @override
  _StudentNotificationsPageState createState() => _StudentNotificationsPageState();
}

class _StudentNotificationsPageState extends State<StudentNotificationsPage> {
  List notifications = [];
  bool isLoading = true;
  String? errorText;

  Future<void> fetchNotifications() async {
    setState(() {
      isLoading = true;
      errorText = null;
    });
    try {
      final resp = await http.get(Uri.parse("$baseUrl/notifications"));
      if (resp.statusCode == 200) {
        setState(() {
          notifications = jsonDecode(resp.body);
          isLoading = false;
        });
      } else {
        setState(() {
          errorText = "Server error: ${resp.statusCode} ${resp.body}";
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorText = "Network error: $e";
        isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    fetchNotifications();
  }

  @override
  Widget build(BuildContext context) {
    final body = isLoading
        ? const Center(child: CircularProgressIndicator())
        : errorText != null
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    errorText!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              )
            : notifications.isEmpty
                ? const Center(child: Text("No new notifications"))
                : ListView.builder(
                    itemCount: notifications.length,
                    itemBuilder: (context, index) {
                      final n = notifications[index];
                      return Card(
                        margin: const EdgeInsets.all(10),
                        child: ListTile(
                          leading: const Icon(Icons.notifications_active, color: Colors.red),
                          title: Text(n["message"] ?? ""),
                          subtitle: Text("Due: ${n["due"] ?? "-"}"),
                        ),
                      );
                    },
                  );

    return Scaffold(
      appBar: AppBar(
  title: const Text(
    "Notifications",
    style: TextStyle(color: Colors.white), 
  ),
  backgroundColor: Colors.red,
  iconTheme: const IconThemeData(color: Colors.white), 
),

      body: RefreshIndicator(
        onRefresh: fetchNotifications,
        child: body is ListView ? body : ListView(children: [SizedBox(height: 300, child: body)]),
      ),
    );
  }
}
