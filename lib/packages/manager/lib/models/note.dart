class Note {
  final int _id;
  final String _title;
  final String _content;
  final DateTime _createdAt;
  final DateTime _updatedAt;
  final List<String> _tags;
  final bool _isFavourite;

  int get id => _id;
  String get title => _title;
  String get content => _content;
  DateTime get createdAt => _createdAt;
  DateTime get updatedAt => _updatedAt;
  List<String> get tags => _tags;
  bool get isFavourite => _isFavourite;

  Note(
    this._id,
    this._title,
    this._content,
    this._createdAt,
    this._updatedAt,
    this._tags,
    this._isFavourite,
  );

  Note.fromMap(Map<String, dynamic> note)
    : _id = note['id'] as int,
      _title = note['title'] as String,
      _content = note['content'] as String,
      _createdAt = DateTime.parse(note['createdAt'] as String),
      _updatedAt = DateTime.parse(note['updatedAt'] as String),
      _tags = List<String>.from(note['tags']),
      _isFavourite = note['isFavourite'] as bool;

  Map<String, dynamic> toJson() {
    return {
      'id': _id,
      'title': _title,
      'content': _content,
      'createdAt': _createdAt.toIso8601String(),
      'updatedAt': _updatedAt.toIso8601String(),
      'tags': _tags,
      'isFavourite': _isFavourite
    };
  }

  Note copyWith({
    int? id,
    String? title,
    String? content,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<String>? tags,
    bool? isFavourite,
  }) {
    return Note(
      id ?? _id,
      title ?? _title,
      content ?? _content,
      createdAt ?? _createdAt,
      updatedAt ?? _updatedAt,
      tags ?? _tags,
      isFavourite ?? _isFavourite,
    );
  }
}