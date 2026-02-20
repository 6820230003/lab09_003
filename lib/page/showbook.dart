import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:lab09_003/model/bookmodel.dart';
import 'package:lab09_003/page/addbook.dart';
import 'package:lab09_003/page/editbook.dart'; // อย่าลืม import ไฟล์ editbook
import 'package:shared_preferences/shared_preferences.dart';

class Showbook extends StatefulWidget {
  const Showbook({super.key});

  @override
  State<Showbook> createState() => _ShowbookState();
}

class _ShowbookState extends State<Showbook> {
  String? username;
  String? accessToken;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  // โหลดข้อมูล User และ Token จากเครื่อง
  Future<void> loadData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      username = prefs.getString('username') ?? "Guest";
      accessToken = prefs.getString('accessToken');
    });
  }

  // ดึงรายการหนังสือจาก API
  Future<String?> getList() async {
    var url = Uri.parse("http://10.0.2.2:4000/api/books/");
    try {
      var response = await http.get(
        url,
        headers: {HttpHeaders.authorizationHeader: "Bearer $accessToken"},
      );
      if (response.statusCode == 200) {
        return response.body;
      } else {
        throw Exception("Error: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Connection Error: $e");
    }
  }

  // ฟังก์ชันสำหรับลบข้อมูล
  Future<void> deleteBook(int id) async {
    var url = Uri.parse("http://10.0.2.2:4000/api/books/$id");
    try {
      var response = await http.delete(
        url,
        headers: {HttpHeaders.authorizationHeader: "Bearer $accessToken"},
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('ลบข้อมูลเรียบร้อยแล้ว')),
          );
        }
        setState(() {}); // สั่ง Refresh หน้าจอ
      } else {
        throw Exception("ลบไม่สำเร็จ: ${response.statusCode}");
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('เกิดข้อผิดพลาด: $e')),
        );
      }
    }
  }

  // กล่องแจ้งเตือนยืนยันการลบ
  void confirmDelete(int id, String title) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("ยืนยันการลบ"),
        content: Text("คุณต้องการลบหนังสือเรื่อง '$title' ใช่หรือไม่?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("ยกเลิก")),
          TextButton(
            onPressed: () {
              Navigator.pop(context); // ปิด Dialog
              deleteBook(id); // เรียกฟังก์ชันลบ
            },
            child: const Text("ลบ", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Show Books"),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // ส่วนหัวแสดงชื่อผู้ใช้
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.indigo.withOpacity(0.05),
            child: Row(
              children: [
                const Icon(Icons.account_circle, color: Colors.indigo),
                const SizedBox(width: 10),
                Text("ผู้ใช้งาน: $username", style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          // ส่วนรายการหนังสือ
          showList(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.indigo,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const Addbook()),
          ).then((value) {
            if (value == true) setState(() {}); // Refresh ถ้ามีการเพิ่มข้อมูล
          });
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget showList() {
    return FutureBuilder(
      future: getList(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Expanded(child: Center(child: CircularProgressIndicator()));
        }
        if (snapshot.hasError) {
          return Expanded(child: Center(child: Text("เกิดข้อผิดพลาด: ${snapshot.error}")));
        }
        if (snapshot.hasData && snapshot.data != null) {
          try {
            var data = jsonDecode(snapshot.data.toString()) as List;
            List<BookModel> books = data.map((j) => BookModel.fromJson(j)).toList();

            if (books.isEmpty) {
              return const Expanded(child: Center(child: Text("ไม่มีข้อมูลหนังสือ")));
            }

            return Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(10),
                itemCount: books.length,
                itemBuilder: (context, index) {
                  final item = books[index];
                  return Card(
                    elevation: 3,
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.indigo.withOpacity(0.1),
                        child: const Icon(Icons.book, color: Colors.indigo),
                      ),
                      title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text("ผู้แต่ง: ${item.author}\nปีที่พิมพ์: ${item.publishedYear}"),
                      isThreeLine: true,
                      // ปุ่มแก้ไขและลบ
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // ปุ่มแก้ไข
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => Editbook(book: item),
                                ),
                              ).then((value) {
                                if (value == true) setState(() {}); // Refresh หลังแก้ไข
                              });
                            },
                          ),
                          // ปุ่มลบ
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => confirmDelete(item.id, item.title),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            );
          } catch (e) {
            return const Expanded(child: Center(child: Text("รูปแบบข้อมูลผิดพลาด (JSON Error)")));
          }
        }
        return const Expanded(child: Center(child: Text("ไม่พบข้อมูล")));
      },
    );
  }
}