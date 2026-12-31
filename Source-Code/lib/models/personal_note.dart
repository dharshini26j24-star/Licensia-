import 'dart:convert';

/// A personal study note written by the learner and synced across devices.
class PersonalNote {
  const PersonalNote({
    required this.id,
    required this.title,
    required this.body,
    required this.tag,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String body;
  final String tag;
  final DateTime updatedAt;

  PersonalNote copyWith({
    String? title,
    String? body,
    String? tag,
    DateTime? updatedAt,
  }) {
    return PersonalNote(
      id: id,
      title: title ?? this.title,
      body: body ?? this.body,
      tag: tag ?? this.tag,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'tag': tag,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory PersonalNote.fromJson(Map<String, dynamic> json) {
    return PersonalNote(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Untitled Note',
      body: json['body'] as String? ?? '',
      tag: json['tag'] as String? ?? 'General',
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  static String encodeList(List<PersonalNote> notes) =>
      jsonEncode(notes.map((n) => n.toJson()).toList());

  static List<PersonalNote> decodeList(String raw) {
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(PersonalNote.fromJson)
        .toList();
  }
}
