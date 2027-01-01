import 'package:flutter/material.dart';

class AddApplicationPage extends StatefulWidget {
  const AddApplicationPage({super.key, this.item});
  final Map<String, dynamic>? item;

  @override
  State<AddApplicationPage> createState() => _AddApplicationPageState();
}

class _AddApplicationPageState extends State<AddApplicationPage> {
  late final compay = TextEditingController(text: widget.item?['company']);
  late final position = TextEditingController(text: widget.item?['position']);
  late final url = TextEditingController(text: widget.item?['url']);
  late final notes = TextEditingController(text: widget.item?['notes']);

  @override
  void dispose() {
    compay.dispose();
    position.dispose();
    url.dispose();
    notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Application')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: compay,
              decoration: const InputDecoration(labelText: 'Company'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: position,
              decoration: const InputDecoration(labelText: 'Position'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: url,
              decoration: const InputDecoration(labelText: 'Job Link'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: notes,
              decoration: const InputDecoration(labelText: 'Notes'),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () {
                if (compay.text.trim().isEmpty || position.text.trim().isEmpty)
                  return;
                Navigator.of(context).pop({
                  'company': compay.text.trim(),
                  'position': position.text.trim(),
                  'url': url.text.trim(),
                  'notes': notes.text.trim(),
                });
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
