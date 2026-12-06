/// Pure football tournament draw and fixture generation helpers.
/// The caller supplies team names in the order selected by the organizer.
/// No network/backend is required; persist generated fixtures separately.
enum TfcDrawMode { manual, automatic }
enum TfcDrawFormat { league, knockout, groupsAndKnockout }

class TfcDrawMatch {
  const TfcDrawMatch({
    required this.round,
    required this.matchNumber,
    this.homeTeam,
    this.awayTeam,
    this.groupName,
    this.isBye = false,
  });

  final int round;
  final int matchNumber;
  final String? homeTeam;
  final String? awayTeam;
  final String? groupName;
  final bool isBye;

  Map<String, Object?> toJson() => {
    'round': round,
    'matchNumber': matchNumber,
    'homeTeam': homeTeam,
    'awayTeam': awayTeam,
    'groupName': groupName,
    'isBye': isBye,
  };
}

class TfcGeneratedDraw {
  const TfcGeneratedDraw({
    required this.groups,
    required this.rounds,
  });

  /// Group names map to their assigned team names.
  final Map<String, List<String>> groups;
  /// Round number map to generated matches.
  final Map<int, List<TfcDrawMatch>> rounds;
}

class TfcDrawGenerator {
  const TfcDrawGenerator();

  /// Distributes teams as evenly as possible across [groupCount] groups.
  /// Earlier groups receive at most one extra team.
  Map<String, List<String>> generateGroups(
    List<String> teamNames, {
    required int groupCount,
  }) {
    final teams = _validatedTeams(teamNames);
    if (groupCount < 1 || groupCount > teams.length) {
      throw ArgumentError('Group count must be between 1 and the team count.');
    }
    final groups = <String, List<String>>{};
    for (var i = 0; i < groupCount; i++) {
      groups['Group ${String.fromCharCode(65 + i)}'] = <String>[];
    }
    for (var i = 0; i < teams.length; i++) {
      groups.values.elementAt(i % groupCount).add(teams[i]);
    }
    return groups;
  }

  /// Generates a single-elimination bracket. Non-power-of-two team counts
  /// receive first-round byes so every team can reach the next full bracket.
  List<TfcDrawMatch> generateKnockout(List<String> teamNames) {
    final teams = _validatedTeams(teamNames);
    final bracketSize = _nextPowerOfTwo(teams.length);
    final byeCount = bracketSize - teams.length;
    final matches = <TfcDrawMatch>[];
    var matchNo = 1;
    var teamIndex = 0;

    // Pair bye teams with an empty opponent slot; organizers can see who
    // advances automatically. Remaining teams are paired normally.
    for (var i = 0; i < byeCount; i++) {
      matches.add(TfcDrawMatch(
        round: 1,
        matchNumber: matchNo++,
        homeTeam: teams[teamIndex++],
        isBye: true,
      ));
    }
    while (teamIndex < teams.length) {
      matches.add(TfcDrawMatch(
        round: 1,
        matchNumber: matchNo++,
        homeTeam: teams[teamIndex++],
        awayTeam: teams[teamIndex++],
      ));
    }
    return matches;
  }

  /// Generates a round-robin league schedule using the circle method.
  /// For odd team counts, one BYE slot is added each round.
  Map<int, List<TfcDrawMatch>> generateLeague(List<String> teamNames) {
    final teams = _validatedTeams(teamNames);
    final slots = List<String?>.from(teams);
    if (slots.length.isOdd) slots.add(null);
    final count = slots.length;
    final rounds = <int, List<TfcDrawMatch>>{};
    for (var round = 0; round < count - 1; round++) {
      final matches = <TfcDrawMatch>[];
      var matchNo = 1;
      for (var i = 0; i < count ~/ 2; i++) {
        final a = slots[i];
        final b = slots[count - 1 - i];
        if (a != null && b != null) {
          matches.add(TfcDrawMatch(
            round: round + 1,
            matchNumber: matchNo++,
            homeTeam: round.isEven ? a : b,
            awayTeam: round.isEven ? b : a,
          ));
        } else {
          matches.add(TfcDrawMatch(
            round: round + 1,
            matchNumber: matchNo++,
            homeTeam: a ?? b,
            isBye: true,
          ));
        }
      }
      rounds[round + 1] = matches;
      final fixed = slots.first;
      final rotating = slots.sublist(1);
      rotating.insert(0, rotating.removeLast());
      slots
        ..clear()
        ..add(fixed)
        ..addAll(rotating);
    }
    return rounds;
  }

  TfcGeneratedDraw generateGroupsAndKnockout(
    List<String> teamNames, {
    required int groupCount,
  }) {
    final groups = generateGroups(teamNames, groupCount: groupCount);
    final rounds = <int, List<TfcDrawMatch>>{};
    var matchNo = 1;
    for (final entry in groups.entries) {
      final fixtures = generateLeague(entry.value);
      for (final matches in fixtures.values) {
        for (final match in matches) {
          rounds.putIfAbsent(match.round, () => <TfcDrawMatch>[]).add(
            TfcDrawMatch(
              round: match.round,
              matchNumber: matchNo++,
              homeTeam: match.homeTeam,
              awayTeam: match.awayTeam,
              groupName: entry.key,
              isBye: match.isBye,
            ),
          );
        }
      }
    }
    // Qualifying teams and knockout pairings are deliberately left for the
    // organizer to configure (e.g. top 2 from each group).
    return TfcGeneratedDraw(groups: groups, rounds: rounds);
  }

  List<String> _validatedTeams(List<String> input) {
    final teams = input.map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    if (teams.length < 2) {
      throw ArgumentError('At least two team names are required.');
    }
    final normalized = teams.map((e) => e.toLowerCase()).toSet();
    if (normalized.length != teams.length) {
      throw ArgumentError('Team names must be unique.');
    }
    return teams;
  }

  int _nextPowerOfTwo(int value) {
    var result = 1;
    while (result < value) {
      result *= 2;
    }
    return result;
  }
}
