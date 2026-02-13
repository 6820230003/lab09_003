import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';


class Showbook extends StatefulWidget {
  const Showbook({super.key});

  @override
  State<Showbook> createState() => _ShowbookState();
}

class _ShowbookState extends State<Showbook> {
  int? userid;
  String? username;
  String? role;
  String? accessToken;
  String? refreshToken;

  Future<void> loadData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    setState(() {
      userid = prefs.getInt('id') ?? -1;
      username = prefs.getString('username') ?? "No username.";
      role = prefs.getString('role') ?? "No role.";
      accessToken = prefs.getString('accessToken') ?? "No access.";
      refreshToken = prefs.getString('refreshToken')?? "No refresh.";
    });

  }

  @override
  void initState() {
    super.initState();
    loadData();
  }

  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Show Books"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Center(
        child: Column(
          children: [
            Text("หน้าแสดงรายการหนังสือ"),
            Text("$username $userid $role"),
            SizedBox(height: 24,),
            Text("$accessToken"),
            SizedBox(height: 24,),
            Text("$refreshToken"),
          ],
        ),
      ),
    );
  }
}