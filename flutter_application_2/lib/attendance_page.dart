import 'package:flutter/material.dart';
import 'attendance_detail_page.dart';

class AttendancePage extends StatelessWidget {
  final Map<String, String> course;

  const AttendancePage({super.key, required this.course});

  final Map<String, Map<String, dynamic>> attendanceData = const {
    "B.Tech 1 Sem": {
      "semester": "Sem-1",
      "year": "A.Y. 2023-24",
      "percentage": 82.00,
    },
    "B.Tech 2 Sem": {
      "semester": "Sem-2",
      "year": "A.Y. 2023-24",
      "percentage": 87.04,
    },
    "B.Tech 7 Sem": {
      "semester": "Sem-7",
      "year": "A.Y. 2024-25",
      "percentage": 64.86,
    },
    "MBA 1 Sem": {
      "semester": "Sem-1",
      "year": "A.Y. 2023-24",
      "percentage": 75.50,
    },
  };

  @override
  Widget build(BuildContext context) {
    final title = course["title"] ?? "Course";
    final data = attendanceData[title];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Attendance",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.red,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: data == null
          ? const Center(
              child: Text("Attendance data not available"),
            )
          : Padding(
              padding: const EdgeInsets.all(12),
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AttendanceDetailPage(),
                    ),
                  );
                },
                child: Card(
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.black,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    data["semester"],
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  data["year"],
                                  style: const TextStyle(fontSize: 14),
                                ),
                              ],
                            ),
                            const Text(
                              "Attendance",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            )
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Progress bar
                        LinearProgressIndicator(
                          value: (data["percentage"] as double) / 100,
                          color: (data["percentage"] as double) < 75
                              ? Colors.red
                              : Colors.green,
                          backgroundColor: Colors.grey[300],
                          minHeight: 8,
                        ),
                        const SizedBox(height: 8),

                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            "${data["percentage"].toStringAsFixed(2)}%",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: (data["percentage"] as double) < 75
                                  ? Colors.red
                                  : Colors.green,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            "View Details →",
                            style: TextStyle(
                                color: Colors.blue,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
