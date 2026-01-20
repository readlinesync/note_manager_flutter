import 'dart:math';

import '../models/note.dart';

abstract class NoteRepository {
  List<Note> get notes; 

  int get notesCount;
  int get favCount;

  void addNote(Note note);
  void deleteNote(int id);

  Note? getNoteById(int id);
  List<Note> getNotesByContent(String content);
  
  void sortByCreationDate();
  void sortByTitle();
  
  int getNextId();
}

class NoteRepositoryImpl implements NoteRepository {
  final List<Note> _notes = [];

  NoteRepositoryImpl();

  @override
  List<Note> get notes => _notes; 

  @override
  int get notesCount => _notes.length;

  @override
  int get favCount => _notes.where((note) => note.isFavourite).length;

  @override
  void addNote(Note note) => _notes.add(note);

  @override
  void deleteNote(int id) => _notes.removeWhere((note) => note.id == id);

  @override
  Note? getNoteById(int id) {
    try {
      return _notes.firstWhere((note) => note.id == id);
    } catch (error) {
      return null;
    }
  }

  @override
  List<Note> getNotesByContent(String query) {
    if (query.isEmpty) return [];

    final similarities = _notes.map((note) => MapEntry(note, _getSimilarityCoef(query, note.content)));
    final bestResults = similarities.where((element) => element.value >= 0.3).toList();
    bestResults.sort((a, b) => b.value.compareTo(a.value));
    
    return bestResults.map((element) => element.key).toList();
  }

  @override
  void sortByCreationDate() => _notes.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  
  @override
  void sortByTitle() => _notes.sort((a, b) => a.title.compareTo(b.title));

  @override
  int getNextId() {
    int currentId = 0;

    for (var note in _notes) {
      currentId = max(currentId, note.id);
    }

    return currentId + 1;
  }

  Set<String> _generateTrigrams(String text) {
    final cleanText = text.trim().toLowerCase();

    if (cleanText.length < 3) return {cleanText};

    final Set<String> result = {};

    for (int i = 0; i <= cleanText.length - 3; i++) {
      result.add(cleanText.substring(i, i + 3));
    }

    return result;
  }

  double _getSimilarityCoef(String query, String content) {
    if (query == content) return 1;

    final queryTrigrams = _generateTrigrams(query);
    final contentTrigrams = _generateTrigrams(content);

    if (queryTrigrams.isEmpty || contentTrigrams.isEmpty) return 0;

    final intersection = contentTrigrams.intersection(queryTrigrams).length;

    return intersection / queryTrigrams.length;
  }
}