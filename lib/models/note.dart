class Note {
  final int? id;
  final String content;

  const Note({this.id, required this.content});

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'content': content,
    };
  }

  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'] as int?,
      content: map['content'] as String,
    );
  }

  Note copyWith({int? id, String? content}) {
    return Note(
      id: id ?? this.id,
      content: content ?? this.content,
    );
  }
}
