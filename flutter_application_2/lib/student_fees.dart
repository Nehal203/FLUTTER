import 'package:flutter/material.dart';

class StudentFeesPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Fees",
          style: TextStyle(color: Colors.white), 
        ),
        backgroundColor: Colors.red,
        iconTheme: const IconThemeData(color: Colors.white), 
      ),
      body: const Center(
        child: Text("Fees Details will be shown here."),
      ),
    );
  }
}
