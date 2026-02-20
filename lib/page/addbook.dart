import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class Addbook extends StatefulWidget {
  const Addbook({super.key});

  @override
  State<Addbook> createState() => _AddbookState();
}

class _AddbookState extends State<Addbook> {
  // 1. เพิ่ม Controller ให้ครบ 3 ช่อง
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _authorController = TextEditingController();
  final TextEditingController _yearController = TextEditingController();
  
  final _formKey = GlobalKey<FormState>();
  bool _isSaving = false;

  // 2. ฟังก์ชันส่งข้อมูลไปยัง API
  Future<void> saveBook() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    var url = Uri.parse("http://10.0.2.2:4000/api/books/");
    
    final prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('accessToken');

    try {
      var response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          HttpHeaders.authorizationHeader: "Bearer $token",
        },
  // ในไฟล์ addbook.dart
body: jsonEncode({
  "title": _titleController.text,
  "author": _authorController.text,
  "published_year": int.parse(_yearController.text), // เปลี่ยนจาก "year" เป็น "published_year"
}),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('บันทึกข้อมูลเรียบร้อยแล้ว')),
          );
          Navigator.pop(context, true); 
        }
      } else {
        throw Exception("ไม่สามารถบันทึกได้ (${response.statusCode})");
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('เกิดข้อผิดพลาด: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("เพิ่มหนังสือใหม่"),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              const Icon(Icons.library_add, size: 80, color: Colors.indigo),
              const SizedBox(height: 20),
              
              // ช่องที่ 1: ชื่อหนังสือ
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: "ชื่อหนังสือ",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  prefixIcon: const Icon(Icons.book),
                ),
                validator: (value) => (value == null || value.isEmpty) ? 'กรุณากรอกชื่อหนังสือ' : null,
              ),
              const SizedBox(height: 15),

              // ช่องที่ 2: ชื่อผู้แต่ง
              TextFormField(
                controller: _authorController,
                decoration: InputDecoration(
                  labelText: "ชื่อผู้แต่ง",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  prefixIcon: const Icon(Icons.person),
                ),
                validator: (value) => (value == null || value.isEmpty) ? 'กรุณากรอกชื่อผู้แต่ง' : null,
              ),
              const SizedBox(height: 15),

              // ช่องที่ 3: ปีที่พิมพ์
              TextFormField(
                controller: _yearController,
                keyboardType: TextInputType.number, // แป้นพิมพ์ตัวเลข
                decoration: InputDecoration(
                  labelText: "ปีที่พิมพ์ (ค.ศ.)",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  prefixIcon: const Icon(Icons.calendar_today),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'กรุณากรอกปีที่พิมพ์';
                  if (int.tryParse(value) == null) return 'กรุณากรอกเป็นตัวเลขปี';
                  return null;
                },
              ),
              const SizedBox(height: 30),

              // ปุ่มบันทึก
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : saveBook,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: _isSaving 
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("บันทึกข้อมูล", style: TextStyle(fontSize: 18, color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _yearController.dispose();
    super.dispose();
  }
}