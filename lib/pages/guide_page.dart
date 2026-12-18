import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class GuidePage extends StatefulWidget {
  const GuidePage({super.key});

  @override
  State<GuidePage> createState() => _GuidePageState();
}

class _GuidePageState extends State<GuidePage> {
  final _client = Supabase.instance.client;
  final _searchController = TextEditingController();
  List<Map<String, dynamic>> _guides = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadGuides();
  }

  Future<void> _loadGuides({String? keyword}) async {
    setState(() => _loading = true);
    try {
      final data = await _client.from('guides').select().order('created_at', ascending: false);
      List<Map<String, dynamic>> list = List<Map<String, dynamic>>.from(data);
      if (keyword != null && keyword.isNotEmpty) {
        list = list.where((g) =>
            (g['title'] ?? '').toString().toLowerCase().contains(keyword.toLowerCase()) ||
            (g['summary'] ?? '').toString().toLowerCase().contains(keyword.toLowerCase())
        ).toList();
      }
      setState(() {
        _guides = list;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('攻略')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: '搜索攻略',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: () => _loadGuides(keyword: _searchController.text.trim()),
                ),
              ),
              onSubmitted: (v) => _loadGuides(keyword: v.trim()),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: _guides.length,
                    itemBuilder: (context, index) {
                      final guide = _guides[index];
                      return ListTile(
                        title: Text(guide['title'] ?? ''),
                        subtitle: Text(guide['summary'] ?? ''),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
