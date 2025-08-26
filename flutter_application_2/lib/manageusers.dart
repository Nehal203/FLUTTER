import 'package:flutter/material.dart';

class ManageUsersPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Manage Users"),
        backgroundColor: Colors.red,
      ),
      body: Center(
        child: Text(
          "Here you can manage users!",
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}
