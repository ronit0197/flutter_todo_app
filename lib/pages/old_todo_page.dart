import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../components/todo_tile.dart';

class OldTodoPage extends StatefulWidget {
  const OldTodoPage({super.key});

  @override
  State<OldTodoPage> createState() => _OldTodoPageState();
}

class _OldTodoPageState extends State<OldTodoPage> {
  List<Map<String, dynamic>> oldTodos = [];

  @override
  void initState() {
    super.initState();
    _loadTodoList();
  }

  // Load todos and filter non-today ones
  void _loadTodoList() async {
    final prefs = await SharedPreferences.getInstance();
    final String? todoJson = prefs.getString('todoList');
    if (todoJson != null) {
      List<Map<String, dynamic>> allTodos = List<Map<String, dynamic>>.from(
        json.decode(todoJson),
      );

      final String today = DateTime.now().toLocal().toString().split(' ')[0];

      setState(() {
        oldTodos = allTodos.where((item) {
          final String itemDate = item['date']?.toString().split('T')[0] ?? '';
          return itemDate != today;
        }).toList();
      });
    }
  }

  // Save todo list to device
  void _saveTodoList() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('todoList', json.encode(oldTodos));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.orange[300],
        centerTitle: true,
        title: const Text(
          'Old Todos',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      backgroundColor: Colors.orange[200],
      body: oldTodos.isEmpty
          ? const Center(
              child: Text(
                'No old todos!',
                style: TextStyle(fontSize: 18, color: Colors.black54),
              ),
            )
          : ListView.builder(
              itemCount: oldTodos.length,
              itemBuilder: (context, index) {
                final item = oldTodos[index];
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
                      oldTodos.removeAt(index);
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
                    onChanged: null,
                  ),
                );
              },
            ),
    );
  }
}
