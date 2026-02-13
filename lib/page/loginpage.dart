import 'package:flutter/material.dart';
import 'dart:convert'; 
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart'; 
import 'dart:io'; 
import 'showbook.dart'; 

class Loginpage extends StatefulWidget {
  const Loginpage({super.key});

  @override
  State<Loginpage> createState() => _LoginpageState();
}

class _LoginpageState extends State<Loginpage> {
  final _formKey = GlobalKey<FormState>();
  
  final TextEditingController _username = TextEditingController();
  final TextEditingController _password = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 30.0),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.account_circle, size: 100, color: Colors.blueAccent),
                  const SizedBox(height: 20),
                  const Text("เข้าสู่ระบบ", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 40),

                  TextFormField(
                    controller: _username,
                    decoration: InputDecoration(
                      labelText: 'Username', 
                      prefixIcon: const Icon(Icons.person), 
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                    validator: (value) => value!.isEmpty ? "กรุณากรอก Username" : null,
                  ),
                  const SizedBox(height: 20),

                  TextFormField(
                    controller: _password,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: const Icon(Icons.lock),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                    validator: (value) => value!.isEmpty ? "กรุณากรอกรหัสผ่าน" : null,
                  ),
                  const SizedBox(height: 30),

                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (_formKey.currentState!.validate()) {

                          var json = jsonEncode({
                            "username": _username.text, 
                            "password": _password.text,
                          });

                          var url = Uri.parse(
                            "http://10.0.2.2:4000/api/auth/login",
                          );

                          try {
                            var response = await http.post(
                              url,
                              body: json,
                              headers: {HttpHeaders.contentTypeHeader: 'application/json'},
                            );

                            if (response.statusCode == 200) {
                              print("Login Success: ${response.body}");
                              // ดึงค่าจาก response body
                              var payload = jsonDecode(response.body)['payload'];
                              var accessToken = jsonDecode(response.body)['accessToken'];
                              var refreshToken = jsonDecode(response.body)['refreshToken'];

                              // เก็บค่าไปใน Share pref
                              // id, username, role, access, refresh
                              SharedPreferences prefs = await SharedPreferences.getInstance();
                              await prefs.setInt('id', payload['userId']);
                              await prefs.setString('username', payload['username']);
                              await prefs.setString('role', payload['role']);
                              await prefs.setString('accessToken', accessToken);
                              await prefs.setString('refreshToken', refreshToken);


                              // ไปเปิดหน้า showbook                              
                              if (!mounted) return;
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => const Showbook()),
                              );
                               
                            } else {
                              print("Login Failed: ${response.body}");
                            }
                          } catch (e) {
                            print("Error: $e");
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueAccent,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      ),
                      child: const Text("เข้าสู่ระบบ", style: TextStyle(fontSize: 18)),
                    ),
                  ),
                  
                  TextButton(
                    onPressed: () => print("ไปหน้าลงทะเบียน"),
                    child: const Text("ยังไม่มีบัญชี? ลงทะเบียนที่นี่"),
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