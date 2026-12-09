import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/book.dart';
import '../database/database_helper.dart';

class AddBookScreen extends StatefulWidget {
  const AddBookScreen({super.key});

  @override
  State<AddBookScreen> createState() => _AddBookScreenState();
}

class _AddBookScreenState extends State<AddBookScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  final _pagesController = TextEditingController();
  final _genreController = TextEditingController();
  bool _isRead = false;
  bool _isSaving = false;

  final List<String> _genres = [
    'Художня література',
    'Фантастика',
    'Детектив',
    'Наукова література',
    'Біографія',
    'Історія',
    'Психологія',
    'Бізнес',
    'Програмування',
    'Інше',
  ];

  String? _selectedGenre;

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _pagesController.dispose();
    _genreController.dispose();
    super.dispose();
  }

  Future<void> _saveBook() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final book = Book(
      title: _titleController.text.trim(),
      author: _authorController.text.trim(),
      pages: int.parse(_pagesController.text.trim()),
      genre: _selectedGenre ?? _genreController.text.trim(),
      isRead: _isRead,
    );

    try {
      await DatabaseHelper.instance.insertBook(book);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Книгу успішно додано!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Помилка: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Додати книгу'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Назва
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Назва книги *',
                prefixIcon: Icon(Icons.book),
              ),
              textCapitalization: TextCapitalization.sentences,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Введіть назву книги';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Автор
            TextFormField(
              controller: _authorController,
              decoration: const InputDecoration(
                labelText: 'Автор *',
                prefixIcon: Icon(Icons.person),
              ),
              textCapitalization: TextCapitalization.words,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Введіть автора';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Кількість сторінок
            TextFormField(
              controller: _pagesController,
              decoration: const InputDecoration(
                labelText: 'Кількість сторінок *',
                prefixIcon: Icon(Icons.pages),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Введіть кількість сторінок';
                }
                final pages = int.tryParse(value);
                if (pages == null || pages <= 0) {
                  return 'Введіть коректне число';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Жанр
            DropdownButtonFormField<String>(
              value: _selectedGenre,
              decoration: const InputDecoration(
                labelText: 'Жанр *',
                prefixIcon: Icon(Icons.category),
              ),
              items: _genres
                  .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                  .toList(),
              onChanged: (value) {
                setState(() => _selectedGenre = value);
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Оберіть жанр';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Статус прочитання
            SwitchListTile(
              title: const Text('Вже прочитана'),
              subtitle: Text(_isRead ? 'Так' : 'Ні'),
              value: _isRead,
              onChanged: (value) => setState(() => _isRead = value),
              secondary: Icon(
                _isRead ? Icons.check_circle : Icons.bookmark_border,
                color: _isRead ? Colors.green : null,
              ),
            ),
            const SizedBox(height: 24),

            // Кнопка збереження
            FilledButton.icon(
              onPressed: _isSaving ? null : _saveBook,
              icon: _isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
              label: Text(_isSaving ? 'Збереження...' : 'Зберегти книгу'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
