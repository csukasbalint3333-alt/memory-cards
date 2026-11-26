import 'dart:math';

import 'package:flutter/material.dart';
import '../models/entry.dart';
import 'package:memory_cards/data/sample_entries.dart';
import 'package:image_picker/image_picker.dart';
import "dart:io";

class CreateEntryScreen extends StatefulWidget {
    Entry? entry;
    CreateEntryScreen({super.key, this.entry});
    @override
    State<CreateEntryScreen> createState() => _CreateEntryScreenState();
}

class _CreateEntryScreenState extends State<CreateEntryScreen> {
    late TextEditingController _titleController;
    late TextEditingController _textController;
    late int _charCount;
    late Set<String> _selectedTags;
    String? _imagePath;
    late Color _backgroundColor;
    late bool _editing;

    @override
    void initState() {
      _titleController = TextEditingController(text:  widget.entry?.title ?? '');
      _textController = TextEditingController(text:  widget.entry?.text ?? '');
      _charCount = _textController.text.length;
      _selectedTags = Set<String>.from(widget.entry?.tags ?? []);
      _imagePath = widget.entry?.imagePath;
      _backgroundColor = widget.entry?.backgroundColor ?? Color.fromARGB(200, Random().nextInt(190)+50, Random().nextInt(190)+50, Random().nextInt(190)+50);
      _editing = widget.entry != null;

      super.initState(); // Always call super first
      _textController.addListener(() {
          // Whenever the text changes, update _charCount and rebuild
          setState(() {
              _charCount = _textController.text.length;
          });
      });
    }

    @override
    void dispose() {
        // ALWAYS dispose controllers — this frees memory when the widget is removed.
        _titleController.dispose();
        _textController.dispose();
        super.dispose();
    }

    DateTime _selectedDate = DateTime.now();
    Future<void> _pickPhoto() async {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80, // Compress slightly to save storage
      );
      if (picked != null) {
        setState(() => _imagePath = picked.path);
      }
    }

    void _save() {
        String? title = _titleController.text.trim();
        if (title.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text('You didn\'t provide a title for your memory...'),
                backgroundColor: Colors.red.shade400
            ));
            return;
        }
        final newEntry = Entry(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: title,
          text: _textController.text.trim(),
          date: _selectedDate,
          tags: _selectedTags.toList(),
          imagePath: _imagePath,
          backgroundColor: _backgroundColor,
        );
        Navigator.pop(context, newEntry);

    }

    @override
    Widget build(BuildContext context) {
        return Scaffold(
        appBar: AppBar(
          backgroundColor: _backgroundColor,
            title: Text((_editing) ? 'Edit Memory' : 'New Memory'),
            actions: [
                Padding(
                    padding: EdgeInsetsGeometry.only(right:16),
                    child: FilledButton(
                        onPressed: _save,
                        child: const Text('Save'),
                    ),

                )
            ],
        ),
        body: SingleChildScrollView(
              child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                      children: [
                          TextField(
                              controller: _titleController, 
                              decoration: const InputDecoration(
                                  labelText: 'Title',
                                  hintText: 'Give this memory a name',
                                  border: UnderlineInputBorder(),
                              ),
                              textCapitalization: TextCapitalization.sentences
                          ),
                          SizedBox(height: 16),
                          TextField(
                              controller: _textController, 
                              decoration: const InputDecoration(
                                  labelText: 'What happened?',
                                  border: OutlineInputBorder(),
                              ),
                              maxLines: 5,
                              textCapitalization: TextCapitalization.sentences,
                          ),
                          Text('$_charCount'),
                          SizedBox(height: 16),
                          OutlinedButton.icon(
                              onPressed: () async {
                                  final picked = await showDatePicker(
                                      context: context,
                                      initialDate: _selectedDate,  // The date shown when the picker opens
                                      firstDate: DateTime(2020),   // Earliest selectable date
                                      lastDate: DateTime.now()
                                  );
                                  // picked is null if the user dismissed the dialog without selecting
                                  if (picked != null) {
                                      setState(() => _selectedDate = picked);
                                  }
                              },
                              icon: const Icon(Icons.calendar_today),
                              label: Text(
                              'Date: ${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                              ),
                          ),
                          SizedBox(height: 16),
                          (_imagePath == null ) ?
                          OutlinedButton.icon(
                            label: Text('Add photo'),
                            onPressed: _pickPhoto,
                            icon: const Icon(Icons.photo_library),
                          ) :
                          ClipRRect(
                            borderRadius: BorderRadiusGeometry.all(Radius.circular(10)),
                            child: Image.file(File(_imagePath!), height: 160, width: double.infinity, fit: BoxFit.cover),
                          ),
                          if (_imagePath != null) ...[
                            TextButton(
                              onPressed: () => setState(() {
                                  _imagePath = null;
                              }),
                              child: Text('Remove photo')
                            )
                          ],
                          SizedBox(height: 16),
                          Text('Tags'),
                          SizedBox(height: 8),
                          Wrap(
                          spacing: 8,
                          children: availableTags.map((tag) {
                              return FilterChip(label: Text(tag), selected: _selectedTags.contains(tag), onSelected: (selected) {setState(() {
                              if (_selectedTags.contains(tag)) {
                                  _selectedTags.remove(tag);
                              } else {
                                  _selectedTags.add(tag);
                              }
                              });});
                          }).toList()
                          ),
                      ],
                  ),
              ),
            )
        );
    }
}