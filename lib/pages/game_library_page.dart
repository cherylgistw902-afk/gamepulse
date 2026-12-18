import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class GameLibraryPage extends StatefulWidget {
  const GameLibraryPage({super.key});

  @override
  State<GameLibraryPage> createState() => _GameLibraryPageState();
}

class _GameLibraryPageState extends State<GameLibraryPage> {
  final _client = Supabase.instance.client;
  List<Map<String, dynamic>> _games = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadGames();
  }

  Future<void> _loadGames() async {
    try {
      final data = await _client.from('games').select().order('name');
      setState(() {
        _games = List<Map<String, dynamic>>.from(data);
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  Future<void> _addGame() async {
    final nameController = TextEditingController();
    final versionController = TextEditingController();
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('添加游戏'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameController, decoration: const InputDecoration(labelText: '游戏名')),
            TextField(controller: versionController, decoration: const InputDecoration(labelText: '当前版本')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('取消')),
          FilledButton(
            onPressed: () async {
              if (nameController.text.trim().isEmpty) return;
              await _client.from('games').insert({
                'name': nameController.text.trim(),
                'current_version': versionController.text.trim(),
              });
              if (context.mounted) Navigator.pop(context);
              _loadGames();
            },
            child: const Text('保存'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('游戏库')),
      floatingActionButton: FloatingActionButton(
        onPressed: _addGame,
        child: const Icon(Icons.add),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _games.length,
              itemBuilder: (context, index) {
                final game = _games[index];
                return ListTile(
                  leading: const Icon(Icons.sports_esports),
                  title: Text(game['name'] ?? ''),
                  subtitle: Text('版本: ${game['current_version'] ?? '未知'}'),
                );
              },
            ),
    );
  }
}
