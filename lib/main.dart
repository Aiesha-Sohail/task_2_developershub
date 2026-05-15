import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

void main() {
  runApp(MyApp());
}

const Color kPurple = Color(0xFF7C6FC4);
const Color kPurpleLight = Color(0xFFEAE6F8);
const Color kPurpleDark = Color(0xFF5C50A0);

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Todo App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: kPurple,
        scaffoldBackgroundColor: kPurpleLight,
        fontFamily: 'Arial',
      ),
      home: TodoListPage(),
    );
  }
}

class Task {
  String title;
  String detail;
  bool isDone;

  Task({required this.title, required this.detail, this.isDone = false});

  Map<String, dynamic> toMap() => {
    'title': title,
    'detail': detail,
    'isDone': isDone,
  };

  factory Task.fromMap(Map<String, dynamic> map) => Task(
    title: map['title'],
    detail: map['detail'],
    isDone: map['isDone'] ?? false,
  );
}

class TodoListPage extends StatefulWidget {
  @override
  _TodoListPageState createState() => _TodoListPageState();
}

class _TodoListPageState extends State<TodoListPage> {
  List<Task> _tasks = [];

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  void _loadTasks() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> raw = prefs.getStringList('tasks') ?? [];
    setState(() {
      _tasks = raw.map((e) => Task.fromMap(jsonDecode(e))).toList();
    });
  }

  void _saveTasks() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setStringList(
      'tasks',
      _tasks.map((e) => jsonEncode(e.toMap())).toList(),
    );
  }

  void _deleteTask(int index) {
    setState(() => _tasks.removeAt(index));
    _saveTasks();
  }

  void _toggleDone(int index) {
    setState(() => _tasks[index].isDone = !_tasks[index].isDone);
    _saveTasks();
  }

  void _goToAddPage({Task? task, int? editIndex}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddTaskPage(existingTask: task)),
    );
    if (result != null && result is Task) {
      setState(() {
        if (editIndex != null) {
          _tasks[editIndex] = result;
        } else {
          _tasks.add(result);
        }
      });
      _saveTasks();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPurpleLight,
      appBar: AppBar(
        backgroundColor: kPurple,
        elevation: 0,
        title: Text(
          'TODO APP',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 22,
            letterSpacing: 1.5,
          ),
        ),
      ),
      body: _tasks.isEmpty
          ? Center(
              child: Text(
                'No tasks yet.\nTap + to add one!',
                textAlign: TextAlign.center,
                style: TextStyle(color: kPurple, fontSize: 16),
              ),
            )
          : ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              itemCount: _tasks.length,
              itemBuilder: (context, index) {
                final task = _tasks[index];
                return Container(
                  margin: EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 6,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                task.title,
                                style: TextStyle(
                                  color: kPurple,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  decoration: task.isDone
                                      ? TextDecoration.lineThrough
                                      : TextDecoration.none,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                task.detail,
                                style: TextStyle(
                                  color: Colors.black87,
                                  fontSize: 13,
                                  decoration: task.isDone
                                      ? TextDecoration.lineThrough
                                      : TextDecoration.none,
                                ),
                              ),
                            ],
                          ),
                        ),

                        IconButton(
                          icon: Icon(
                            Icons.edit_outlined,
                            color: kPurple,
                            size: 22,
                          ),
                          onPressed: () =>
                              _goToAddPage(task: task, editIndex: index),
                        ),

                        IconButton(
                          icon: Icon(
                            Icons.delete_outline,
                            color: kPurple,
                            size: 22,
                          ),
                          onPressed: () => _deleteTask(index),
                        ),

                        IconButton(
                          icon: Icon(
                            task.isDone
                                ? Icons.check_circle_outline
                                : Icons.radio_button_unchecked,
                            color: kPurple,
                            size: 22,
                          ),
                          onPressed: () => _toggleDone(index),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: kPurple,
        onPressed: () => _goToAddPage(),
        child: Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

class AddTaskPage extends StatefulWidget {
  final Task? existingTask;
  AddTaskPage({this.existingTask});

  @override
  _AddTaskPageState createState() => _AddTaskPageState();
}

class _AddTaskPageState extends State<AddTaskPage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _detailController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.existingTask != null) {
      _titleController.text = widget.existingTask!.title;
      _detailController.text = widget.existingTask!.detail;
    }
  }

  void _submit() {
    String title = _titleController.text.trim();
    String detail = _detailController.text.trim();
    if (title.isEmpty) return;
    Navigator.pop(context, Task(title: title, detail: detail));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: kPurple,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Add Task',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w500,
            fontSize: 20,
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 20),

            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: 'Title',
                labelStyle: TextStyle(color: Colors.grey),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.grey),
                ),
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: kPurple),
                ),
              ),
            ),
            SizedBox(height: 30),

            TextField(
              controller: _detailController,
              decoration: InputDecoration(
                labelText: 'Detail',
                labelStyle: TextStyle(color: Colors.grey),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.grey),
                ),
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: kPurple),
                ),
              ),
            ),
            SizedBox(height: 50),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPurple,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  'ADD',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    letterSpacing: 2,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
