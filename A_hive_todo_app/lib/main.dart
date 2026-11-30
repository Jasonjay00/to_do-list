import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'task.dart';

void main() async {
  await Hive.initFlutter();
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: HomePage(),
  ));
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _controller = TextEditingController();
  String _input = '';
  Box? _box;

  Future<Box> _openBox() async => _box = await Hive.openBox('tasks');

  void _addDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add Task'),
        content: TextField(
          controller: _controller,
          onChanged: (v) => setState(() => _input = v),
          decoration: const InputDecoration(hintText: 'What to do?'),
        ),
        actions: [
          TextButton(
            onPressed: () {
              if (_input.trim().isEmpty) return;
              final task =
                  Task(content: _input.trim(), timestamp: DateTime.now());
              _box!.add(task.toMap());
              _controller.clear();
              _input = '';
              setState(() {});
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('GDSC Bingham To-Do')),
      floatingActionButton: FloatingActionButton(
        onPressed: _addDialog,
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<Box>(
        future: _openBox(),
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final box = snap.data!;
          if (box.isEmpty) return const Center(child: Text('No tasks yet'));
          return ListView.builder(
            itemCount: box.length,
            itemBuilder: (_, i) {
              final task = Task.fromMap(box.getAt(i));
              return ListTile(
                title: Text(
                  task.content,
                  style: TextStyle(
                    decoration: task.done ? TextDecoration.lineThrough : null,
                  ),
                ),
                subtitle: Text(task.timestamp.toString().substring(0, 16)),
                trailing: Icon(
                  task.done ? Icons.check_box : Icons.check_box_outline_blank,
                ),
                onTap: () {
                  task.done = !task.done;
                  box.putAt(i, task.toMap());
                  setState(() {});
                },
                onLongPress: () {
                  box.deleteAt(i);
                  setState(() {});
                },
              );
            },
          );
        },
      ),
    );
  }
}
