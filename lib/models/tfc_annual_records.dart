/// Annual TFC tournament archive and season ranking models.
///
/// Ranking positions and points are stored as official committee-approved
/// values; this model does not invent a points system.
class TfcAnnualTournamentRecord {
  const TfcAnnualTournamentRecord({
    required this.id,
    required this.seasonYear,
    required this.tournamentId,
    required this.tournamentName,
    this.startDate,
    this.endDate,
    this.format,
    this.winnerClubId,
    this.winnerClubName,
    this.runnerUpClubId,
    this.runnerUpClubName,
    this.topScorerPlayerId,
    this.topScorerName,
    this.topScorerClubId,
    this.topScorerGoals,
    this.finalScore,
    this.resultNotes,
    this.isPublished = false,
  });

  final String id;
  final int seasonYear;
  final String tournamentId;
  final String tournamentName;
  final String? startDate;
  final String? endDate;
  final String? format;
  final String? winnerClubId;
  final String? winnerClubName;
  final String? runnerUpClubId;
  final String? runnerUpClubName;
  final String? topScorerPlayerId;
  final String? topScorerName;
  final String? topScorerClubId;
  final int? topScorerGoals;
  final String? finalScore;
  final String? resultNotes;
  final bool isPublished;

  Map<String, Object?> toJson() => {
    'id': id,
    'seasonYear': seasonYear,
    'tournamentId': tournamentId,
    'tournamentName': tournamentName,
    'startDate': startDate,
    'endDate': endDate,
    'format': format,
    'winnerClubId': winnerClubId,
    'winnerClubName': winnerClubName,
    'runnerUpClubId': runnerUpClubId,
    'runnerUpClubName': runnerUpClubName,
    'topScorerPlayerId': topScorerPlayerId,
    'topScorerName': topScorerName,
    'topScorerClubId': topScorerClubId,
    'topScorerGoals': topScorerGoals,
    'finalScore': finalScore,
    'resultNotes': resultNotes,
    'isPublished': isPublished,
  };

  factory TfcAnnualTournamentRecord.fromJson(Map<String, dynamic> json) =>
      TfcAnnualTournamentRecord(
        id: json['id'] as String,
        seasonYear: (json['seasonYear'] as num).toInt(),
        tournamentId: json['tournamentId'] as String,
        tournamentName: json['tournamentName'] as String,
        startDate: json['startDate'] as String?,
        endDate: json['endDate'] as String?,
        format: json['format'] as String?,
        winnerClubId: json['winnerClubId'] as String?,
        winnerClubName: json['winnerClubName'] as String?,
        runnerUpClubId: json['runnerUpClubId'] as String?,
        runnerUpClubName: json['runnerUpClubName'] as String?,
        topScorerPlayerId: json['topScorerPlayerId'] as String?,
        topScorerName: json['topScorerName'] as String?,
        topScorerClubId: json['topScorerClubId'] as String?,
        topScorerGoals: (json['topScorerGoals'] as num?)?.toInt(),
        finalScore: json['finalScore'] as String?,
        resultNotes: json['resultNotes'] as String?,
        isPublished: json['isPublished'] as bool? ?? false,
      );
}

/// One club's official position in a TFC calendar-year ranking.
class TfcAnnualTeamRanking {
  const TfcAnnualTeamRanking({
    required this.id,
    required this.seasonYear,
    required this.clubId,
    required this.clubName,
    required this.rank,
    this.points,
    this.tournamentsPlayed = 0,
    this.titlesWon = 0,
    this.runnerUpFinishes = 0,
    this.matchesPlayed = 0,
    this.wins = 0,
    this.draws = 0,
    this.losses = 0,
    this.goalsFor = 0,
    this.goalsAgainst = 0,
    this.isPublished = false,
  });

  final String id;
  final int seasonYear;
  final String clubId;
  final String clubName;
  final int rank;
  final int? points;
  final int tournamentsPlayed;
  final int titlesWon;
  final int runnerUpFinishes;
  final int matchesPlayed;
  final int wins;
  final int draws;
  final int losses;
  final int goalsFor;
  final int goalsAgainst;
  final bool isPublished;

  int get goalDifference => goalsFor - goalsAgainst;

  Map<String, Object?> toJson() => {
    'id': id,
    'seasonYear': seasonYear,
    'clubId': clubId,
    'clubName': clubName,
    'rank': rank,
    'points': points,
    'tournamentsPlayed': tournamentsPlayed,
    'titlesWon': titlesWon,
    'runnerUpFinishes': runnerUpFinishes,
    'matchesPlayed': matchesPlayed,
    'wins': wins,
    'draws': draws,
    'losses': losses,
    'goalsFor': goalsFor,
    'goalsAgainst': goalsAgainst,
    'goalDifference': goalDifference,
    'isPublished': isPublished,
  };

  factory TfcAnnualTeamRanking.fromJson(Map<String, dynamic> json) =>
      TfcAnnualTeamRanking(
        id: json['id'] as String,
        seasonYear: (json['seasonYear'] as num).toInt(),
        clubId: json['clubId'] as String,
        clubName: json['clubName'] as String,
        rank: (json['rank'] as num).toInt(),
        points: (json['points'] as num?)?.toInt(),
        tournamentsPlayed: (json['tournamentsPlayed'] as num?)?.toInt() ?? 0,
        titlesWon: (json['titlesWon'] as num?)?.toInt() ?? 0,
        runnerUpFinishes: (json['runnerUpFinishes'] as num?)?.toInt() ?? 0,
        matchesPlayed: (json['matchesPlayed'] as num?)?.toInt() ?? 0,
        wins: (json['wins'] as num?)?.toInt() ?? 0,
        draws: (json['draws'] as num?)?.toInt() ?? 0,
        losses: (json['losses'] as num?)?.toInt() ?? 0,
        goalsFor: (json['goalsFor'] as num?)?.toInt() ?? 0,
        goalsAgainst: (json['goalsAgainst'] as num?)?.toInt() ?? 0,
        isPublished: json['isPublished'] as bool? ?? false,
      );
}
