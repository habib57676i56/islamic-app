import 'dart:async';
import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'adhkar_data.dart';

void main() => runApp(const IslamicApp());

class IslamicApp extends StatelessWidget {
  const IslamicApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'تطبيقي الإسلامي',
      locale: const Locale('ar'),
      builder: (context, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF1B5E20),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;
  final _pages = const [PrayerPage(), AdhkarPage()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: _pages[_index]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.access_time), label: 'الصلاة'),
          NavigationDestination(icon: Icon(Icons.menu_book), label: 'الأذكار'),
        ],
      ),
    );
  }
}

// ---------------- أوقات الصلاة ----------------

class City {
  final String name;
  final double lat;
  final double lng;
  const City(this.name, this.lat, this.lng);
}

const cities = [
  City('دمشق', 33.5138, 36.2765),
  City('حلب', 36.2021, 37.1343),
  City('حمص', 34.7324, 36.7137),
  City('حماة', 35.1318, 36.7578),
  City('اللاذقية', 35.5317, 35.7898),
  City('طرطوس', 34.8890, 35.8866),
  City('إدلب', 35.9306, 36.6339),
  City('درعا', 32.6189, 36.1021),
  City('دير الزور', 35.3359, 40.1408),
  City('الرقة', 35.9528, 39.0079),
  City('الحسكة', 36.5024, 40.7477),
  City('القامشلي', 37.0522, 41.2158),
  City('مكة المكرمة', 21.3891, 39.8579),
  City('المدينة المنورة', 24.4672, 39.6024),
  City('الرياض', 24.7136, 46.6753),
  City('عمّان', 31.9454, 35.9284),
  City('بيروت', 33.8938, 35.5018),
  City('القاهرة', 30.0444, 31.2357),
  City('إسطنبول', 41.0082, 28.9784),
  City('برلين', 52.5200, 13.4050),
];

class PrayerPage extends StatefulWidget {
  const PrayerPage({super.key});
  @override
  State<PrayerPage> createState() => _PrayerPageState();
}

class _PrayerPageState extends State<PrayerPage> {
  int _cityIndex = 0;
  Timer? _timer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadCity();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadCity() async {
    final prefs = await SharedPreferences.getInstance();
    final i = prefs.getInt('city') ?? 0;
    if (mounted && i >= 0 && i < cities.length) setState(() => _cityIndex = i);
  }

  Future<void> _saveCity(int i) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('city', i);
  }

  PrayerTimes _timesFor(DateTime day) {
    final c = cities[_cityIndex];
    final params = CalculationMethod.muslim_world_league.getParameters();
    params.madhab = Madhab.shafi;
    return PrayerTimes(
        Coordinates(c.lat, c.lng), DateComponents.from(day), params);
  }

  List<MapEntry<String, DateTime>> _list(PrayerTimes t) => [
        MapEntry('الفجر', t.fajr.toLocal()),
        MapEntry('الشروق', t.sunrise.toLocal()),
        MapEntry('الظهر', t.dhuhr.toLocal()),
        MapEntry('العصر', t.asr.toLocal()),
        MapEntry('المغرب', t.maghrib.toLocal()),
        MapEntry('العشاء', t.isha.toLocal()),
      ];

  String _fmt(DateTime d) {
    final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final m = d.minute.toString().padLeft(2, '0');
    return '$h:$m ${d.hour >= 12 ? 'م' : 'ص'}';
  }

  String _countdown(Duration d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.inHours)}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}';
  }

  @override
  Widget build(BuildContext context) {
    final today = _list(_timesFor(_now));
    MapEntry<String, DateTime>? next;
    for (final e in today) {
      if (e.value.isAfter(_now)) {
        next = e;
        break;
      }
    }
    next ??= _list(_timesFor(_now.add(const Duration(days: 1)))).first;
    final remaining = next.value.difference(_now);
    final scheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        DropdownButtonFormField<int>(
          value: _cityIndex,
          decoration: const InputDecoration(
              labelText: 'المدينة', border: OutlineInputBorder()),
          items: [
            for (int i = 0; i < cities.length; i++)
              DropdownMenuItem(value: i, child: Text(cities[i].name)),
          ],
          onChanged: (v) {
            if (v == null) return;
            setState(() => _cityIndex = v);
            _saveCity(v);
          },
        ),
        const SizedBox(height: 16),
        Card(
          color: scheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text('الصلاة القادمة: ${next.key}',
                    style: const TextStyle(fontSize: 20)),
                const SizedBox(height: 8),
                Text(_fmt(next.value),
                    style: const TextStyle(
                        fontSize: 36, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text('متبقي ${_countdown(remaining)}',
                      style: const TextStyle(fontSize: 18)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        for (final e in today)
          Card(
            child: ListTile(
              title: Text(e.key, style: const TextStyle(fontSize: 18)),
              trailing: Text(_fmt(e.value),
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w600)),
              selected: e.key == next!.key && e.value == next.value,
            ),
          ),
        const SizedBox(height: 8),
        const Text(
          'طريقة الحساب: رابطة العالم الإسلامي، المذهب الشافعي للعصر.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }
}

// ---------------- الأذكار ----------------

class AdhkarPage extends StatelessWidget {
  const AdhkarPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Column(
        children: const [
          TabBar(tabs: [
            Tab(text: 'الصباح'),
            Tab(text: 'المساء'),
            Tab(text: 'بعد الصلاة'),
          ]),
          Expanded(
            child: TabBarView(children: [
              DhikrList(items: morningAdhkar),
              DhikrList(items: eveningAdhkar),
              DhikrList(items: afterPrayerAdhkar),
            ]),
          ),
        ],
      ),
    );
  }
}

class DhikrList extends StatefulWidget {
  final List<Dhikr> items;
  const DhikrList({super.key, required this.items});
  @override
  State<DhikrList> createState() => _DhikrListState();
}

class _DhikrListState extends State<DhikrList>
    with AutomaticKeepAliveClientMixin {
  late List<int> left = widget.items.map((e) => e.count).toList();

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: widget.items.length + 1,
      itemBuilder: (context, i) {
        if (i == widget.items.length) {
          return Center(
            child: TextButton.icon(
              onPressed: () => setState(
                  () => left = widget.items.map((e) => e.count).toList()),
              icon: const Icon(Icons.refresh),
              label: const Text('إعادة العدّاد'),
            ),
          );
        }
        final d = widget.items[i];
        final done = left[i] == 0;
        return Card(
          color: done ? Colors.green.shade50 : null,
          child: InkWell(
            onTap: done ? null : () => setState(() => left[i]--),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(d.text,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 20, height: 1.9)),
                  const SizedBox(height: 12),
                  Chip(
                    label: Text(done
                        ? 'تم ✓'
                        : 'اضغط للعدّ - متبقي ${left[i]} من ${d.count}'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
