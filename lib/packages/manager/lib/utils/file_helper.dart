import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import '../services/note_repository.dart';
import '../models/note.dart';

String method = '';

void saveAsJson(NoteRepository nr) {
  File file = File('notes.json');
  file.writeAsStringSync(jsonEncode(nr.notes));
}

NoteRepository? loadJson([bool updateMethod=false]) {
  if (updateMethod) method = 'json';

  File file = File('notes.json');
  if (!file.existsSync()) return NoteRepositoryImpl();

  List<dynamic> notes = jsonDecode(file.readAsStringSync());
  NoteRepository nr = NoteRepositoryImpl();
  
  for (var note in notes) {
    nr.addNote(Note.fromMap(note as Map<String, dynamic>));
  }

  return nr;
}

void saveAsTxt(NoteRepository nr) {
  final file = File('notes.txt');
  final builder = BytesBuilder(copy: false); 

  /*
  Format:
  note count (8 bytes)
  id (8 bytes)
  isFavourite (1 byte)
  createdAt (8 bytes)
  updatedAt (8 bytes)
  title length (2 bytes)
  title (up to 65kb)
  content length (4 bytes)
  content (up to 4gb)
  tags count (1 byte)
  each tag:
    tag length (2 bytes)
    tag (up to 65kb)
  */

  // helper function
  void writeString(String s, int lengthBytes) {
    Uint8List bytes = utf8.encode(s);
    final lenData = ByteData(4);

    if (lengthBytes == 2) {
      lenData.setUint16(0, bytes.length); // title/tag length
      builder.add(lenData.buffer.asUint8List(0, 2));
    } else {
      lenData.setUint32(0, bytes.length); // content length
      builder.add(lenData.buffer.asUint8List(0, 4));
    }

    builder.add(bytes);
  }

  final ncBytes = ByteData(8)..setInt64(0, nr.notesCount);
  builder.add(ncBytes.buffer.asUint8List());

  for (var note in nr.notes) {
    final idBytes = ByteData(8)..setInt64(0, note.id);
    builder.add(idBytes.buffer.asUint8List());

    builder.addByte(note.isFavourite ? 1 : 0);

    final dateBytes = ByteData(16);
    dateBytes.setInt64(0, note.createdAt.millisecondsSinceEpoch);
    dateBytes.setInt64(8, note.updatedAt.millisecondsSinceEpoch);
    builder.add(dateBytes.buffer.asUint8List());

    writeString(note.title, 2);
    writeString(note.content, 4);

    builder.addByte(note.tags.length);
    for (var tag in note.tags) {
      writeString(tag, 2);
    }
  }

  file.writeAsBytesSync(builder.toBytes());
}

NoteRepository loadTxt([bool updateMethod=false]) {
  if (updateMethod) method = 'txt';

  File file = File('C:/Users/mel_s/Downloads/notes/note_manager/build/windows/x64/runner/Debug/notes.txt');
  if (!file.existsSync()) return NoteRepositoryImpl();

  NoteRepository nr = NoteRepositoryImpl();
  final bytes = file.readAsBytesSync();
  final data = ByteData.sublistView(bytes);
  int offset = 0;

  // helper function
  String readString(int lengthBytes) {
    int strLength;
    
    if (lengthBytes == 2) {
      strLength = data.getUint16(offset);
      offset += 2;
    } else {
      strLength = data.getUint32(offset);
      offset += 4;
    }

    final str = utf8.decode(bytes.sublist(offset, offset + strLength));
    offset += strLength;

    return str;
  }

  final noteCount = data.getUint64(offset);
  offset += 8;

  for (var i = 0; i < noteCount; i++) {
    final id = data.getInt64(offset);
    offset += 8;

    final isFavourite = data.getUint8(offset) == 1;
    offset += 1;

    final createdAt = DateTime.fromMillisecondsSinceEpoch(data.getInt64(offset));
    offset += 8;

    final updatedAt = DateTime.fromMillisecondsSinceEpoch(data.getInt64(offset));
    offset += 8;

    final title = readString(2);
    final content = readString(4);

    final tagsCount = data.getUint8(offset);
    offset += 1;

    final List<String> tags = [];
    for (var i = 0; i < tagsCount; i++) {
      tags.add(readString(2));
    }

    nr.addNote(Note(id, title, content, createdAt, updatedAt, tags, isFavourite));
  }

  return nr;
}

void save(NoteRepository nr) {
  switch (method) {
    case 'json':
      saveAsJson(nr);
      break;
    case 'txt':
      saveAsTxt(nr);
      break;
  }
}