import 'package:flutter/material.dart';
import '../data/tfc_local_store.dart';
import '../models/tfc_models.dart';
import '../models/tfc_season_standings.dart';

const _bg = Color(0xFF06130F);
const _green = Color(0xFF08291D);
const _panel = Color(0xFF102B20);
const _gold = Color(0xFFD7B45A);
const _muted = Color(0xFF9EADA5);

class TfcMatchCentreScreen extends StatefulWidget {
  const TfcMatchCentreScreen({super.key, required this.urdu});
  final bool urdu;
  @override
  State<TfcMatchCentreScreen> createState() => _TfcMatchCentreScreenState();
}

class _TfcMatchCentreScreenState extends State<TfcMatchCentreScreen> {
  final _store = TfcLocalStore();
  List<TfcMatch> _matches = [];
  List<TfcTournament> _tournaments = [];
  bool _loading = true;
  String tr(String en, String ur) => widget.urdu ? ur : en;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final values = await Future.wait([_store.matches(), _store.tournaments()]);
    if (!mounted) return;
    setState(() {
      _matches = values[0] as List<TfcMatch>;
      _tournaments = values[1] as List<TfcTournament>;
      _loading = false;
    });
  }

  String _teamName(String id) => id;

  String _teamKey(String name) => name.trim().toLowerCase();

  Future<void> _syncSeasonStanding(TfcMatch match) async {
    final tournament = _tournaments.where((t) => t.id == match.tournamentId).firstOrNull;
    final records = await _store.seasonMatches();
    records.removeWhere((r) => r.id == 'match-${match.id}');
    if (match.status == TfcMatchStatus.fullTime && tournament != null) {
      final kickoffYear = match.kickoff != null && match.kickoff!.length >= 4
          ? int.tryParse(match.kickoff!.substring(0, 4))
          : null;
      final year = int.tryParse(tournament.season ?? '') ?? kickoffYear ?? DateTime.now().year;
      records.add(TfcSeasonMatchRecord(
        id: 'match-${match.id}',
        seasonYear: year,
        tournamentName: tournament.name,
        homeTeamId: _teamKey(match.homeClubId),
        homeTeamName: match.homeClubId,
        awayTeamId: _teamKey(match.awayClubId),
        awayTeamName: match.awayClubId,
        homeGoals: match.homeScore,
        awayGoals: match.awayScore,
        matchDate: match.kickoff ?? DateTime.now().toIso8601String().substring(0, 10),
        isConfirmed: false,
      ));
    }
    await _store.saveSeasonMatches(records);
  }

  Future<void> _addMatch() async {
    if (_tournaments.isEmpty) {
      _message(tr('Create a tournament first, then add its fixtures.', 'پہلے ٹورنامنٹ بنائیں، پھر اس کے میچ شامل کریں۔'));
      return;
    }
    final result = await showDialog<TfcMatch>(
      context: context,
      builder: (_) => _MatchEditor(urdu: widget.urdu, tournaments: _tournaments),
    );
    if (result == null) return;
    final updated = [..._matches, result];
    await _store.saveMatches(updated);
    await _syncSeasonStanding(result);
    if (!mounted) return;
    setState(() => _matches = updated);
  }

  Future<void> _editMatch(TfcMatch match) async {
    final result = await showDialog<TfcMatch>(
      context: context,
      builder: (_) => _MatchEditor(urdu: widget.urdu, tournaments: _tournaments, match: match),
    );
    if (result == null) return;
    final updated = _matches.map((m) => m.id == match.id ? result : m).toList();
    await _store.saveMatches(updated);
    await _syncSeasonStanding(result);
    if (!mounted) return;
    setState(() => _matches = updated);
  }

  void _message(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  String _status(TfcMatchStatus status) => switch (status) {
    TfcMatchStatus.scheduled => tr('Scheduled', 'شیڈولڈ'),
    TfcMatchStatus.live => tr('Live', 'لائیو'),
    TfcMatchStatus.halfTime => tr('Half Time', 'ہاف ٹائم'),
    TfcMatchStatus.fullTime => tr('Full Time', 'فل ٹائم'),
    TfcMatchStatus.postponed => tr('Postponed', 'ملتوی'),
    TfcMatchStatus.cancelled => tr('Cancelled', 'منسوخ'),
  };

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: widget.urdu ? TextDirection.rtl : TextDirection.ltr,
    child: Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _green,
        title: Text(tr('Match Centre', 'میچ سینٹر')),
        actions: [IconButton(onPressed: _load, icon: const Icon(Icons.refresh_rounded))],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addMatch,
        backgroundColor: _gold,
        foregroundColor: _green,
        icon: const Icon(Icons.add_rounded),
        label: Text(tr('Add fixture', 'میچ شامل کریں')),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: _gold))
          : _matches.isEmpty
              ? Center(child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.sports_soccer_rounded, color: _gold, size: 62),
                    const SizedBox(height: 15),
                    Text(tr('No fixtures added yet', 'ابھی کوئی میچ شامل نہیں کیا گیا'), style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 8),
                    Text(tr('Add a fixture from one of your saved tournaments. You can set its date, time, venue and score.', 'اپنے محفوظ ٹورنامنٹ کا میچ شامل کریں۔ تاریخ، وقت، مقام اور اسکور درج کیا جا سکتا ہے۔'), textAlign: TextAlign.center, style: const TextStyle(color: _muted, height: 1.5)),
                  ]),
                ))
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 100),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [Color(0xFF174D35), _green]),
                        borderRadius: BorderRadius.circular(17),
                        border: Border.all(color: _gold.withValues(alpha: .45)),
                      ),
                      child: Row(children: [
                        const Icon(Icons.event_available_rounded, color: _gold, size: 30),
                        const SizedBox(width: 12),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(tr('TFC FIXTURES & RESULTS', 'ٹی ایف سی میچ شیڈول اور نتائج'), style: const TextStyle(color: Color(0xFFF2D995), fontWeight: FontWeight.w900, letterSpacing: .6)),
                          const SizedBox(height: 4),
                          Text('${_matches.length} ${tr('matches recorded on this device', 'میچ اس ڈیوائس میں محفوظ ہیں')}', style: const TextStyle(color: _muted, fontSize: 11)),
                        ])),
                      ]),
                    ),
                    const SizedBox(height: 13),
                    for (final match in [..._matches]..sort((a,b) => (a.kickoff ?? '').compareTo(b.kickoff ?? '')))
                      Card(
                        color: _panel,
                        margin: const EdgeInsets.only(bottom: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17), side: BorderSide(color: _gold.withValues(alpha: .2))),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(17),
                          onTap: () => _editMatch(match),
                          child: Padding(
                            padding: const EdgeInsets.all(15),
                            child: Column(children: [
                              Row(children: [
                                Expanded(child: Text(_tournaments.where((t) => t.id == match.tournamentId).map((t) => t.name).firstOrNull ?? tr('TFC Tournament', 'ٹی ایف سی ٹورنامنٹ'), style: const TextStyle(color: Color(0xFFF2D995), fontSize: 11, fontWeight: FontWeight.w800))),
                                Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5), decoration: BoxDecoration(color: _gold.withValues(alpha: .13), borderRadius: BorderRadius.circular(20)), child: Text(_status(match.status), style: const TextStyle(color: Color(0xFFF2D995), fontSize: 10, fontWeight: FontWeight.w800))),
                              ]),
                              const SizedBox(height: 13),
                              Row(children: [
                                Expanded(child: Text(_teamName(match.homeClubId), textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800))),
                                Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Text(match.status == TfcMatchStatus.scheduled ? 'VS' : '${match.homeScore}  -  ${match.awayScore}', style: const TextStyle(color: _gold, fontSize: 20, fontWeight: FontWeight.w900))),
                                Expanded(child: Text(_teamName(match.awayClubId), textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800))),
                              ]),
                              const SizedBox(height: 11),
                              Row(children: [
                                const Icon(Icons.calendar_month_rounded, color: _muted, size: 14),
                                const SizedBox(width: 5),
                                Expanded(child: Text(match.kickoff ?? tr('Date/time not set', 'تاریخ اور وقت درج نہیں'), style: const TextStyle(color: _muted, fontSize: 10))),
                                if (match.venue?.isNotEmpty == true) ...[
                                  const Icon(Icons.location_on_outlined, color: _muted, size: 14),
                                  const SizedBox(width: 3),
                                  Flexible(child: Text(match.venue!, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _muted, fontSize: 10))),
                                ],
                                const Icon(Icons.edit_outlined, color: _gold, size: 16),
                              ]),
                            ]),
                          ),
                        ),
                      ),
                    const SizedBox(height: 10),
                    Text(tr('Development mode: fixtures and scores are saved only on this phone. Official live updates and referee/organizer permissions require the secure TFC backend.', 'ڈیولپمنٹ موڈ: میچ اور اسکور صرف اسی فون میں محفوظ ہوتے ہیں۔ آفیشل لائیو اپڈیٹس اور ریفری/آرگنائزر کی اجازت کے لیے محفوظ TFC بیک اینڈ درکار ہوگا۔'), style: const TextStyle(color: _muted, fontSize: 11, height: 1.5)),
                  ],
                ),
    ),
  );
}

