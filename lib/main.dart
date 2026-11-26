import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const PetDiaryApp());
}

class PetDiaryApp extends StatelessWidget {
  const PetDiaryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: '寵物幸福日記',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFD98268),
        ),
        scaffoldBackgroundColor: const Color(0xFFFFFAF6),
      ),
      home: const HomePage(),
    );
  }
}

class DiaryEntry {
  const DiaryEntry({
    required this.title,
    required this.description,
    required this.date,
  });

  final String title;
  final String description;
  final DateTime date;

  Map<String, dynamic> toJson() => {
        'title': title,
        'description': description,
        'date': date.toIso8601String(),
      };

  factory DiaryEntry.fromJson(Map<String, dynamic> json) {
    return DiaryEntry(
      title: json['title'] as String,
      description: json['description'] as String,
      date: DateTime.parse(json['date'] as String),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<DiaryEntry> _entries = [];
  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();
  bool _isLoading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  Future<void> _loadEntries() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      final savedData = await _prefs.getString('diary_entries');
      final loadedEntries = <DiaryEntry>[];

      if (savedData != null) {
        final decoded = jsonDecode(savedData) as List<dynamic>;
        loadedEntries.addAll(
          decoded.map(
            (item) => DiaryEntry.fromJson(item as Map<String, dynamic>),
          ),
        );
      }

      if (!mounted) return;
      setState(() {
        _entries
          ..clear()
          ..addAll(loadedEntries);
        _isLoading = false;
      });
    } catch (error) {
      debugPrint('讀取日記失敗：$error');
      if (mounted) {
        setState(() {
          _loadError = '日記載入失敗，請確認儲存資料後重試。';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _saveEntries() async {
    final data = jsonEncode(
      _entries.map((entry) => entry.toJson()).toList(),
    );
    await _prefs.setString('diary_entries', data);
  }

  Future<void> _addDiary() async {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();

    final entry = await showDialog<DiaryEntry>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('新增日記'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: '日記標題',
                  hintText: '例如：今天去散步',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: '日記內容',
                  hintText: '記下今天和毛孩的小故事',
                  alignLabelWithHint: true,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () {
                final title = titleController.text.trim();
                if (title.isEmpty) return;

                Navigator.pop(
                  dialogContext,
                  DiaryEntry(
                    title: title,
                    description: descriptionController.text.trim(),
                    date: DateTime.now(),
                  ),
                );
              },
              child: const Text('儲存'),
            ),
          ],
        );
      },
    );

    titleController.dispose();
    descriptionController.dispose();

    if (entry != null) {
      setState(() {
        _entries.insert(0, entry);
      });

      try {
        await _saveEntries();
      } catch (error) {
        debugPrint('儲存日記失敗：$error');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('日記尚未保存到裝置。'),
              action: SnackBarAction(
                label: '重試',
                onPressed: _retrySave,
              ),
            ),
          );
        }
      }
    }
  }

  Future<void> _retrySave() async {
    try {
      await _saveEntries();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('日記已保存。')),
        );
      }
    } catch (error) {
      debugPrint('重試保存日記失敗：$error');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('保存仍然失敗，請稍後再試。')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('寵物幸福日記')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_loadError!, textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: _loadEntries,
                          icon: const Icon(Icons.refresh),
                          label: const Text('重新載入'),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    const Text(
                      '今天也要記錄毛孩的幸福時光 🐾',
                      style:
                          TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 18),
                    const Card(
                      color: Color(0xFFFFE8DC),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.white,
                          child: Text('🐾', style: TextStyle(fontSize: 24)),
                        ),
                        title: Text('我的毛孩'),
                        subtitle: Text('毛孩資料設定功能尚未開放'),
                      ),
                    ),
                    const SizedBox(height: 26),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          '最近日記',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: _addDiary,
                          icon: const Icon(Icons.add),
                          label: const Text('新增'),
                        ),
                      ],
                    ),
                    if (_entries.isEmpty)
                      Card(
                        color: Colors.white,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 28,
                            horizontal: 18,
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.photo_camera_back_outlined,
                                size: 46,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                '還沒有日記',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text('記下今天的小事，留住和毛孩的回憶。'),
                              const SizedBox(height: 14),
                              FilledButton.icon(
                                onPressed: _addDiary,
                                icon: const Icon(Icons.add),
                                label: const Text('寫下第一篇日記'),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      ..._entries.map(
                        (entry) => Card(
                          color: Colors.white,
                          child: ListTile(
                            leading: const CircleAvatar(
                              child: Icon(Icons.edit_note),
                            ),
                            title: Text(entry.title),
                            subtitle: Text(
                              '${entry.date.month}/${entry.date.day}  '
                              '${entry.description}',
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
    );
  }
}
