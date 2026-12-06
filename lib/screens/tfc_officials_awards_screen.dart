import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _bg = Color(0xFF06130F);
const _panel = Color(0xFF10271D);
const _gold = Color(0xFFD7B45A);
const _pale = Color(0xFFF2D995);

/// Offline directory and honours drafts. These entries are local to this
/// device until the authenticated TFC backend is connected.
class TfcOfficialsAwardsScreen extends StatefulWidget {
  const TfcOfficialsAwardsScreen({super.key, required this.urdu, this.initialTab = 0});
  final bool urdu;
  final int initialTab;
  @override
  State<TfcOfficialsAwardsScreen> createState() => _TfcOfficialsAwardsScreenState();
}

class _TfcOfficialsAwardsScreenState extends State<TfcOfficialsAwardsScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 2, vsync: this, initialIndex: widget.initialTab.clamp(0, 1));
  final List<Map<String, String>> _officials = [];
  final List<Map<String, String>> _honours = [];
  bool _loading = true;
  String tr(String en, String ur) => widget.urdu ? ur : en;

  @override
  void initState() { super.initState(); _load(); }
  @override
  void dispose() { _tabs.dispose(); super.dispose(); }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    List<Map<String, String>> read(String key) {
      try {
        final raw = jsonDecode(prefs.getString(key) ?? '[]') as List;
        return raw.map((e) => Map<String, String>.from(e as Map)).toList();
      } catch (_) { return []; }
    }
    if (!mounted) return;
    setState(() { _officials.addAll(read('tfc.officials.local.v1')); _honours.addAll(read('tfc.honours.local.v1')); _loading = false; });
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('tfc.officials.local.v1', jsonEncode(_officials));
    await prefs.setString('tfc.honours.local.v1', jsonEncode(_honours));
  }

  Future<void> _add(bool honour) async {
    final name = TextEditingController();
    final role = TextEditingController();
    final detail = TextEditingController();
    final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: _panel,
      title: Text(honour ? tr('Add honour / legend','اعزاز / لیجنڈ شامل کریں') : tr('Add referee / coach','ریفری / کوچ شامل کریں')),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: name, decoration: InputDecoration(labelText: tr('Full name *','پورا نام *'))),
        TextField(controller: role, decoration: InputDecoration(labelText: honour ? tr('Award / title','اعزاز / عنوان') : tr('Role (Referee / Coach)','ذمہ داری (ریفری / کوچ)'))),
        TextField(controller: detail, maxLines: 2, decoration: InputDecoration(labelText: tr('Club, season or notes','کلب، سیزن یا تفصیل'))),
      ])),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr('Cancel','منسوخ'))), FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(tr('Save','محفوظ کریں')))],
    ));
    if (ok == true && name.text.trim().isNotEmpty && role.text.trim().isNotEmpty) {
      setState(() => (honour ? _honours : _officials).insert(0, {'name': name.text.trim(), 'role': role.text.trim(), 'detail': detail.text.trim()}));
      await _save();
    }
    name.dispose(); role.dispose(); detail.dispose();
  }

  Future<void> _remove(bool honour, int index) async {
    setState(() => (honour ? _honours : _officials).removeAt(index));
    await _save();
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: widget.urdu ? TextDirection.rtl : TextDirection.ltr,
    child: Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: const Color(0xFF08291D),
        title: Text(tr('Officials & Honours','آفیشلز اور اعزازات')),
        bottom: TabBar(controller: _tabs, indicatorColor: _gold, labelColor: _pale, tabs: [
          Tab(icon: const Icon(Icons.sports), text: tr('Referees & Coaches','ریفریز اور کوچز')),
          Tab(icon: const Icon(Icons.workspace_premium), text: tr('Awards & Legends','اعزازات اور لیجنڈز')),
        ]),
      ),
      body: _loading ? const Center(child: CircularProgressIndicator()) : TabBarView(controller: _tabs, children: [
        _list(false), _list(true),
      ]),
    ),
  );

  Widget _list(bool honour) {
    final items = honour ? _honours : _officials;
    return Column(children: [
      Container(
        margin: const EdgeInsets.all(14), padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(color: _gold.withValues(alpha: .09), borderRadius: BorderRadius.circular(14), border: Border.all(color: _gold.withValues(alpha: .3))),
        child: Text(tr('Entries are saved on this device as working drafts. Official publishing, staff permissions and multi-device sync will be enabled with the secure TFC backend.', 'یہ اندراجات فی الحال اسی موبائل میں ابتدائی مسودے کے طور پر محفوظ ہیں۔ سرکاری اشاعت، عملے کی اجازت اور دوسرے موبائلز کے ساتھ سنک محفوظ TFC بیک اینڈ کے بعد فعال ہوگا۔'), style: const TextStyle(color: _pale, fontSize: 12, height: 1.45)),
      ),
      Expanded(child: items.isEmpty
        ? Center(child: Text(honour ? tr('No honours added yet','ابھی کوئی اعزاز شامل نہیں') : tr('No officials added yet','ابھی کوئی آفیشل شامل نہیں'), style: const TextStyle(color: Colors.white60)))
        : ListView.builder(padding: const EdgeInsets.fromLTRB(14, 0, 14, 90), itemCount: items.length, itemBuilder: (ctx, i) {
          final item = items[i];
          return Card(color: _panel, child: ListTile(
            leading: CircleAvatar(backgroundColor: _gold.withValues(alpha: .15), child: Icon(honour ? Icons.emoji_events : Icons.sports, color: _pale)),
            title: Text(item['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.w800)),
            subtitle: Text([item['role'], item['detail']].where((e) => (e ?? '').isNotEmpty).join(' • ')),
            trailing: IconButton(icon: const Icon(Icons.delete_outline, color: Colors.white54), onPressed: () => _remove(honour, i)),
          ));
        })),
      Align(alignment: Alignment.bottomRight, child: Padding(padding: const EdgeInsets.all(18), child: FloatingActionButton.extended(
        backgroundColor: _gold, foregroundColor: _bg, onPressed: () => _add(honour),
        icon: const Icon(Icons.add), label: Text(tr('Add entry','اندراج شامل کریں')),
      ))),
    ]);
  }
}
