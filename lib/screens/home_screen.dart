import 'package:flutter/material.dart';
import 'package:memory_cards/screens/create_entry_screen.dart';
import 'package:memory_cards/screens/settings_screen.dart';
import 'package:memory_cards/utils/storage.dart';
import '../models/entry.dart';
import '../widgets/entry_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
    // This list holds all entries shown in the feed.
    List<Entry> _entries = [];
    //final List<Entry> _entries = List.from(sampleEntries);

    @override
    void initState() {
        super.initState();
        _loadFromStorage();
    }

    Future<void> _loadFromStorage() async {
        final saved = await loadEntries();
        setState(() => _entries = saved);
    }

    void _openCreateScreen() async {
      final newEntry = await Navigator.push<Entry>(
          context,
          MaterialPageRoute(builder: (_) => CreateEntryScreen()),
      );
      
      if (newEntry != null) {
          setState(() {
            _entries.insert(0, newEntry);
            _entries.sort((a, b) => b.date.compareTo(a.date));
            saveEntries(_entries);
          });
      }
    }

    Future<void> _openCreatScreenForEditing(int index) async {
      final newEntry = await Navigator.push<Entry>(
          context,
          MaterialPageRoute(builder: (_) => CreateEntryScreen(entry: _entries[index],)),
      );
      if (newEntry != null) {
          setState(() {
            _entries[index] = newEntry;
            saveEntries(_entries);
          });
      }
    }

    @override
    Widget build(BuildContext context) {
        return Scaffold(
        appBar: AppBar(
            title: const Text('Memory Cards'),
            actions: [
              Padding(
                padding: EdgeInsetsGeometry.only(right: 12),
                child: FilledButton(
                  onPressed: () async {
                    await Navigator.push<void>(
                        context,
                        MaterialPageRoute(builder: (_) => const SettingsScreen()),
                    );
                  },
                  child: Icon(Icons.settings, size: 20, color: Colors.white,)
                ),
              )
            ],
        ),
        body: _entries.isEmpty
            ? Center(
            child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
                Icon(
                  Icons.account_tree_outlined,
                  size: 64,
                  color: Colors.grey,
                ),
                SizedBox(height: 16),
                Padding(
                    padding: EdgeInsets.only(left: 16, right: 16),
                    child: Text(
                        'You have dementia, no memories yet...',
                        style: TextStyle(fontSize: 18, color: Colors.grey),
                    ),
                ),
                Padding(
                    padding: EdgeInsets.only(left: 16, right: 16),
                    child: Text(
                        '(because u forgor)',
                        style: TextStyle(fontSize: 18, color: Colors.grey),
                    ),
                ),
                SizedBox(height: 8),
                Text(
                'Tap + to create your first one!',
                style: TextStyle(color: Colors.grey),
                ),
                TextButton(
                  onPressed: () => _openCreateScreen(),
                  child: Text(
                      'Or tap here :)',
                      style: TextStyle(fontSize: 10, color: Color.fromARGB(72, 32, 32, 32))
                  )
                )
            ],
            ),
        )
        : ListView.builder(
            itemCount: _entries.length,
            itemBuilder: (context, index) {
                return Dismissible(
                    // Each Dismissible needs a unique key so Flutter knows which item is being swiped
                    key: ValueKey(_entries[index].id),
                    // Only allow swiping from right to left
                    direction: DismissDirection.endToStart,
                    // The red background that appears when swiping
                    background: Container(
                        color: Colors.red,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 16),
                        child: const Icon(Icons.delete, color: Colors.white),
                    ),
                    // Ask for confirmation before actually deleting
                    confirmDismiss: (direction) async {
                        return await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                            title: const Text('Delete entry?'),
                            content: const Text('This cannot be undone.'),
                            actions: [
                            TextButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: const Text('Cancel'),
                            ),
                            TextButton(
                                onPressed: () => Navigator.pop(ctx, true),
                                child: const Text('Delete'),
                            ),
                            ],
                        ),
                        ) ?? false;
                    },
                    // This runs after the user confirms deletion
                    onDismissed: (direction) {
                        setState(() => _entries.removeAt(index));
                        saveEntries(_entries);
                    },
                    child: EntryCard(entry: _entries[index], edit: () => _openCreatScreenForEditing(index),),
                );
            },
        ),
        floatingActionButton: FloatingActionButton(
            onPressed: _openCreateScreen,
            tooltip: 'Add memory',
            child: const Icon(Icons.add),
        ),
        );
    }
}
