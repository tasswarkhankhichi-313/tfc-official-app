import 'dart:io';
import 'package:flutter/material.dart';
import '../data/tfc_local_store.dart';
import '../models/tfc_models.dart';

class TfcLocalAdminReviewScreen extends StatefulWidget {
  const TfcLocalAdminReviewScreen({super.key, required this.urdu});
  final bool urdu;
  @override
  State<TfcLocalAdminReviewScreen> createState() => _TfcLocalAdminReviewScreenState();
}

class _TfcLocalAdminReviewScreenState extends State<TfcLocalAdminReviewScreen>
    with SingleTickerProviderStateMixin {
  late final _tabs = TabController(length: 2, vsync: this);
  final _store = TfcLocalStore();
  List<TfcPlayer> _players = [];
  List<TfcClub> _clubs = [];
  bool _loading = true;
  bool _busy = false;
  String tr(String en, String ur) => widget.urdu ? ur : en;

  @override
  void initState() { super.initState(); _load(); }
  @override
  void dispose() { _tabs.dispose(); super.dispose(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    final values = await Future.wait([_store.players(), _store.clubs()]);
    if (!mounted) return;
    setState(() {
      _players = values[0] as List<TfcPlayer>;
      _clubs = values[1] as List<TfcClub>;
      _loading = false;
    });
  }

  bool _isPending(TfcApprovalStatus s) =>
      s == TfcApprovalStatus.draft ||
      s == TfcApprovalStatus.submitted ||
      s == TfcApprovalStatus.underReview ||
      s == TfcApprovalStatus.moreInfoRequired;

  String _status(TfcApprovalStatus s) => switch (s) {
    TfcApprovalStatus.approved || TfcApprovalStatus.active => tr('Approved', 'منظور شدہ'),
    TfcApprovalStatus.rejected => tr('Rejected', 'مسترد'),
    TfcApprovalStatus.underReview => tr('Under review', 'زیرِ جائزہ'),
    TfcApprovalStatus.moreInfoRequired => tr('More information required', 'مزید معلومات درکار'),
    TfcApprovalStatus.suspended => tr('Suspended', 'معطل'),
    TfcApprovalStatus.submitted => tr('Submitted', 'جمع شدہ'),
    _ => tr('Draft', 'نامکمل مسودہ'),
  };

  Future<bool> _confirm(String title, String message, String action) async {
    return await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF10271D),
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr('Cancel', 'واپس'))),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFD7B45A), foregroundColor: const Color(0xFF06130F)),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(action),
          ),
        ],
      ),
    ) ?? false;
  }

  Future<void> _setPlayer(TfcPlayer p, TfcApprovalStatus status) async {
    final approved = status == TfcApprovalStatus.approved;
    final ok = await _confirm(
      approved ? tr('Approve player?', 'کھلاڑی منظور کریں؟') : tr('Update player status?', 'کھلاڑی کی حیثیت تبدیل کریں؟'),
      '${p.fullName}\n\n${_status(status)}',
      approved ? tr('Approve', 'منظور کریں') : tr('Confirm', 'تصدیق کریں'),
    );
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    final updated = _players.map((x) => x.id == p.id ? TfcPlayer(
      id: x.id, fullName: x.fullName, dateOfBirth: x.dateOfBirth,
      bloodGroup: x.bloodGroup, photoPath: x.photoPath, clubId: x.clubId,
      position: x.position, shirtNumber: x.shirtNumber,
      registrationNumber: x.registrationNumber, status: status,
      createdAt: x.createdAt, updatedAt: DateTime.now().toUtc().toIso8601String(),
    ) : x).toList();
    await _store.savePlayers(updated);
    if (mounted) setState(() { _players = updated; _busy = false; });
  }

  Future<void> _setClub(TfcClub c, TfcApprovalStatus status) async {
    final approved = status == TfcApprovalStatus.approved;
    final ok = await _confirm(
      approved ? tr('Approve club?', 'کلب منظور کریں؟') : tr('Update club status?', 'کلب کی حیثیت تبدیل کریں؟'),
      '${c.name}\n\n${_status(status)}',
      approved ? tr('Approve', 'منظور کریں') : tr('Confirm', 'تصدیق کریں'),
    );
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    final updated = _clubs.map((x) => x.id == c.id ? TfcClub(
      id: x.id, name: x.name, logoPath: x.logoPath, managerPhotoPath: x.managerPhotoPath, ownerName: x.ownerName, ownerPhotoPath: x.ownerPhotoPath, address: x.address,
      chairmanName: x.chairmanName, contactPhone: x.contactPhone,
      status: status, foundedOn: x.foundedOn, createdAt: x.createdAt,
      updatedAt: DateTime.now().toUtc().toIso8601String(),
    ) : x).toList();
    await _store.saveClubs(updated);
    if (mounted) setState(() { _clubs = updated; _busy = false; });
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: widget.urdu ? TextDirection.rtl : TextDirection.ltr,
    child: Scaffold(
      backgroundColor: const Color(0xFF06130F),
      appBar: AppBar(
        backgroundColor: const Color(0xFF08291D),
        title: Text(tr('Registration Review', 'رجسٹریشن کا جائزہ')),
        actions: [IconButton(onPressed: _busy ? null : _load, tooltip: tr('Refresh', 'تازہ کریں'), icon: const Icon(Icons.refresh_rounded))],
        bottom: TabBar(controller: _tabs, indicatorColor: const Color(0xFFD7B45A), tabs: [
          Tab(text: '${tr('Players', 'کھلاڑی')} (${_players.where((p) => _isPending(p.status)).length})'),
          Tab(text: '${tr('Clubs', 'کلبز')} (${_clubs.where((c) => _isPending(c.status)).length})'),
        ]),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(children: [
              Container(
                margin: const EdgeInsets.all(12), padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0x22D7B45A),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0x66D7B45A)),
                ),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Icon(Icons.info_outline, color: Color(0xFFF2D995)),
                  const SizedBox(width: 9),
                  Expanded(child: Text(
                    tr(
                      'Local development review only. Decisions are saved on this device and are not shared with other users. Secure committee approval needs a central backend.',
                      'یہ فی الحال مقامی ڈویلپمنٹ جائزہ ہے۔ فیصلے صرف اسی موبائل میں محفوظ ہوتے ہیں، دوسرے صارفین تک نہیں پہنچتے۔ محفوظ کمیٹی منظوری کے لیے مرکزی سرور درکار ہوگا۔',
                    ),
                    style: const TextStyle(color: Color(0xFFF2D995), fontSize: 12, height: 1.4),
                  )),
                ]),
              ),
              if (_busy) const LinearProgressIndicator(minHeight: 2, color: Color(0xFFD7B45A)),
              Expanded(child: TabBarView(controller: _tabs, children: [_playerList(), _clubList()])),
            ]),
    ),
  );

  Widget _empty(String text) => Center(child: Text(text, style: const TextStyle(color: Colors.white60)));

  Widget _playerList() {
    final pending = _players.where((p) => _isPending(p.status)).toList();
    final processed = _players.where((p) => !_isPending(p.status)).toList();
    if (_players.isEmpty) return _empty(tr('No player registrations yet', 'ابھی کوئی کھلاڑی رجسٹریشن موجود نہیں'));
    return ListView(padding: const EdgeInsets.all(12), children: [
      _sectionTitle(tr('Pending applications', 'زیرِ التوا درخواستیں'), pending.length),
      ...pending.map((p) => Card(
        color: const Color(0xFF10271D),
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: const Color(0xFF174D35),
            backgroundImage: p.photoPath != null && File(p.photoPath!).existsSync() ? FileImage(File(p.photoPath!)) : null,
            child: p.photoPath == null ? const Icon(Icons.person, color: Color(0xFFD7B45A)) : null,
          ),
          title: Text(p.fullName, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text('${p.position.name} • ${_status(p.status)}\n${p.registrationNumber ?? ''}'),
          isThreeLine: true,
          trailing: _actions((s) => _setPlayer(p, s)),
        ),
      )),
      if (processed.isNotEmpty) _sectionTitle(tr('Reviewed registrations', 'جائزہ شدہ رجسٹریشن'), processed.length),
      ...processed.map((p) => ListTile(
        leading: const Icon(Icons.person_outline, color: Color(0xFFD7B45A)),
        title: Text(p.fullName),
        subtitle: Text('${p.position.name} • ${_status(p.status)}'),
        trailing: _actions((s) => _setPlayer(p, s)),
      )),
    ]);
  }

  Widget _clubList() {
    final pending = _clubs.where((c) => _isPending(c.status)).toList();
    final processed = _clubs.where((c) => !_isPending(c.status)).toList();
    if (_clubs.isEmpty) return _empty(tr('No club registrations yet', 'ابھی کوئی کلب رجسٹریشن موجود نہیں'));
    return ListView(padding: const EdgeInsets.all(12), children: [
      _sectionTitle(tr('Pending applications', 'زیرِ التوا درخواستیں'), pending.length),
      ...pending.map((c) => Card(
        color: const Color(0xFF10271D),
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: const Color(0xFF174D35),
            backgroundImage: c.logoPath != null && File(c.logoPath!).existsSync() ? FileImage(File(c.logoPath!)) : null,
            child: c.logoPath == null ? const Icon(Icons.shield_outlined, color: Color(0xFFD7B45A)) : null,
          ),
          title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text('${c.address ?? tr('Address not provided', 'پتہ درج نہیں')}\n${_status(c.status)}'),
          isThreeLine: true,
          trailing: _actions((s) => _setClub(c, s)),
        ),
      )),
      if (processed.isNotEmpty) _sectionTitle(tr('Reviewed registrations', 'جائزہ شدہ رجسٹریشن'), processed.length),
      ...processed.map((c) => ListTile(
        leading: const Icon(Icons.shield_outlined, color: Color(0xFFD7B45A)),
        title: Text(c.name),
        subtitle: Text(_status(c.status)),
        trailing: _actions((s) => _setClub(c, s)),
      )),
    ]);
  }

  Widget _sectionTitle(String title, int count) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 12, 4, 6),
    child: Row(children: [
      Expanded(child: Text(title, style: const TextStyle(color: Color(0xFFF2D995), fontWeight: FontWeight.w800))),
      CircleAvatar(radius: 13, backgroundColor: const Color(0xFFD7B45A), child: Text('$count', style: const TextStyle(color: Color(0xFF06130F), fontSize: 11, fontWeight: FontWeight.bold))),
    ]),
  );

  Widget _actions(ValueChanged<TfcApprovalStatus> onSelected) => PopupMenuButton<TfcApprovalStatus>(
    enabled: !_busy,
    icon: const Icon(Icons.more_vert, color: Color(0xFFD7B45A)),
    onSelected: onSelected,
    itemBuilder: (_) => [
      PopupMenuItem(value: TfcApprovalStatus.approved, child: Text(tr('Approve', 'منظور کریں'))),
      PopupMenuItem(value: TfcApprovalStatus.underReview, child: Text(tr('Under review', 'زیرِ جائزہ'))),
      PopupMenuItem(value: TfcApprovalStatus.moreInfoRequired, child: Text(tr('More information required', 'مزید معلومات درکار'))),
      PopupMenuItem(value: TfcApprovalStatus.rejected, child: Text(tr('Reject', 'مسترد کریں'))),
    ],
  );
}
