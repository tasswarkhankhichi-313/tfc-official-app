import 'package:flutter/material.dart';
import '../models/tfc_models.dart';
import '../data/tfc_local_store.dart';
import '../services/tfc_draw_generator.dart';

const Color _gold = Color(0xFFD7B45A);
const Color _forest = Color(0xFF08291D);
const Color _panel = Color(0xFF102B20);

class TfcTournamentsScreen extends StatefulWidget {
  const TfcTournamentsScreen({super.key});
  @override
  State<TfcTournamentsScreen> createState() => _TfcTournamentsScreenState();
}

class _TfcTournamentsScreenState extends State<TfcTournamentsScreen> {
  final TfcLocalStore _store = TfcLocalStore();
  List<TfcTournament> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final values = await _store.tournaments();
    if (!mounted) return;
    setState(() { _items = values; _loading = false; });
  }

  Future<void> _createTournament() async {
    final name = TextEditingController();
    final season = TextEditingController(text: DateTime.now().year.toString());
    final teams = TextEditingController();
    var format = TfcTournamentFormat.league;
    var groupCount = 2;
    var autoDraw = true;
    final formKey = GlobalKey<FormState>();

    final result = await showDialog<TfcTournament>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, refresh) => AlertDialog(
          backgroundColor: _forest,
          title: const Text('Create tournament', style: TextStyle(color: _gold)),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(controller: name, decoration: const InputDecoration(labelText: 'Tournament name'), validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter tournament name' : null),
                    const SizedBox(height: 10),
                    TextFormField(controller: season, decoration: const InputDecoration(labelText: 'Season / Year')),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<TfcTournamentFormat>(
                      value: format,
                      decoration: const InputDecoration(labelText: 'Tournament format'),
                      items: const [
                        DropdownMenuItem(value: TfcTournamentFormat.league, child: Text('League')),
                        DropdownMenuItem(value: TfcTournamentFormat.knockout, child: Text('Knockout')),
                        DropdownMenuItem(value: TfcTournamentFormat.groupsAndKnockout, child: Text('Groups + Knockout')),
                      ],
                      onChanged: (v) => refresh(() => format = v ?? format),
                    ),
                    if (format == TfcTournamentFormat.groupsAndKnockout) ...[
                      const SizedBox(height: 10),
                      DropdownButtonFormField<int>(
                        value: groupCount,
                        decoration: const InputDecoration(labelText: 'Number of groups'),
                        items: List.generate(8, (i) => i + 2).map((n) => DropdownMenuItem(value: n, child: Text('$n groups'))).toList(),
                        onChanged: (v) => refresh(() => groupCount = v ?? groupCount),
                      ),
                    ],
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: teams,
                      minLines: 4,
                      maxLines: 8,
                      decoration: const InputDecoration(labelText: 'Team names (one team per line)', hintText: 'TFC\nUnited FC\nCity FC'),
                      validator: (v) {
                        final list = (v ?? '').split(RegExp(r'[,\n]')).map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
                        if (list.length < 2) return 'Enter at least two teams';
                        if (list.map((e) => e.toLowerCase()).toSet().length != list.length) return 'Team names must be unique';
                        if (format == TfcTournamentFormat.groupsAndKnockout && groupCount > list.length) return 'Groups cannot exceed team count';
                        return null;
                      },
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: autoDraw,
                      activeColor: _gold,
                      title: const Text('Generate draw automatically'),
                      subtitle: const Text('Turn off to keep the team order as your manual draw order', style: TextStyle(fontSize: 11)),
                      onChanged: (v) => refresh(() => autoDraw = v),
                    ),
                    const Text('Saved on this device as a local draft. It is not yet an official TFC publication.', style: TextStyle(color: Colors.white60, fontSize: 11)),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                final teamNames = teams.text.split(RegExp(r'[,\n]')).map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
                try {
                  final generator = const TfcDrawGenerator();
                  final draw = format == TfcTournamentFormat.league
                      ? TfcGeneratedDraw(groups: const {}, rounds: generator.generateLeague(teamNames))
                      : format == TfcTournamentFormat.knockout
                          ? TfcGeneratedDraw(groups: const {}, rounds: generator.generateKnockoutRounds(teamNames))
                          : generator.generateGroupsAndKnockout(teamNames, groupCount: groupCount);
                  final drawData = <String, Object?>{
                    'mode': autoDraw ? 'automatic' : 'manual-order',
                    'groups': draw.groups,
                    'rounds': draw.rounds.map((k, v) => MapEntry(k.toString(), v.map((m) => m.toJson()).toList())),
                  };
                  Navigator.pop(dialogContext, TfcTournament(
                    id: DateTime.now().microsecondsSinceEpoch.toString(),
                    name: name.text.trim(),
                    format: format,
                    season: season.text.trim(),
                    status: TfcApprovalStatus.draft,
                    teamNames: teamNames,
                    drawData: drawData,
                  ));
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not create draw: $e')));
                }
              },
              child: const Text('Create & generate'),
            ),
          ],
        ),
      ),
    );
    name.dispose(); season.dispose(); teams.dispose();
    if (result == null) return;
    final updated = [..._items, result];
    await _store.saveTournaments(updated);

    // Publish the generated draw into the local Match Centre as scheduled
    // fixtures. BYE slots are not real matches and are intentionally skipped.
    final existingMatches = await _store.matches();
    final generatedMatches = <TfcMatch>[];
    final rounds = result.drawData['rounds'] as Map? ?? const {};
    for (final roundEntry in rounds.entries) {
      final roundMatches = roundEntry.value as List? ?? const [];
      for (final rawMatch in roundMatches) {
        final match = Map<String, dynamic>.from(rawMatch as Map);
        final home = (match['homeTeam'] ?? '').toString().trim();
        final away = (match['awayTeam'] ?? '').toString().trim();
        if (match['isBye'] == true || home.isEmpty || away.isEmpty ||
            home.startsWith('Winner of ') || away.startsWith('Winner of ')) {
          continue;
        }
        final roundNumber = match['round'] ?? roundEntry.key;
        final matchNumber = match['matchNumber'] ?? generatedMatches.length + 1;
        final id = 'fixture-${result.id}-r${roundNumber}-m${matchNumber}';
        if (existingMatches.any((saved) => saved.id == id)) continue;
        generatedMatches.add(TfcMatch(
          id: id,
          tournamentId: result.id,
          homeClubId: home,
          awayClubId: away,
          status: TfcMatchStatus.scheduled,
        ));
      }
    }
    if (generatedMatches.isNotEmpty) {
      await _store.saveMatches([...existingMatches, ...generatedMatches]);
    }
    if (!mounted) return;
    setState(() => _items = updated);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Tournament saved. ${generatedMatches.length} opening fixtures added to Match Centre.'),
    ));
  }

  String _format(TfcTournamentFormat f) => switch (f) {
    TfcTournamentFormat.league => 'League',
    TfcTournamentFormat.knockout => 'Knockout',
    TfcTournamentFormat.groupsAndKnockout => 'Groups + Knockout',
  };

  void _showDetails(TfcTournament t) {
    final groups = Map<String, dynamic>.from(t.drawData['groups'] as Map? ?? const {});
    final rounds = Map<String, dynamic>.from(t.drawData['rounds'] as Map? ?? const {});
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _forest,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: .82,
        builder: (context, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.all(18),
          children: [
            Text(t.name, style: const TextStyle(color: _gold, fontSize: 22, fontWeight: FontWeight.bold)),
            Text('${_format(t.format)} • ${t.season ?? ''} • Local draft', style: const TextStyle(color: Colors.white60)),
            const SizedBox(height: 14),
            const Text('Participating teams', style: TextStyle(color: _gold, fontWeight: FontWeight.bold)),
            ...t.teamNames.map((team) => ListTile(dense: true, leading: const Icon(Icons.shield_outlined, color: _gold), title: Text(team))),
            if (groups.isNotEmpty) ...[
              const Divider(),
              const Text('Groups', style: TextStyle(color: _gold, fontWeight: FontWeight.bold)),
              ...groups.entries.map((e) => ListTile(title: Text(e.key, style: const TextStyle(color: _gold)), subtitle: Text((e.value as List).join(' • ')))),
            ],
            const Divider(),
            const Text('Generated fixtures', style: TextStyle(color: _gold, fontWeight: FontWeight.bold)),
            ...rounds.entries.map((entry) {
              final matches = (entry.value as List).cast<Map>();
              return ExpansionTile(
                title: Text('Round ${entry.key} • ${matches.length} fixtures'),
                children: matches.map((m) {
                  final home = m['homeTeam'] ?? 'BYE';
                  final away = m['awayTeam'] ?? (m['isBye'] == true ? 'BYE' : 'To be decided');
                  final group = m['groupName'] == null ? '' : '${m['groupName']} • ';
                  return ListTile(
                    dense: true,
                    title: Text('${m['matchNumber']}. $home  vs  $away', style: const TextStyle(fontSize: 13)),
                    subtitle: Text('$group${m['isBye'] == true ? 'Bye' : 'Fixture pending scheduling'}'),
                  );
                }).toList(),
              );
            }),
            const SizedBox(height: 20),
            const Text('Fixture dates, venues and match results will be added in the next Match Centre stage.', style: TextStyle(color: Colors.white60, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Tournaments'), backgroundColor: _forest),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: _createTournament,
      backgroundColor: _gold,
      foregroundColor: Colors.black,
      icon: const Icon(Icons.add),
      label: const Text('Create tournament'),
    ),
    body: _loading
        ? const Center(child: CircularProgressIndicator(color: _gold))
        : _items.isEmpty
            ? Center(child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.emoji_events_outlined, color: _gold, size: 64),
                  const SizedBox(height: 14),
                  const Text('No tournaments yet', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const Text('Create a tournament, add teams and generate its fixtures.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white60)),
                  const SizedBox(height: 18),
                  FilledButton.icon(onPressed: _createTournament, icon: const Icon(Icons.add), label: const Text('Create first tournament')),
                ]),
              ))
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
                itemCount: _items.length,
                itemBuilder: (context, index) {
                  final t = _items[index];
                  final rounds = t.drawData['rounds'] as Map? ?? const {};
                  final fixtureCount = rounds.values.fold<int>(0, (sum, v) => sum + ((v as List).length));
                  return Card(
                    color: _panel,
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: _gold.withValues(alpha: .25))),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(15),
                      leading: const CircleAvatar(backgroundColor: _forest, child: Icon(Icons.emoji_events, color: _gold)),
                      title: Text(t.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 7),
                        child: Text('${_format(t.format)} • ${t.teamNames.length} teams • $fixtureCount fixtures\n${t.season ?? ''} • Local draft', style: const TextStyle(color: Colors.white70, height: 1.5)),
                      ),
                      trailing: const Icon(Icons.chevron_right, color: _gold),
                      onTap: () => _showDetails(t),
                    ),
                  );
                },
              ),
  );
}
