import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:note_manager/packages/manager/lib/models/note.dart';
import 'package:note_manager/packages/manager/lib/services/note_repository.dart';
import 'package:note_manager/packages/manager/lib/utils/file_helper.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  bool openedNotes = false;
  late NoteRepository nr;

  void updateNote(Note note) {

  }
  
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                color: Color.fromARGB(255, 199, 199, 199),
                child: Row(children: [
                  IconButton(onPressed: () {
                    setState(() {
                      nr = NoteRepositoryImpl();
                      openedNotes = true;
                    });
                  }, icon: Icon(Icons.create), iconSize: 32,),
                  IconButton(onPressed: () {
                    setState(() {
                      nr = loadTxt();
                      openedNotes = true;
                      log("${nr.notesCount}");
                      log("${nr.notes.length}");
                    });
                  }, icon: Icon(Icons.folder), iconSize: 32),
                  IconButton(onPressed: () {}, icon: Icon(Icons.save), iconSize: 32),
                ], ),
              ),

              if (!openedNotes) Center(child: Text('Файл заметок не открыт. Создайте новый файл или продолжите работу с уже существующим.', 
                style: TextStyle(color: Color.fromARGB(255, 105, 105, 105), fontStyle: FontStyle.italic),))
              else SizedBox(
                height: 200,
                child: ListView.builder(itemCount: nr.notes.length, itemBuilder: (context, index) {
                  Note? note = nr.notes[index]; 

                  log('hi');
                
                  // if (note == null) {
                  //   return Container(
                  //     margin: EdgeInsets.all(8),
                  //     child: Row(
                  //       children: [
                  //         Text('Не удалось найти эту заметку.', style: TextStyle(color: Color.fromARGB(255, 105, 105, 105), fontStyle: FontStyle.italic))
                  //       ],
                  //     ),
                  //   );
                  // }
                
                  return Container(
                    margin: EdgeInsets.all(8),
                    child: Row(
                      children: [
                        if (note.isFavourite) Icon(Icons.star),
                        Text(note.title),
                        Spacer(),
                        EditWidget(note: note)
                      ],
                    ),
                  );
                },),
              )
            ],
          )
        )
    );
  }
}

class EditWidget extends StatefulWidget {
  final Note note;

  const EditWidget({
    super.key,
    required this.note
  });

  @override
  State<EditWidget> createState() => _EditWidgetState();
}

class _EditWidgetState extends State<EditWidget> {
  late Note note;
  String title = "";
  String content = "";
  String tags = "";
  bool isFavourite = false;

  @override
  void initState() {
    note = widget.note;

    title = note.title;
    content = note.content;
    tags = note.tags.toString();
    isFavourite = note.isFavourite;

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(onPressed: () { 
      showDialog<String>(context: context, barrierDismissible: false, builder: (BuildContext context) => AlertDialog(
        title: Text('Редактирование'),
        content: Column(
          children: [
            TextField(decoration: InputDecoration(labelText: 'Название'), onChanged: (text) { title = text; },),
            TextField(decoration: InputDecoration(labelText: 'Текст'), keyboardType: TextInputType.multiline, minLines: 1, maxLines: 5, onChanged: (text) { content = text; },),
            TextField(decoration: InputDecoration(labelText: 'Теги'), onChanged: (text) { tags = text; },),
            Text('Избранное?'),
            Checkbox(value: isFavourite, onChanged: (bool? value) { isFavourite = value ?? isFavourite; })
          ],
        ),
        actions: [
          TextButton(onPressed: () { Navigator.of(context).pop(); }, child: Text('Сохранить')),
          TextButton(onPressed: () { Navigator.of(context).pop(); }, child: Text('Отменить'))
        ],
      ));
    }, icon: Icon(Icons.create));
  }
}
