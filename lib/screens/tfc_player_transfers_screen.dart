import 'package:flutter/material.dart';
import '../data/tfc_local_store.dart';
import '../models/tfc_models.dart';

const _transferBg = Color(0xFF06130F);
const _transferPanel = Color(0xFF10271D);
const _transferGold = Color(0xFFD7B45A);
const _transferPale = Color(0xFFF2D995);

/// Local transfer requests and review workflow. Final committee authority
/// requires authenticated server-side roles when the backend is connected.
class TfcPlayerTransfersScreen extends StatefulWidget {
  const TfcPlayerTransfersScreen({super.key, required this.urdu});
  final bool urdu;
  @override
  State<TfcPlayerTransfersScreen> createState() => _TfcPlayerTransfersScreenState();
}

class _TfcPlayerTransfersScreenState extends State<TfcPlayerTransfersScreen> {
  final _store = TfcLocalStore();
  List<TfcPlayer> _players = [];
  List<TfcClub> _clubs = [];
  List<TfcTransferRequest> _requests = [];
  bool _loading = true;
  String tr(String en, String ur) => widget.urdu ? ur : en;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final values = await Future.wait([_store.players(), _store.clubs(), _store.transfers()]);
    if (!mounted) return;
    setState(() {
      _players = values[0] as List<TfcPlayer>;
      _clubs = values[1] as List<TfcClub>;
      _requests = values[2] as List<TfcTransferRequest>;
      _loading = false;
    });
  }

  String _clubName(String id) {
    for (final club in _clubs) { if (club.id == id) return club.name; }
    return id;
  }
  String _playerName(String id) {
    for (final player in _players) { if (player.id == id) return player.fullName; }
    return id;
  }

  Future<void> _newRequest() async {
    final eligible = _players.where((p) => p.clubId != null && p.clubId!.isNotEmpty).toList();
    if (eligible.isEmpty || _clubs.length < 2) {
      _message(tr('Add players linked to a current club and at least two clubs before creating a transfer.', 'ٹرانسفر سے پہلے موجودہ کلب سے منسلک کھلاڑی اور کم از کم دو کلب شامل کریں۔'));
      return;
    }
    String playerId = eligible.first.id;
    String toClubId = _clubs.firstWhere((c) => c.id != eligible.first.clubId, orElse: () => _clubs.first).id;
    final note = TextEditingController();
    final result = await showDialog<Map<String, String>>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, setDialog) {
      final selected = eligible.firstWhere((p) => p.id == playerId);
      final destinations = _clubs.where((c) => c.id != selected.clubId).toList();
      if (!destinations.any((c) => c.id == toClubId)) toClubId = destinations.first.id;
      return AlertDialog(
        backgroundColor: _transferPanel,
        title: Text(tr('New player transfer', 'نیا پلیئر ٹرانسفر')),
        content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
          DropdownButtonFormField<String>(
            value: playerId, isExpanded: true, decoration: InputDecoration(labelText: tr('Player', 'کھلاڑی')),
            items: eligible.map((p) => DropdownMenuItem(value: p.id, child: Text(p.fullName, overflow: TextOverflow.ellipsis))).toList(),
            onChanged: (v) { if (v != null) setDialog(() { playerId = v; toClubId = _clubs.firstWhere((c) => c.id != eligible.firstWhere((p) => p.id == v).clubId).id; }); },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: toClubId, isExpanded: true, decoration: InputDecoration(labelText: tr('Destination club', 'نیا کلب')),
            items: destinations.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name, overflow: TextOverflow.ellipsis))).toList(),
            onChanged: (v) { if (v != null) setDialog(() => toClubId = v); },
          ),
          const SizedBox(height: 12),
          TextField(controller: note, maxLines: 2, decoration: InputDecoration(labelText: tr('Reason / note (optional)', 'وجہ / نوٹ (اختیاری)'))),
        ])),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tr('Cancel', 'منسوخ'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, {'player': playerId, 'club': toClubId}), child: Text(tr('Submit request', 'درخواست جمع کریں'))),
        ],
      );
    }));
    note.dispose();
    if (result == null) return;
    final player = eligible.firstWhere((p) => p.id == result['player']);
    final duplicate = _requests.any((r) => r.playerId == player.id && (r.status == TfcApprovalStatus.submitted || r.status == TfcApprovalStatus.underReview));
    if (duplicate) { _message(tr('This player already has a pending transfer request.', 'اس کھلاڑی کی ٹرانسفر درخواست پہلے سے زیرِ التوا ہے۔')); return; }
    final request = TfcTransferRequest(
      id: 'transfer-${DateTime.now().microsecondsSinceEpoch}',
      playerId: player.id, fromClubId: player.clubId!, toClubId: result['club']!,
      status: TfcApprovalStatus.submitted, submittedAt: DateTime.now().toUtc().toIso8601String(),
    );
    final updated = [..._requests, request];
    await _store.saveTransfers(updated);
    if (!mounted) return;
    setState(() => _requests = updated);
    _message(tr('Transfer request saved on this device for review.', 'ٹرانسفر درخواست جائزے کے لیے اسی موبائل میں محفوظ ہوگئی۔'));
  }

  Future<void> _review(TfcTransferRequest request, TfcApprovalStatus status) async {
    final updatedRequest = TfcTransferRequest(
      id: request.id, playerId: request.playerId, fromClubId: request.fromClubId,
      toClubId: request.toClubId, status: status, submittedAt: request.submittedAt,
    );
    final requests = _requests.map((r) => r.id == request.id ? updatedRequest : r).toList();
    var players = _players;
    if (status == TfcApprovalStatus.approved) {
      players = _players.map((p) => p.id == request.playerId
        ? TfcPlayer(id:p.id, fullName:p.fullName, dateOfBirth:p.dateOfBirth, bloodGroup:p.bloodGroup, photoPath:p.photoPath, clubId:request.toClubId, position:p.position, shirtNumber:p.shirtNumber, registrationNumber:p.registrationNumber, status:p.status, createdAt:p.createdAt, updatedAt:DateTime.now().toUtc().toIso8601String())
        : p).toList();
    }
    await _store.saveTransfers(requests);
    if (status == TfcApprovalStatus.approved) await _store.savePlayers(players);
    if (!mounted) return;
    setState(() { _requests = requests; _players = players; });
  }

  void _message(String value) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));

  String _status(TfcApprovalStatus value) => switch (value) {
    TfcApprovalStatus.approved => tr('Approved', 'منظور شدہ'),
    TfcApprovalStatus.rejected => tr('Rejected', 'مسترد'),
    TfcApprovalStatus.underReview => tr('Under review', 'زیرِ جائزہ'),
    _ => tr('Pending review', 'منظوری کا منتظر'),
  };

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: widget.urdu ? TextDirection.rtl : TextDirection.ltr,
    child: Scaffold(
      backgroundColor: _transferBg,
      appBar: AppBar(title: Text(tr('Player Transfers', 'پلیئر ٹرانسفر')), backgroundColor: _transferPanel),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _loading ? null : _newRequest,
        backgroundColor: _transferGold, foregroundColor: _transferBg,
        icon: const Icon(Icons.swap_horiz_rounded), label: Text(tr('New transfer', 'نیا ٹرانسفر')),
      ),
      body: _loading ? const Center(child: CircularProgressIndicator(color: _transferGold)) :
        _requests.isEmpty ? Center(child: Padding(padding: const EdgeInsets.all(28), child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.swap_horiz_rounded, size: 58, color: _transferGold),
          const SizedBox(height: 14),
          Text(tr('No transfer requests yet', 'ابھی کوئی ٹرانسفر درخواست موجود نہیں'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(tr('Create a request to move a registered player from one club to another.', 'رجسٹرڈ کھلاڑی کو ایک کلب سے دوسرے کلب منتقل کرنے کی درخواست بنائیں۔'), style: const TextStyle(color: Colors.white70), textAlign: TextAlign.center),
        ]))) : ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 90), children: [
          Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: _transferGold.withValues(alpha:.10), borderRadius: BorderRadius.circular(14), border: Border.all(color: _transferGold.withValues(alpha:.35))),
            child: Text(tr('Local workflow only: final TFC approval must be protected by authenticated committee roles on the future backend.', 'یہ فی الحال مقامی نظام ہے؛ حتمی TFC منظوری مستقبل کے محفوظ بیک اینڈ اور کمیٹی اکاؤنٹس سے ہوگی۔'), style: const TextStyle(color: _transferPale, fontSize: 12, height: 1.4))),
          const SizedBox(height: 12),
          ..._requests.reversed.map((r) {
            final pending = r.status == TfcApprovalStatus.submitted || r.status == TfcApprovalStatus.underReview;
            return Card(color: _transferPanel, margin: const EdgeInsets.only(bottom: 10), child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_playerName(r.playerId), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Row(children: [Expanded(child: Text(_clubName(r.fromClubId), style: const TextStyle(color: Colors.white70))), const Icon(Icons.arrow_forward_rounded, color: _transferGold), const SizedBox(width: 8), Expanded(child: Text(_clubName(r.toClubId), textAlign: TextAlign.end, style: const TextStyle(color: _transferPale, fontWeight: FontWeight.w700)))]),
              const SizedBox(height: 10),
              Row(children: [Chip(label: Text(_status(r.status)), backgroundColor: _transferGold.withValues(alpha:.15), labelStyle: const TextStyle(color: _transferPale)), const Spacer(), if (pending) ...[
                TextButton(onPressed: () => _review(r, TfcApprovalStatus.rejected), child: Text(tr('Reject', 'مسترد'))),
                FilledButton(onPressed: () => _review(r, TfcApprovalStatus.approved), child: Text(tr('Approve', 'منظور'))),
              ]]),
            ])));
          }),
        ]),
    ),
  );
}
