import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class StudentEventsPage extends StatefulWidget {
  @override
  _StudentEventsPageState createState() => _StudentEventsPageState();
}

class _StudentEventsPageState extends State<StudentEventsPage> {
  List events = [];

  Future<void> fetchEvents() async {
    try {
      final res = await http.get(Uri.parse("http://192.168.1.4:5000/events"));
      if (res.statusCode == 200) {
        setState(() {
          events = json.decode(res.body);
        });
      }
    } catch (e) {
      print("Error fetching events: $e");
    }
  }

  @override
  void initState() {
    super.initState();
    fetchEvents();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Events", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.red,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: events.isEmpty
          ? const Center(child: Text("No events available"))
          : ListView.builder(
              itemCount: events.length,
              itemBuilder: (context, index) {
                final e = events[index];
                return Card(
                  margin: const EdgeInsets.all(10),
                  child: ListTile(
                    leading: const Icon(Icons.event, color: Colors.red),
                    title: Text(e["title"]),
                    subtitle: Text("${e["description"]}\nDate: ${e["date"]}"),
                  ),
                );
              },
            ),
    );
  }
}
