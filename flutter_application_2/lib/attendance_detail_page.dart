import 'package:flutter/material.dart';

class AttendanceDetailPage extends StatefulWidget {
  const AttendanceDetailPage({super.key});

  @override
  State<AttendanceDetailPage> createState() => _AttendanceDetailPageState();
}

class _AttendanceDetailPageState extends State<AttendanceDetailPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<Map<String, dynamic>> subjectWiseAttendance = [
    {
      "course": "Software Engineering",
      "total": 11,
      "present": 8,
    },
    {
      "course": "Software Engineering Laboratory",
      "total": 15,
      "present": 14,
    },
    {
      "course": "Formal Language & Automata Theory",
      "total": 43,
      "present": 38,
    },
    {
      "course": "Quant, and Reasoning",
      "total": 42,
      "present": 32,
    },
    {
      "course": "Enterprise Programming",
      "total": 18,
      "present": 18,
    },
    {
      "course": "Enterprise Programming Laboratory",
      "total": 13,
      "present": 13,
    },
    {
      "course": "Design and Analysis of Algorithms",
      "total": 49,
      "present": 36,
    },
    {
      "course": "Azure Fundamentals",
      "total": 30,
      "present": 22,
    },
  ];

  final List<Map<String, dynamic>> dayWiseAttendance = [
    {
      "date": "12-Oct-23",
      "slots": ["A", "A", "-", "-", "-"]
    },
    {
      "date": "10-Oct-23",
      "slots": ["P", "-", "-", "-", "-"]
    },
    {
      "date": "09-Oct-23",
      "slots": ["A", "A", "-", "-", "-"]
    },
    {
      "date": "05-Oct-23",
      "slots": ["P", "P", "-", "-", "-"]
    },
    {
      "date": "04-Oct-23",
      "slots": ["P", "P", "P", "-", "-"]
    },
    {
      "date": "03-Oct-23",
      "slots": ["P", "P", "P", "-", "-"]
    },
    {
      "date": "29-Sep-23",
      "slots": ["A", "P", "-", "-", "-"]
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Attendance Detail",
            style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.red,
        iconTheme: const IconThemeData(color: Colors.white),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.grey,
          tabs: const [
            Tab(text: "Subject Wise"),
            Tab(text: "Day Wise"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: subjectWiseAttendance.length,
            itemBuilder: (context, index) {
              final subject = subjectWiseAttendance[index];
              final total = subject["total"] as int;
              final present = subject["present"] as int;
              final percentage = (present / total) * 100;

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: ListTile(
                  title: Text(subject["course"]),
                  subtitle: Text("Total: $total | Present: $present"),
                  trailing: Text(
                    "${percentage.toStringAsFixed(2)}%",
                    style: TextStyle(
                      color: percentage < 75 ? Colors.red : Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            },
          ),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columnSpacing: 16,
              headingRowColor: MaterialStateProperty.all(Colors.grey[300]),
              columns: const [
                DataColumn(label: Text("Date")),
                DataColumn(label: Text("Slot 1")),
                DataColumn(label: Text("Slot 2")),
                DataColumn(label: Text("Slot 3")),
                DataColumn(label: Text("Slot 4")),
                DataColumn(label: Text("Slot 5")),
              ],
              rows: dayWiseAttendance.map((day) {
                return DataRow(cells: [
                  DataCell(Text(day["date"])),
                  ...day["slots"].map<DataCell>((slot) {
                    return DataCell(Text(
                      slot,
                      style: TextStyle(
                        color: slot == "P"
                            ? Colors.green
                            : slot == "A"
                                ? Colors.red
                                : Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ));
                  }).toList()
                ]);
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
