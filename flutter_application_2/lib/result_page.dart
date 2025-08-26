import 'package:flutter/material.dart';

class ResultPage extends StatelessWidget {
  final Map<String, dynamic> resultData = {
    "CPI": 7.64,
    "SPI": 8.00,
    "currentBacklog": 0,
    "totalBacklog": 0,
    "semesters": [
      {
        "sem": 8,
        "spi": 8.00,
        "bl": 0,
        "subjects": [
          {"name": "Project - 2", "grade": "A+"},
          {"name": "Summer Internship", "grade": "O"},
          {"name": "Machine Learning Laboratory", "grade": "A"},
        ]
      },
      {
        "sem": 7,
        "spi": 8.07,
        "bl": 0,
        "subjects": [
          {"name": "Information & Network Security", "grade": "A"},
          {"name": "INS Laboratory", "grade": "A+"},
          {"name": "Software Testing & QA", "grade": "B+"},
          {"name": "STQA Laboratory", "grade": "O"},
          {"name": "Project - 2", "grade": "A+"},
          {"name": "Summer Internship", "grade": "O"},
          {"name": "Machine Learning Lab", "grade": "A"},
        ]
      },
      {
        "sem": 6,
        "spi": 8.46,
        "bl": 0,
        "subjects": [
          {"name": "Computer Graphics", "grade": "A"},
          {"name": "Operating Systems", "grade": "B+"},
        ]
      },
      {
        "sem": 5,
        "spi": 7.05,
        "bl": 0,
        "subjects": [
          {"name": "Database Management System", "grade": "A+"},
          {"name": "DBMS Lab", "grade": "O"},
        ]
      },
      {
        "sem": 4,
        "spi": 8.00,
        "bl": 0,
        "subjects": [
          {"name": "Java Programming", "grade": "A"},
          {"name": "Java Lab", "grade": "O"},
        ]
      },
      {
        "sem": 3,
        "spi": 7.50,
        "bl": 0,
        "subjects": [
          {"name": "Data Structures", "grade": "B+"},
          {"name": "DS Lab", "grade": "O"},
        ]
      },
      {
        "sem": 2,
        "spi": 6.86,
        "bl": 0,
        "subjects": [
          {"name": "C++ Programming", "grade": "A"},
          {"name": "C++ Lab", "grade": "A+"},
        ]
      },
      {
        "sem": 1,
        "spi": 7.15,
        "bl": 0,
        "subjects": [
          {"name": "C Programming", "grade": "A"},
          {"name": "C Lab", "grade": "O"},
        ]
      },
    ]
  };

  final int currentSem = 4; 

  ResultPage({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> semesters =
        List<Map<String, dynamic>>.from(resultData["semesters"]);

    final semestersToShow = semesters
        .where((sem) => (sem["sem"] as int) <= currentSem)
        .toList()
      ..sort((a, b) => (a["sem"] as int).compareTo(b["sem"] as int));

    return Scaffold(
     appBar: AppBar(
  title: const Text(
    "Results",
    style: TextStyle(color: Colors.white), 
  ),
  backgroundColor: Colors.red,
  iconTheme: const IconThemeData(color: Colors.white), 
),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildSummaryCard("CPI", resultData["CPI"].toString()),
                _buildSummaryCard("SPI", resultData["SPI"].toString()),
                _buildSummaryCard(
                    "Curr. BL", resultData["currentBacklog"].toString()),
                _buildSummaryCard(
                    "Total BL", resultData["totalBacklog"].toString()),
              ],
            ),
            const SizedBox(height: 20),

            Expanded(
              child: ListView.builder(
                itemCount: semestersToShow.length,
                itemBuilder: (context, index) {
                  final sem = semestersToShow[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ExpansionTile(
                      title: Text(
                        "Semester - ${sem["sem"]}",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle:
                          Text("SPI: ${sem["spi"]} | BL: ${sem["bl"]}"),
                      children: [
                        ...List<Map<String, dynamic>>.from(sem["subjects"])
                            .map((sub) {
                          return ListTile(
                            title: Text(sub["name"]),
                            trailing: Text(
                              sub["grade"],
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.red,
                              ),
                            ),
                          );
                        }).toList()
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(String title, String value) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: const EdgeInsets.all(14),
        width: 80,
        child: Column(
          children: [
            Text(
              title,
              style:
                  const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                  fontSize: 16, color: Colors.red, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
