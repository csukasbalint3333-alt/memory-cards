import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/entry.dart';
import 'dart:io';
import '../screens/entry_screen.dart';


class EntryCard extends StatelessWidget {
  Entry entry;
  Future<void> Function() edit;

  EntryCard({super.key, required this.entry, required this.edit});

  Color _tagColor(String tag) {
    const colors = {
      'Travel': Colors.blue,
      'Food': Colors.orange,
      'Erasmus': Colors.purple,
      'Ideas': Colors.green,
      'Culture': Colors.red,
      'Other': Colors.grey,
    };
    return colors[tag] ?? Colors.grey;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 8,
      color: entry.backgroundColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        onTap: () async {
          await Navigator.push<void>(
            context,
            MaterialPageRoute(builder: (_) => EntryScreen(entry: entry))
          );
        },
        title: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (entry.imagePath != null) ...[
                          ClipRRect(
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                            child: Image.file(File(entry.imagePath!), height: 160, width: double.infinity, fit: BoxFit.cover),
                          ),
                        ],
                        // Title
                        SizedBox(height: 8,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                overflow: TextOverflow.ellipsis,
                                maxLines: 2,
                                entry.title,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: const Color.fromARGB(255, 255, 236, 167),
                                  fontSize: 25,
                                  letterSpacing: 1.5,
                                  fontStyle: FontStyle.italic,
                                  height: 1
                                )
                              )
                            ),
                            const SizedBox(height: 16),
                            ClipRRect(
                              borderRadius: BorderRadius.all(Radius.circular(10)),
                                child: Container(
                                  color: const Color.fromARGB(150, 200, 168, 71),
                                  child: Padding(
                                    padding: const EdgeInsets.all(6),
                                    child: Row(
                                      children: [
                                        Text(
                                          DateFormat('yyyy MMM d').format(entry.date),
                                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                            //color: Colors.grey,
                                            color: const Color.fromARGB(255, 255, 216, 76)
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.only(left: 6),
                                          child: Icon(Icons.auto_stories, size: 16, color: Colors.amberAccent)
                                        )
                                      ],
                                    )
                                    
                                  ),
                                ),
                            ),
                          ]
                        ),
                        
                        const SizedBox(height: 16),
                        // Text preview — capped at 3 lines
                        Text(
                          entry.text,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: Colors.white),
                        ),
                        //Example:
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // Chips take up available space on the left (if any exist)
                            Expanded(
                              child: entry.tags.isNotEmpty
                                  ? Wrap(
                                      spacing: 4,
                                      runSpacing: 4,
                                      children: entry.tags.map((tag) => Chip(
                                        label: Text(tag, style: TextStyle(color: _tagColor(tag))),
                                        backgroundColor: _tagColor(tag).withValues(alpha: 0.2),
                                        side: BorderSide(color: _tagColor(tag)),
                                      )).toList(),
                                    )
                                  : const SizedBox.shrink(), // Empty space if no tags
                            ),
                            const SizedBox(width: 8),
                            // Edit button sits on the right side
                            FilledButton(
                              onPressed: edit,
                              child: const Icon(Icons.edit, size: 20),
                            ),
                          ],
                        )
                      ],
                    ),
                  ),
                ),
              ],
            ),
            
      )
    );
  }
}
