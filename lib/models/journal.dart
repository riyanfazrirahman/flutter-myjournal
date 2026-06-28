class Journal {
  final int? id;
  final String title;
  final String content;
  final String moodLabel; // Menyimpan label dari objek Mood
  final DateTime date;
  final List<String> tags; // Disimpan sebagai String yang dipisah koma di DB

  Journal({
    this.id,
    required this.title,
    required this.content,
    required this.moodLabel,
    required this.date,
    required this.tags,
  });

  // Konversi dari Objek ke Map (untuk dimasukkan ke SQLite)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'mood_label': moodLabel,
      'date': date.toIso8601String(),
      'tags': tags.join(','), // Contoh: "kerja,kuliah"
    };
  }

  // Konversi dari Map (SQLite) kembali ke Objek Dart
  factory Journal.fromMap(Map<String, dynamic> map) {
    return Journal(
      id: map['id'] as int?,
      title: map['title'] as String,
      content: map['content'] as String,
      moodLabel: map['mood_label'] as String,
      date: DateTime.parse(map['date'] as String),
      tags: map['tags'] != null && (map['tags'] as String).isNotEmpty
          ? (map['tags'] as String).split(',')
          : [],
    );
  }
}
