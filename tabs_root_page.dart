import 'package:flutter/material.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import 'books_list_page.dart';
import 'books_grid_page.dart';
import 'book_editor_form.dart';

class TabsRootPage extends StatefulWidget {
  const TabsRootPage({super.key});

  @override
  State<TabsRootPage> createState() => _TabsRootPageState();
}

class _TabsRootPageState extends State<TabsRootPage> with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final AuthService _auth = AuthService(ApiClient());

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showCreateBottomSheet() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => const Padding(
        padding: EdgeInsets.only(bottom: 16.0),
        child: SizedBox(height: 400, child: BooksFormSheet()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Books'),
        backgroundColor: Colors.lightBlue,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.list), text: 'List'),
            Tab(icon: Icon(Icons.grid_view), text: 'Grid'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await _auth.logout();
              if (!mounted) return;
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          BooksListPage(),
          BooksGridPage(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreateBottomSheet,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class BooksFormSheet extends StatelessWidget {
  const BooksFormSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(12.0),
      child: SingleChildScrollView(child: BookEditorForm()),
    );
  }
}


