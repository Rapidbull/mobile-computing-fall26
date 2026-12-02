import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(ChangeNotifierProvider(
    create: (_) => ItemListModel(),
    child: const LabApp(),
  ));
}

class ItemListModel extends ChangeNotifier {
  final List<String> _entries = [];

  int count() => _entries.length;

  String itemAt(int index) => _entries[index];

  void addItem(String name) {
    final item = name.trim();
    if (item.isEmpty) return;
    _entries.add(item);
    notifyListeners();
  }

  void removeItem(int index) {
    _entries.removeAt(index);
    notifyListeners();
  }
}

class LabApp extends StatelessWidget {
  const LabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.teal),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<ItemListModel>();
    return Scaffold(
      appBar: AppBar(title: Text('My Items (${model.count()})')),
      body: model.count() == 0
          ? const Center(child: Text('No items yet. Tap + to add one.'))
          : ListView.separated(
              padding: const EdgeInsets.only(bottom: 88),
              itemCount: model.count(),
              separatorBuilder: (_, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final name = model.itemAt(index);
                return ListTile(
                  title: Text(name),
                  trailing: IconButton(
                    tooltip: 'Delete $name',
                    icon: const Icon(Icons.delete),
                    onPressed: () => context.read<ItemListModel>().removeItem(index),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add item',
        child: const Icon(Icons.add),
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const AddScreen()),
        ),
      ),
    );
  }
}

class AddScreen extends StatefulWidget {
  const AddScreen({super.key});

  @override
  State<AddScreen> createState() => _AddScreenState();
}

class _AddScreenState extends State<AddScreen> {
  String draft = '';

  void save() {
    if (draft.trim().isEmpty) return;
    context.read<ItemListModel>().addItem(draft);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Item')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Item name',
              border: OutlineInputBorder(),
            ),
            onChanged: (text) => setState(() => draft = text),
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => save(),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: draft.trim().isEmpty ? null : save,
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