class _MatchEditor extends StatefulWidget {
  const _MatchEditor({required this.urdu, required this.tournaments, this.match});
  final bool urdu;
  final List<TfcTournament> tournaments;
  final TfcMatch? match;
  @override
  State<_MatchEditor> createState() => _MatchEditorState();
}

class _MatchEditorState extends State<_MatchEditor> {
  final _key = GlobalKey<FormState>();
  final _home = TextEditingController();
  final _away = TextEditingController();
  final _date = TextEditingController();
  final _venue = TextEditingController();
  final _homeScore = TextEditingController(text: '0');
  final _awayScore = TextEditingController(text: '0');
  late String _tournamentId;
  TfcMatchStatus _status = TfcMatchStatus.scheduled;
  String tr(String en, String ur) => widget.urdu ? ur : en;

  @override
  void initState() {
    super.initState();
    final m = widget.match;
    _tournamentId = m?.tournamentId ?? widget.tournaments.first.id;
    _home.text = m?.homeClubId ?? '';
    _away.text = m?.awayClubId ?? '';
    _date.text = m?.kickoff ?? '';
    _venue.text = m?.venue ?? '';
    _homeScore.text = (m?.homeScore ?? 0).toString();
    _awayScore.text = (m?.awayScore ?? 0).toString();
    _status = m?.status ?? TfcMatchStatus.scheduled;
  }

