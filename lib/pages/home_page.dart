import 'package:flutter/material.dart';
import 'package:Todo_list/components/todo_tile.dart';
import 'package:Todo_list/pages/old_todo_page.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  // Todo list data
  List<Map<String, dynamic>> todoList = [];

  @override
  void initState() {
    super.initState();
    _loadTodoList();
  }

  // Load todo list from device
  void _loadTodoList() async {
    final prefs = await SharedPreferences.getInstance();
    final String? todoJson = prefs.getString('todoList');
    if (todoJson != null) {
      setState(() {
        todoList = List<Map<String, dynamic>>.from(json.decode(todoJson));
      });
    }
  }

  // Save todo list to device
  void _saveTodoList() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('todoList', json.encode(todoList));
  }

  // Controller for text input
  final TextEditingController _controller = TextEditingController();

  // Add a new todo
  void _addTodo(String title) {
    if (title.isNotEmpty) {
      setState(() {
        todoList.add({
          'title': title,
          'isDone': false,
          'date': DateTime.now().toIso8601String(), // optional
        });
      });
      _saveTodoList();
      _controller.clear();
      Navigator.of(context).pop();
    }
  }

  // Toggle checkbox
  void _toggleTodo(int index, bool? value) {
    setState(() {
      todoList[index]['isDone'] = value!;
    });
    _saveTodoList();
  }

  // Show dialog to input new todo
  void _showAddTodoDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Add New Todo"),
        content: TextField(
          controller: _controller,
          decoration: const InputDecoration(hintText: "Enter todo title"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => _addTodo(_controller.text),
            child: const Text("Add"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Get today's date in yyyy-MM-dd format
    final String today = DateTime.now().toLocal().toString().split(' ')[0];

    // Filter todos for today
    final List<Map<String, dynamic>> todaysTodos = todoList.where((item) {
      final String itemDate = item['date']?.toString().split('T')[0] ?? '';
      return itemDate == today;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.orange[300],
        centerTitle: true,
        title: const Text(
          'Todo List',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => OldTodoPage()),
                );
              },
              child: const Icon(Icons.calendar_month, color: Colors.black),
            ), // Adjust right padding here
          ),
        ],
      ),
      backgroundColor: Colors.orange[200],
      body: todaysTodos.isEmpty
          ? const Center(
              child: Text(
                'No todos yet!',
                style: TextStyle(fontSize: 20, color: Colors.black54),
              ),
            )
          : ListView.builder(
              itemCount: todaysTodos.length,
              itemBuilder: (context, index) {
                final item = todaysTodos[index];
                return Dismissible(
                  key: UniqueKey(), // Each item must have a unique key
                  direction: DismissDirection.endToStart, // Swipe left
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (direction) {
                    setState(() {
                      todoList.removeAt(index);
                    });
                    _saveTodoList();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Todo deleted')),
                    );
                  },
                  child: TodoTile(
                    title: item['title'],
                    todaysDate: DateTime.now().toLocal().toString().split(
                      ' ',
                    )[0],
                    isDone: item['isDone'],
                    onChanged: (value) => _toggleTodo(index, value),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddTodoDialog,
        backgroundColor: Colors.orange[400],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
        child: const Icon(Icons.add),
      ),
    );
  }
}
