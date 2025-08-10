// Flutter Deen Tracker - lib/main.dart
// Minimal offline Android app with: Prayer checklist, Quran tracker, Dhikr counter, Journal
// Uses shared_preferences for local persistence.

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(DeenTrackerApp());
}

class DeenTrackerApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Deen Tracker',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
      ),
      home: HomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  final List<Widget> _pages = [PrayerPage(), QuranPage(), DhikrPage(), JournalPage()];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Deen Tracker'),
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.schedule), label: 'Prayer'),
          BottomNavigationBarItem(icon: Icon(Icons.menu_book), label: 'Quran'),
          BottomNavigationBarItem(icon: Icon(Icons.repeat), label: 'Dhikr'),
          BottomNavigationBarItem(icon: Icon(Icons.note), label: 'Journal'),
        ],
      ),
    );
  }
}

// -------------------- Prayer Page --------------------
class PrayerPage extends StatefulWidget {
  @override
  _PrayerPageState createState() => _PrayerPageState();
}

class _PrayerPageState extends State<PrayerPage> {
  final List<String> prayers = ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'];
  Map<String, bool> done = {};
  String todayKey = DateTime.now().toIso8601String().substring(0, 10);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final sp = await SharedPreferences.getInstance();
    Map<String, bool> m = {};
    for (var p in prayers) {
      final key = 'prayer_${todayKey}_$p';
      m[p] = sp.getBool(key) ?? false;
    }
    setState(() => done = m);
  }

  Future<void> _toggle(String p) async {
    final sp = await SharedPreferences.getInstance();
    final key = 'prayer_${todayKey}_$p';
    final val = !(done[p] ?? false);
    await sp.setBool(key, val);
    setState(() => done[p] = val);
  }

  Future<void> _resetAll() async {
    final sp = await SharedPreferences.getInstance();
    for (var p in prayers) {
      final key = 'prayer_${todayKey}_$p';
      await sp.setBool(key, false);
    }
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Date: $todayKey', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
          SizedBox(height: 8),
          ...prayers.map((p) => Card(
                child: ListTile(
                  title: Text(p),
                  trailing: Checkbox(
                    value: done[p] ?? false,
                    onChanged: (_) => _toggle(p),
                  ),
                ),
              )),
          SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: _resetAll,
            icon: Icon(Icons.refresh),
            label: Text('Reset Today'),
            style: ElevatedButton.styleFrom(minimumSize: Size.fromHeight(48)),
          )
        ],
      ),
    );
  }
}

// -------------------- Quran Page --------------------
class QuranPage extends StatefulWidget {
  @override
  _QuranPageState createState() => _QuranPageState();
}

class _QuranPageState extends State<QuranPage> {
  int pages = 0;
  String key = 'quran_pages';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final sp = await SharedPreferences.getInstance();
    setState(() => pages = sp.getInt(key) ?? 0);
  }

  Future<void> _update(int delta) async {
    final sp = await SharedPreferences.getInstance();
    pages += delta;
    if (pages < 0) pages = 0;
    await sp.setInt(key, pages);
    setState(() {});
  }

  Future<void> _setManual() async {
    final controller = TextEditingController(text: pages.toString());
    final res = await showDialog<int?>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Set pages/verses read'),
        content: TextField(controller: controller, keyboardType: TextInputType.number),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, int.tryParse(controller.text)), child: Text('Set')),
        ],
      ),
    );
    if (res != null) {
      final sp = await SharedPreferences.getInstance();
      await sp.setInt(key, res);
      setState