  @override
  void dispose() {
    _home.dispose(); _away.dispose(); _date.dispose(); _venue.dispose();
    _homeScore.dispose(); _awayScore.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: _green,
    title: Text(widget.match == null ? tr('Add fixture', 'نیا میچ') : tr('Update match', 'میچ اپڈیٹ کریں'), style: const TextStyle(color: _gold)),
    content: SizedBox(
      width: 420,
      child: SingleChildScrollView(
        child: Form(
          key: _key,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            DropdownButtonFormField<String>(
              value: _tournamentId,
              decoration: InputDecoration(labelText: tr('Tournament', 'ٹورنامنٹ')),
              items: widget.tournaments.map((t) => DropdownMenuItem(value: t.id, child: Text(t.name, overflow: TextOverflow.ellipsis))).toList(),
              onChanged: (v) { if (v != null) setState(() => _tournamentId = v); },
            ),
            const SizedBox(height: 9),
            _field(_home, tr('Home team name', 'پہلی ٹیم')),
            _field(_away, tr('Away team name', 'دوسری ٹیم')),
            _field(_date, tr('Date & time (e.g. 2026-12-20 15:30)', 'تاریخ اور وقت')),
            _field(_venue, tr('Venue / ground', 'گراؤنڈ / مقام'), required: false),
            Row(children: [
              Expanded(child: _field(_homeScore, tr('Home goals', 'پہلی ٹیم کے گول'), numeric: true)),
              const SizedBox(width: 8),
              Expanded(child: _field(_awayScore, tr('Away goals', 'دوسری ٹیم کے گول'), numeric: true)),
            ]),
            DropdownButtonFormField<TfcMatchStatus>(
              value: _status,
              decoration: InputDecoration(labelText: tr('Match status', 'میچ کی صورتحال')),
              items: TfcMatchStatus.values.map((s) => DropdownMenuItem(value: s, child: Text(s.name == 'halfTime' ? tr('Half Time','ہاف ٹائم') : s.name == 'fullTime' ? tr('Full Time','فل ٹائم') : s.name == 'scheduled' ? tr('Scheduled','شیڈولڈ') : s.name == 'live' ? tr('Live','لائیو') : s.name == 'postponed' ? tr('Postponed','ملتوی') : tr('Cancelled','منسوخ')))).toList(),
              onChanged: (v) { if (v != null) setState(() => _status = v); },
            ),
            const SizedBox(height: 7),
            Text(tr('Local development record only. This does not publish an official result.', 'یہ صرف مقامی ڈویلپمنٹ ریکارڈ ہے، آفیشل رزلٹ شائع نہیں کرتا۔'), style: const TextStyle(color: _muted, fontSize: 10)),
          ]),
        ),
      ),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: Text(tr('Cancel','واپس'))),
      FilledButton(
        style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: _green),
        onPressed: () {
          if (!_key.currentState!.validate()) return;
          if (_home.text.trim().toLowerCase() == _away.text.trim().toLowerCase()) return;
          Navigator.pop(context, TfcMatch(
            id: widget.match?.id ?? 'match-${DateTime.now().microsecondsSinceEpoch}',
            tournamentId: _tournamentId,
            homeClubId: _home.text.trim(),
            awayClubId: _away.text.trim(),
            kickoff: _date.text.trim().isEmpty ? null : _date.text.trim(),
            venue: _venue.text.trim().isEmpty ? null : _venue.text.trim(),
            homeScore: int.parse(_homeScore.text.trim()),
            awayScore: int.parse(_awayScore.text.trim()),
            status: _status,
          ));
        },
        child: Text(tr('Save match','محفوظ کریں')),
      ),
    ],
  );

  Widget _field(TextEditingController c, String label, {bool numeric = false, bool required = true}) => Padding(
    padding: const EdgeInsets.only(bottom: 9),
    child: TextFormField(
      controller: c,
      keyboardType: numeric ? TextInputType.number : TextInputType.text,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(labelText: label, labelStyle: const TextStyle(color: _muted), filled: true, fillColor: _panel, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
      validator: (v) {
        if (!required && (v == null || v.trim().isEmpty)) return null;
        if (v == null || v.trim().isEmpty) return tr('Required', 'ضروری ہے');
        if (numeric && (int.tryParse(v.trim()) == null || int.parse(v.trim()) < 0)) return tr('Enter a valid score', 'درست اسکور درج کریں');
        return null;
      },
    ),
  );
}
