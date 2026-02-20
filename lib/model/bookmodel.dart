import 'dart:convert';

BookModel bookModelFromJson(String str) => BookModel.fromJson(json.decode(str));

String bookModelToJson(BookModel data) => json.encode(data.toJson());

class BookModel {
    int id;
    String title;
    String author;
    int publishedYear;

    BookModel({
        required this.id,
        required this.title,
        required this.author,
        required this.publishedYear,
    });

factory BookModel.fromJson(Map<String, dynamic> json) {
  // ฟังก์ชันช่วยดึงค่าปีจากทุกคีย์ที่เป็นไปได้ และแปลงเป็นตัวเลขเสมอ
  int extractYear(Map<String, dynamic> json) {
    var value = json["published_year"] ?? json["year"];
    if (value == null) return 0;
    if (value is int) return value;
    return int.tryParse(value.toString()) ?? 0;
  }

  return BookModel(
    id: json["id"] ?? 0,
    title: json["title"] ?? "",
    author: json["author"] ?? "",
    publishedYear: extractYear(json),
  );
}

    Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "author": author,
        "year": publishedYear,
    };
}