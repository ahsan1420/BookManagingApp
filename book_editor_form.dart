import 'package:flutter/material.dart';
import '../models/book.dart';
import '../services/api_client.dart';
import '../services/book_service.dart';

class BookEditorForm extends StatefulWidget {
  final Book? existing;
  const BookEditorForm({super.key, this.existing});

  @override
  State<BookEditorForm> createState() => _BookEditorFormState();
}

class _BookEditorFormState extends State<BookEditorForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _authorController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _coverController = TextEditingController();
  bool _saving = false;
  final BookService _books = BookService(ApiClient());

  @override
  void initState() {
    super.initState();
    if (widget.existing != null) {
      _titleController.text = widget.existing!.title;
      _authorController.text = widget.existing!.author;
      _descController.text = widget.existing!.description ?? '';
      _coverController.text = widget.existing!.coverUrl ?? '';
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    if (widget.existing == null) {
      final Book newBook = Book(
        id: '',
        title: _titleController.text.trim(),
        author: _authorController.text.trim(),
        description: _descController.text.trim().isEmpty ? null : _descController.text.trim(),
        coverUrl: _coverController.text.trim().isEmpty ? null : _coverController.text.trim(),
      );
      await _books.createBook(newBook);
    } else {
      widget.existing!.title = _titleController.text.trim();
      widget.existing!.author = _authorController.text.trim();
      widget.existing!.description = _descController.text.trim().isEmpty ? null : _descController.text.trim();
      widget.existing!.coverUrl = _coverController.text.trim().isEmpty ? null : _coverController.text.trim();
      await _books.updateBook(widget.existing!);
    }
    if (!mounted) return;
    setState(() => _saving = false);
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved')));
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: const [
              Icon(Icons.menu_book),
              SizedBox(width: 8),
              Text('Book Details', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ],
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _titleController,
            decoration: const InputDecoration(labelText: 'Title'),
            validator: (v) => (v ?? '').isNotEmpty ? null : 'Required',
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _authorController,
            decoration: const InputDecoration(labelText: 'Author'),
            validator: (v) => (v ?? '').isNotEmpty ? null : 'Required',
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _coverController,
            decoration: const InputDecoration(labelText: 'Cover URL (optional)'),
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _descController,
            maxLines: 4,
            decoration: const InputDecoration(labelText: 'Description'),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _saving ? null : () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: _saving ? null : _save,
                  child: _saving ? const CircularProgressIndicator() : const Text('Save'),
                ),
              )
            ],
          )
        ],
      ),
    );
  }
}


