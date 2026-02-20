import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:lab09_003/model/bookmodel.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Editbook extends StatefulWidget {
  final BookModel book;

  const Editbook({super.key, required this.book});

  @override
  State<Editbook> createState() => _EditbookState();
}

class _EditbookState extends State<Editbook> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _authorController;
  late TextEditingController _yearController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.book.title);
    _authorController = TextEditingController(text: widget.book.author);
    _yearController = TextEditingController(text: widget.book.publishedYear.toString());
  }

  Future<void> updateBook() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    var url = Uri.parse("http://10.0.2.2:4000/api/books/${widget.book.id}");
    final prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('accessToken');

    try {
      var response = await http.put(
        url,
        headers: {
          "Content-Type": "application/json",
          HttpHeaders.authorizationHeader: "Bearer $token",
        },
        // แก้ไขตรงนี้: ส่งคีย์ "published_year" ให้ตรงตามที่ระบบ API คาดหวัง
        body: jsonEncode({
          "title": _titleController.text,
          "author": _authorController.text,
          "published_year": int.parse(_yearController.text), 
        }),
      );

      if (response.statusCode == 200) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('แก้ไขข้อมูลเรียบร้อยแล้ว')),
          );
          Navigator.pop(context, true); 
        }
      } else {
        throw Exception("ไม่สามารถแก้ไขได้ (${response.statusCode})");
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
        title: const Text("แก้ไขข้อมูลหนังสือ"),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              const Icon(Icons.edit_note, size: 80, color: Colors.orange),
              const SizedBox(height: 20),
              
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: "ชื่อหนังสือ",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.book),
                ),
                validator: (value) => (value == null || value.isEmpty) ? 'กรุณากรอกชื่อหนังสือ' : null,
              ),
              const SizedBox(height: 15),

              TextFormField(
                controller: _authorController,
                decoration: const InputDecoration(
                  labelText: "ชื่อผู้แต่ง",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) => (value == null || value.isEmpty) ? 'กรุณากรอกชื่อผู้แต่ง' : null,
              ),
              const SizedBox(height: 15),

              TextFormField(
                controller: _yearController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "ปีที่พิมพ์",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.calendar_today),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'กรุณากรอกปี';
                  if (int.tryParse(value) == null) return 'กรุณากรอกเป็นตัวเลข';
                  return null;
                },
              ),
              const SizedBox(height: 30),

              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : updateBook,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: _isSaving 
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("บันทึกการแก้ไข", style: TextStyle(fontSize: 18, color: Colors.white)),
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