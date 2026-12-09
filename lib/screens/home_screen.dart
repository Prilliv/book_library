import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/book.dart';
import '../database/database_helper.dart';
import 'add_book_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  List<Book> _books = [];
  Map<String, int> _stats = {'total': 0, 'read': 0, 'unread': 0};
  bool _isLoading = true;

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  // null = всі, true = прочитані, false = непрочитані
  bool? _filterRead;

  @override
  void initState() {
    super.initState();
    _loadBooks();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadBooks() async {
    setState(() => _isLoading = true);

    List<Book> books;
    if (_searchQuery.isNotEmpty || _filterRead != null) {
      books = await _dbHelper.searchAndFilter(
        author: _searchQuery.isEmpty ? null : _searchQuery,
        isRead: _filterRead,
      );
    } else {
      books = await _dbHelper.getAllBooks();
    }

    final stats = await _dbHelper.getStatistics();

    setState(() {
      _books = books;
      _stats = stats;
      _isLoading = false;
    });
  }

  Future<void> _toggleReadStatus(Book book) async {
    await _dbHelper.updateReadStatus(book.id!, !book.isRead);
    _loadBooks();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            book.isRead
                ? 'Книгу позначено як непрочитану'
                : 'Книгу позначено як прочитану',
          ),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  Future<void> _deleteBook(Book book) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Видалити книгу?'),
        content: Text('Ви впевнені, що хочете видалити "${book.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Скасувати'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Видалити'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _dbHelper.deleteBook(book.id!);
      _loadBooks();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Книгу видалено')),
        );
      }
    }
  }

  void _openAddBookScreen() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddBookScreen()),
    );
    if (result == true) {
      _loadBooks();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('📚 Книжкова бібліотека'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadBooks,
            tooltip: 'Оновити',
          ),
        ],
      ),
      body: Column(
        children: [
          // Статистика
          _buildStatisticsCard(),

          // Пошук та фільтри
          _buildSearchAndFilters(),

          // Список книг
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _books.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: _books.length,
                        itemBuilder: (context, index) {
                          return _buildBookCard(_books[index]);
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddBookScreen,
        icon: const Icon(Icons.add),
        label: const Text('Додати книгу'),
      ),
    );
  }

  Widget _buildStatisticsCard() {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primaryContainer,
            Theme.of(context).colorScheme.secondaryContainer,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _statItem('Всього', _stats['total'] ?? 0, Icons.library_books),
          _statItem('Прочитано', _stats['read'] ?? 0, Icons.check_circle,
              color: Colors.green),
          _statItem('Непрочитано', _stats['unread'] ?? 0, Icons.bookmark_border,
              color: Colors.orange),
        ],
      ),
    );
  }

  Widget _statItem(String label, int value, IconData icon, {Color? color}) {
    return Column(
      children: [
        Icon(icon, color: color ?? Theme.of(context).colorScheme.primary),
        const SizedBox(height: 4),
        Text(
          '$value',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }

  Widget _buildSearchAndFilters() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Пошук за автором...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                        _loadBooks();
                      },
                    )
                  : null,
            ),
            onChanged: (value) {
              setState(() => _searchQuery = value);
              _loadBooks();
            },
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                FilterChip(
                  label: const Text('Всі'),
                  selected: _filterRead == null,
                  onSelected: (_) {
                    setState(() => _filterRead = null);
                    _loadBooks();
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Прочитані'),
                  selected: _filterRead == true,
                  avatar: const Icon(Icons.check, size: 18),
                  onSelected: (_) {
                    setState(() => _filterRead = true);
                    _loadBooks();
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Непрочитані'),
                  selected: _filterRead == false,
                  avatar: const Icon(Icons.bookmark_border, size: 18),
                  onSelected: (_) {
                    setState(() => _filterRead = false);
                    _loadBooks();
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.menu_book_outlined,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            _searchQuery.isNotEmpty || _filterRead != null
                ? 'Нічого не знайдено'
                : 'Бібліотека порожня',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          const SizedBox(height: 8),
          Text(
            _searchQuery.isNotEmpty || _filterRead != null
                ? 'Спробуйте змінити фільтри'
                : 'Додайте першу книгу!',
            style: TextStyle(color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildBookCard(Book book) {
    final dateFormat = DateFormat('dd.MM.yyyy');

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: book.isRead
              ? Colors.green.shade100
              : Theme.of(context).colorScheme.primaryContainer,
          child: Icon(
            book.isRead ? Icons.check : Icons.menu_book,
            color: book.isRead
                ? Colors.green
                : Theme.of(context).colorScheme.primary,
          ),
        ),
        title: Text(
          book.title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            decoration: book.isRead ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text('👤 ${book.author}'),
            Text('📖 ${book.pages} стор.  •  🏷 ${book.genre}'),
            Text('📅 Додано: ${dateFormat.format(book.addedDate)}'),
          ],
        ),
        isThreeLine: true,
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'toggle') {
              _toggleReadStatus(book);
            } else if (value == 'delete') {
              _deleteBook(book);
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'toggle',
              child: Row(
                children: [
                  Icon(
                    book.isRead ? Icons.bookmark_border : Icons.check_circle,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(book.isRead ? 'Непрочитана' : 'Прочитана'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, size: 20, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Видалити', style: TextStyle(color: Colors.red)),
                ],
              ),
            ),
          ],
        ),
        onTap: () => _toggleReadStatus(book),
      ),
    );
  }
}
