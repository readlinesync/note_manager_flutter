import 'dart:io';

import 'models/note.dart';
import 'services/note_repository.dart';
import 'utils/file_helper.dart';

NoteRepository nr = NoteRepositoryImpl();

void loadNr() {
  print('Выберите формат загрузки (json, txt):');

  switch (stdin.readLineSync()) {
    case 'json':
      nr = loadJson(true) ?? NoteRepositoryImpl();
      break;
    case 'txt':
      nr = loadTxt(true);
      break;
    default:
      throw Exception('Неверный формат загрузки.');
  }
}

void displayMenu() {
  print('''
1. Создать заметку
2. Просмотреть все заметки
3. Просмотреть заметку по ID
4. Редактировать заметку
5. Удалить заметку
6. Поиск заметок
7. Сортировка заметок
8. Экспорт заметок
9. Выход
''');
}

void addNote() {
  print('Введите название заметки:');
  final title = stdin.readLineSync();

  if (title == null) {
    print('Название не было введено, заметка не создана.');
    return;
  }

  print('Введите содержание заметки:');
  final content = stdin.readLineSync();

  if (content == null) {
    print('Содержание не было введено, заметка не создана.');
    return;
  }

  final createdAt = DateTime.now();
  final updatedAt = createdAt;

  print('Введите теги, разделяя каждый тег пробелом:');
  final tagsStr = stdin.readLineSync();
  final tags = tagsStr?.split(' ') ?? [];

  print('Введите, является ли заметка избранной (y/n):');
  final isFavourite = stdin.readLineSync() == 'y';

  final id = nr.getNextId();

  nr.addNote(Note(id, title, content, createdAt, updatedAt, tags, isFavourite));
  save(nr);
}

void displayNote(Note note) {
  print('${note.id} : ${note.title} ${note.tags}${note.isFavourite ? ', избранный' : ''}');
  print('Создан ${note.createdAt}, обновлен ${note.updatedAt}');
  print('------');
  print(note.content);
  print('');
}

void getNotes() {
  for (var note in nr.notes) {
    displayNote(note);
  }

  print('Всего ${nr.notesCount} заметок, из которых ${nr.favCount} - избранные');
}


Note? getNoteById() {
  print('Введите ID заметки:');
  final int? id = int.tryParse(stdin.readLineSync() ?? '');

  if (id == null) {
    print('Неверный ID.');
    return null;
  }

  final Note? note = nr.getNoteById(id);

  if (note == null) {
    print('Заметка с таким ID не найдена.');
    return null;
  }

  return note;
}

void getNoteByIdAndDisplay() {
  Note? note = getNoteById();

  if (note == null) return;

  displayNote(note);
}

void editNote() {
  Note? note = getNoteById();

  if (note == null) return;

  void ctrlZHandler(String? input) {
    if (input == null) {
      stdin.readLineSync();
    }
  }

  print('Если поле не нужно редактировать, то нажмите Ctrl+Z');
  
  print('Введите название заметки:');
  final title = stdin.readLineSync();
  ctrlZHandler(title);

  print('Введите содержание заметки:');
  final content = stdin.readLineSync();
  ctrlZHandler(content);

  final updatedAt = DateTime.now();

  print('Введите теги, разделяя каждый тег пробелом:');
  final tagsStr = stdin.readLineSync();
  ctrlZHandler(tagsStr);


  print('Введите, является ли заметка избранной (y/n):');
  final isFavouriteStr = stdin.readLineSync();
  ctrlZHandler(isFavouriteStr);


  final tags = tagsStr?.split(' ').toList();
  bool? isFavourite;

  if (isFavouriteStr == null) {
    isFavourite = null;
  } else {
    isFavourite = isFavouriteStr == 'y';
  }

  nr.deleteNote(note.id);
  nr.addNote(note.copyWith(
    title: title, 
    content: content, 
    updatedAt: updatedAt, 
    tags: tags, 
    isFavourite: isFavourite));

  save(nr);
}

void deleteNote() {
  Note? note = getNoteById();

  if (note == null) return;

  nr.deleteNote(note.id);
}

void searchNote() {
  print('Введите запрос для поиска:');
  String? query = stdin.readLineSync();

  if (query == null) {
    print('Неверный запрос.');
    return;
  }

  print('По тексту:');
  for (var note in nr.getNotesByContent(query)) {
    displayNote(note);
  }

  print('По тегам:');
  for (var note in nr.notes) {
    if (note.tags.contains(query)) displayNote(note);
  }
}

void sortNotes() {
  print('Введите тип сортировки:');
  print('1. По названию');
  print('2. По дате создания');
  String? input = stdin.readLineSync();

  switch (input) {
    case '1':
      nr.sortByTitle();
      break;
    case '2':
      nr.sortByCreationDate();
      break;
    default:
      print('Неверный тип.');
      break;
  }
}

void saveAs() {
  print('Введите формат (json/txt)');
  String? format = stdin.readLineSync();

  switch (format) {
    case 'json':
      saveAsJson(nr);
      break;
    case 'txt':
      saveAsTxt(nr);
      break;
    default:
      print('Неверный формат.');
      break;
  }
}


void main() {
  loadNr();
  displayMenu();

  while (true) {
    String? cmd = stdin.readLineSync();

    if (cmd == null) continue;

    switch (cmd) {
      case '1':
        addNote();
        break;
      case '2':
        getNotes();
        break;
      case '3':
        getNoteByIdAndDisplay();
        break;
      case '4':
        editNote();
        break;
      case '5':
        deleteNote();
        break;
      case '6':
        searchNote();
        break;
      case '7':
        sortNotes();
        break;
      case '8':
        saveAs();
        break;
      case '9':
        return;
    } 
  }
}

