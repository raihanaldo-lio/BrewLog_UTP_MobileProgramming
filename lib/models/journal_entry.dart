import 'dart:convert';
import 'dart:typed_data';

/// One page of the personal coffee diary. Pure Dart, no Flutter imports.
class JournalEntry {
  JournalEntry({
    required this.id,
    required this.coffeeName,
    required this.date,
    required this.rating,
    required this.tags,
    required this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.photoBase64,
  });

  final String id;
  final String coffeeName;
  final DateTime date;

  /// 1 - 5
  final int rating;
  final List<String> tags;
  final String notes;

  /// JPEG bytes encoded as base64 (kept small by PhotoService).
  final String? photoBase64;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Decoded once and cached, so rebuilds don't re-decode large strings.
  late final Uint8List? photoBytes = _decodePhoto();

  bool get hasPhoto => photoBytes != null;

  Uint8List? _decodePhoto() {
    final data = photoBase64;
    if (data == null || data.isEmpty) return null;
    try {
      return base64Decode(data);
    } on FormatException {
      return null;
    }
  }

  JournalEntry copyWith({
    String? coffeeName,
    DateTime? date,
    int? rating,
    List<String>? tags,
    String? notes,
    String? photoBase64,
    bool clearPhoto = false,
    DateTime? updatedAt,
  }) {
    return JournalEntry(
      id: id,
      coffeeName: coffeeName ?? this.coffeeName,
      date: date ?? this.date,
      rating: rating ?? this.rating,
      tags: tags ?? this.tags,
      notes: notes ?? this.notes,
      photoBase64: clearPhoto ? null : (photoBase64 ?? this.photoBase64),
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'coffeeName': coffeeName,
    'date': date.toIso8601String(),
    'rating': rating,
    'tags': tags,
    'notes': notes,
    'photoBase64': photoBase64,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  /// Throws if the record is corrupted; the repository skips such records.
  factory JournalEntry.fromJson(Map<String, dynamic> json) {
    final rawRating = json['rating'];
    var rating = rawRating is num ? rawRating.toInt() : 3;
    if (rating < 1) rating = 1;
    if (rating > 5) rating = 5;

    final created = DateTime.parse(json['createdAt'].toString());
    return JournalEntry(
      id: json['id'].toString(),
      coffeeName: json['coffeeName'].toString(),
      date: DateTime.parse(json['date'].toString()),
      rating: rating,
      tags: ((json['tags'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList(),
      notes: (json['notes'] ?? '').toString(),
      photoBase64: json['photoBase64']?.toString(),
      createdAt: created,
      updatedAt: DateTime.tryParse('${json['updatedAt']}') ?? created,
    );
  }
}
