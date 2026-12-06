/// A completed match entered for a TFC season table.
/// Points are calculated using the widely used league convention: win 3,
/// draw 1, loss 0. This is a competition table, not a FIFA world club ranking.
class TfcSeasonMatchRecord {
  const TfcSeasonMatchRecord({
    required this.id,
    required this.seasonYear,
    required this.tournamentName,
    required this.homeTeamId,
    required this.homeTeamName,
    required this.awayTeamId,
    required this.awayTeamName,
    required this.homeGoals,
    required this.awayGoals,
    required this.matchDate,
    this.isConfirmed = true,
  });

  final String id;
  final int seasonYear;
  final String tournamentName;
  final String homeTeamId;
  final String homeTeamName;
  final String awayTeamId;
  final String awayTeamName;
  final int homeGoals;
  final int awayGoals;
  final String matchDate;
  final bool isConfirmed;

  Map<String, Object?> toJson() => {
    'id': id, 'seasonYear': seasonYear, 'tournamentName': tournamentName,
    'homeTeamId': homeTeamId, 'homeTeamName': homeTeamName,
    'awayTeamId': awayTeamId, 'awayTeamName': awayTeamName,
    'homeGoals': homeGoals, 'awayGoals': awayGoals,
    'matchDate': matchDate, 'isConfirmed': isConfirmed,
  };

  factory TfcSeasonMatchRecord.fromJson(Map<String, dynamic> json) =>
      TfcSeasonMatchRecord(
        id: json['id'] as String,
        seasonYear: (json['seasonYear'] as num).toInt(),
        tournamentName: json['tournamentName'] as String,
        homeTeamId: json['homeTeamId'] as String,
        homeTeamName: json['homeTeamName'] as String,
        awayTeamId: json['awayTeamId'] as String,
        awayTeamName: json['awayTeamName'] as String,
        homeGoals: (json['homeGoals'] as num).toInt(),
        awayGoals: (json['awayGoals'] as num).toInt(),
        matchDate: json['matchDate'] as String,
        isConfirmed: json['isConfirmed'] as bool? ?? true,
      );
}

class TfcCalculatedTeamStanding {
  const TfcCalculatedTeamStanding({
    required this.teamId, required this.teamName, required this.played,
    required this.wins, required this.draws, required this.losses,
    required this.goalsFor, required this.goalsAgainst, required this.points,
  });
  final String teamId, teamName;
  final int played, wins, draws, losses, goalsFor, goalsAgainst, points;
  int get goalDifference => goalsFor - goalsAgainst;
}

class TfcSeasonStandingsCalculator {
  /// Calculates standings from confirmed match results only.
  /// Sort: points, goal difference, goals scored, wins, then team name.
  /// The final alphabetical tie-break is administrative only; a tied sporting
  /// position should be settled under the tournament's published regulations.
  static List<TfcCalculatedTeamStanding> calculate(
    Iterable<TfcSeasonMatchRecord> matches, int seasonYear,
  ) {
    final table = <String, _MutableStanding>{};
    _MutableStanding team(String id, String name) =>
        table.putIfAbsent(id, () => _MutableStanding(id, name));
    for (final match in matches.where((m) => m.seasonYear == seasonYear && m.isConfirmed)) {
      final home = team(match.homeTeamId, match.homeTeamName);
      final away = team(match.awayTeamId, match.awayTeamName);
      home.played++; away.played++;
      home.goalsFor += match.homeGoals; home.goalsAgainst += match.awayGoals;
      away.goalsFor += match.awayGoals; away.goalsAgainst += match.homeGoals;
      if (match.homeGoals > match.awayGoals) {
        home.wins++; away.losses++; home.points += 3;
      } else if (match.homeGoals < match.awayGoals) {
        away.wins++; home.losses++; away.points += 3;
      } else {
        home.draws++; away.draws++; home.points++; away.points++;
      }
    }
    final result = table.values.map((v) => v.freeze()).toList();
    result.sort((a,b) {
      var c = b.points.compareTo(a.points);
      if (c != 0) return c;
      c = b.goalDifference.compareTo(a.goalDifference);
      if (c != 0) return c;
      c = b.goalsFor.compareTo(a.goalsFor);
      if (c != 0) return c;
      c = b.wins.compareTo(a.wins);
      if (c != 0) return c;
      return a.teamName.toLowerCase().compareTo(b.teamName.toLowerCase());
    });
    return result;
  }
}

class _MutableStanding {
  _MutableStanding(this.teamId, this.teamName);
  final String teamId, teamName;
  int played=0, wins=0, draws=0, losses=0, goalsFor=0, goalsAgainst=0, points=0;
  TfcCalculatedTeamStanding freeze() => TfcCalculatedTeamStanding(
    teamId:teamId,teamName:teamName,played:played,wins:wins,draws:draws,
    losses:losses,goalsFor:goalsFor,goalsAgainst:goalsAgainst,points:points,
  );
}
