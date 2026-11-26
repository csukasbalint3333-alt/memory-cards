import 'package:flutter/material.dart';
import '../models/entry.dart';
import 'dart:io';
import 'package:intl/intl.dart';

class EntryScreen extends StatefulWidget {
  
  final Entry entry;

  const EntryScreen({super.key, required this.entry});
  @override
  State<EntryScreen> createState() => _EntryScreenState();
}

class _EntryScreenState extends State<EntryScreen> {

  @override
  void initState() {
    super.initState();
  }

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
    return Scaffold(
      backgroundColor: Color.alphaBlend(widget.entry.backgroundColor!, Colors.white),
      appBar: AppBar(
        title: Text(
          'Your Memory'
        ),
      ),
      body: Stack(
        children: [
          ListView(
            children: [Stack(
          children: [
            Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (widget.entry.imagePath != null) ...[
                          ClipRRect(
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                            child: Image.file(File(widget.entry.imagePath!), height: 200, width: double.infinity, fit: BoxFit.cover),
                          ),
                        ],
                        // Title
                        SizedBox(height: 8,),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                overflow: TextOverflow.visible,
                                widget.entry.title,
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
                          ]
                        ),
                        
                        const SizedBox(height: 8),
                        // Text preview — capped at 3 lines
                        Text(
                          widget.entry.text,
                          overflow: TextOverflow.visible,
                          style: TextStyle(color: Colors.white),
                        ),
                        //Example:
                        if (widget.entry.tags.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 4,
                            runSpacing: 4,
                            children: widget.entry.tags.map((tag) => Chip(
                              label: Text(tag, style: TextStyle(color: _tagColor(tag))),
                              backgroundColor: _tagColor(tag).withValues(alpha: 0.2),
                              side: BorderSide(color: _tagColor(tag))
                            )).toList(),
                          ),
                        ],
                      ],
                    ),
                  ),
                )
              ],
            ),
            ]
          )],
          ),
          Positioned(
              right: 16,
              bottom: 16,
              child: ClipRRect(
              borderRadius: BorderRadiusGeometry.all(Radius.circular(10)),
                child: Container(
                  color: const Color.fromARGB(200, 200, 168, 71),
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          DateFormat('yyyy MMM d').format(widget.entry.date),
                          textAlign: TextAlign.end,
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
            )

        ],
      )
    );
    /*return Scaffold(
      appBar: AppBar(
        title: const Text('Memory Card')
      ),
      body: Padding(
        padding: EdgeInsetsGeometry.all(16),
        child: Column(
          children: [
            Text(widget.entry.title)
          ]
        ),
      )
    );*/
  }
}