// To parse this JSON data, do
//
//     final welcome = welcomeFromJson(jsonString);

import 'dart:convert';

Welcome welcomeFromJson(String str) => Welcome.fromJson(json.decode(str));

String welcomeToJson(Welcome data) => json.encode(data.toJson());

class Welcome {
    int id;
    String title;
    String authot;
    int publishedYear;

    Welcome({
        required this.id,
        required this.title,
        required this.authot,
        required this.publishedYear,
    });

    factory Welcome.fromJson(Map<String, dynamic> json) => Welcome(
        id: json["id"],
        title: json["title"],
        authot: json["authot"],
        publishedYear: json["published_year"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "authot": authot,
        "published_year": publishedYear,
    };
}
