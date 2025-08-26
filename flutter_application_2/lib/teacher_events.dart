import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:intl/intl.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Teacher Events',
      theme: ThemeData(
        primarySwatch: Colors.green,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: TeacherEventsPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class TeacherEventsPage extends StatefulWidget {
  @override
  _TeacherEventsPageState createState() => _TeacherEventsPageState();
}

class _TeacherEventsPageState extends State<TeacherEventsPage> {
  List events = [];
  bool isLoading = true;
  bool isAdding = false;
  String errorMessage = '';

  /// Load saved events from SharedPreferences
  Future<void> loadSavedEvents() async {
    final prefs = await SharedPreferences.getInstance();
    final String? savedData = prefs.getString('events');

    if (savedData != null) {
      setState(() {
        events = json.decode(savedData);
      });
    }
  }

  /// Save events to SharedPreferences
  Future<void> saveEvents() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('events', json.encode(events));
  }

  Future<void> fetchEvents() async {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      await Future.delayed(Duration(milliseconds: 800));

      await loadSavedEvents();

      setState(() {
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = "Error fetching events: Please check your connection";
        isLoading = false;
      });
    }
  }

  Future<void> addEvent(String title, String description, String date) async {
    setState(() {
      isAdding = true;
      errorMessage = '';
    });

    try {
      await Future.delayed(Duration(seconds: 1));
      setState(() {
        events.insert(0, {
          "id": DateTime.now().millisecondsSinceEpoch.toString(),
          "title": title,
          "description": description,
          "date": date,
        });
        isAdding = false;
      });

      await saveEvents();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Event added successfully'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      setState(() {
        errorMessage = "Error adding event: Please try again";
        isAdding = false;
      });
      rethrow;
    }
  }

  void showAddEventDialog() {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    final dateController = TextEditingController();
    DateTime? selectedDate;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: Text(
                "Add New Event",
                style: TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleController,
                      decoration: InputDecoration(
                        labelText: "Event Name",
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.title),
                      ),
                    ),
                    SizedBox(height: 16),
                    TextField(
                      controller: descController,
                      decoration: InputDecoration(
                        labelText: "Description",
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.description),
                      ),
                      maxLines: 3,
                    ),
                    SizedBox(height: 16),
                    InkWell(
                      onTap: () async {
                        final DateTime? picked = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) {
                          final formattedDate =
                              DateFormat('dd-MM-yyyy').format(picked);
                          dateController.text = formattedDate;
                          selectedDate = picked;
                          setStateDialog(() {});
                        }
                      },
                      child: IgnorePointer(
                        child: TextField(
                          controller: dateController,
                          decoration: InputDecoration(
                            labelText: "Event Date",
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.calendar_today),
                          ),
                        ),
                      ),
                    ),
                    if (errorMessage.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: Text(
                          errorMessage,
                          style: TextStyle(color: Colors.red, fontSize: 14),
                        ),
                      ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  child: Text("Cancel", style: TextStyle(color: Colors.grey)),
                  onPressed: isAdding ? null : () => Navigator.pop(context),
                ),
                ElevatedButton(
                  child: isAdding
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation(Colors.white),
                          ),
                        )
                      : Text("Save Event"),
                  onPressed: isAdding
                      ? null
                      : () async {
                          if (titleController.text.isEmpty ||
                              dateController.text.isEmpty) {
                            setStateDialog(() {
                              errorMessage =
                                  "Please fill in all required fields";
                            });
                            return;
                          }

                          try {
                            await addEvent(
                              titleController.text,
                              descController.text,
                              dateController.text,
                            );
                            Navigator.pop(context);
                          } catch (e) {
                            setStateDialog(() {
                              errorMessage =
                                  "Failed to save event. Please try again.";
                            });
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            );
          },
        );
      },
    ).then((_) {
      setState(() {
        errorMessage = '';
      });
    });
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
        title: Text(
          "School Events",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.green[700],
        iconTheme: IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: fetchEvents,
            tooltip: "Refresh events",
          ),
        ],
      ),
      body: Container(
        color: Colors.grey[50],
        child: isLoading
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation(Colors.green),
                    ),
                    SizedBox(height: 16),
                    Text(
                      "Loading events...",
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              )
            : errorMessage.isNotEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline, size: 64, color: Colors.red),
                        SizedBox(height: 16),
                        Text(
                          errorMessage,
                          style: TextStyle(color: Colors.red, fontSize: 16),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: fetchEvents,
                          child: Text("Retry"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  )
                : events.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.event_note,
                                size: 64, color: Colors.grey),
                            SizedBox(height: 16),
                            Text(
                              "No events scheduled",
                              style:
                                  TextStyle(fontSize: 18, color: Colors.grey),
                            ),
                            SizedBox(height: 8),
                            Text(
                              "Tap the + button to add your first event",
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: events.length,
                        itemBuilder: (context, index) {
                          final event = events[index];
                          return Container(
                            margin: EdgeInsets.fromLTRB(
                              16,
                              index == 0 ? 16 : 8,
                              16,
                              index == events.length - 1 ? 16 : 8,
                            ),
                            child: Card(
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: ListTile(
                                contentPadding: EdgeInsets.all(16),
                                leading: Container(
                                  width: 60,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    color: Colors.green[50],
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    Icons.event,
                                    color: Colors.green,
                                    size: 30,
                                  ),
                                ),
                                title: Text(
                                  event["title"],
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(height: 8),
                                    if (event["description"] != null &&
                                        event["description"].isNotEmpty)
                                      Text(
                                        event["description"],
                                        style:
                                            TextStyle(color: Colors.grey[700]),
                                      ),
                                    SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.calendar_today,
                                          size: 16,
                                          color: Colors.green,
                                        ),
                                        SizedBox(width: 4),
                                        Text(
                                          "Date: ${event["date"]}",
                                          style:
                                              TextStyle(color: Colors.grey),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                trailing: Icon(Icons.chevron_right,
                                    color: Colors.grey),
                                onTap: () {
                                  // Handle event tap
                                },
                              ),
                            ),
                          );
                        },
                      ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: showAddEventDialog,
        child: Icon(Icons.add),
        backgroundColor: Colors.green,
        tooltip: "Add new event",
      ),
    );
  }
}
