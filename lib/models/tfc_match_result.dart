/// Match result and penalty shootout records for the TFC football app.
/// Authorization must be enforced by the authenticated backend before
/// accepting submissions; this model records the declared submitting role.
enum TfcResultSubmitterRole { referee, tournamentOrganizer }
enum TfcMatchPeriod { firstHalf, halfTime, secondHalf, extraTimeFirstHalf, extraTimeHalfTime, extraTimeSecondHalf, fullTime, penaltyShootout }
enum TfcPenaltyOutcome { scored, missed }

class TfcPenaltyKick {
  const TfcPenaltyKick({
    required this.teamId,
    required this.kickNumber,
    required this.outcome,
    this.playerName,
    this.playerId,
  });

  final String teamId;
  final int kickNumber;
  final TfcPenaltyOutcome outcome;
  final String? playerName;
  final String? playerId;

  Map<String, Object?> toJson() => {
    'teamId': teamId,
    'kickNumber': kickNumber,
    'outcome': outcome.name,
    'playerName': playerName,
    'playerId': playerId,
  };

  factory TfcPenaltyKick.fromJson(Map<String, dynamic> json) => TfcPenaltyKick(
    teamId: json['teamId'] as String,
    kickNumber: (json['kickNumber'] as num).toInt(),
    outcome: TfcPenaltyOutcome.values.firstWhere(
      (e) => e.name == json['outcome'],
      orElse: () => TfcPenaltyOutcome.missed,
    ),
    playerName: json['playerName'] as String?,
    playerId: json['playerId'] as String?,
  );
}

class TfcMatchResult {
  const TfcMatchResult({
    required this.matchId,
    required this.homeTeamId,
    required this.awayTeamId,
    required this.homeScore,
    required this.awayScore,
    required this.period,
    required this.submittedByUserId,
    required this.submittedByRole,
    required this.submittedAt,
    this.homePenaltyScore,
    this.awayPenaltyScore,
    this.penaltyKicks = const [],
    this.winnerTeamId,
    this.isConfirmed = false,
    this.notes,
  });

  final String matchId;
  final String homeTeamId;
  final String awayTeamId;
  final int homeScore;
  final int awayScore;
  final TfcMatchPeriod period;
  final String submittedByUserId;
  final TfcResultSubmitterRole submittedByRole;
  final String submittedAt;
  final int? homePenaltyScore;
  final int? awayPenaltyScore;
  final List<TfcPenaltyKick> penaltyKicks;
  final String? winnerTeamId;
  final bool isConfirmed;
  final String? notes;

  bool get isFullTime => period == TfcMatchPeriod.fullTime ||
      period == TfcMatchPeriod.penaltyShootout;

  bool get requiresPenaltyShootout =>
      isFullTime && homeScore == awayScore;

  int get calculatedHomePenaltyScore => penaltyKicks
      .where((kick) => kick.teamId == homeTeamId && kick.outcome == TfcPenaltyOutcome.scored)
      .length;

  int get calculatedAwayPenaltyScore => penaltyKicks
      .where((kick) => kick.teamId == awayTeamId && kick.outcome == TfcPenaltyOutcome.scored)
      .length;

  /// Returns the shootout winner only when the recorded kicks have a
  /// decisive score. Sudden-death completion is explicitly decided by officials.
  String? get penaltyWinnerTeamId {
    final home = homePenaltyScore ?? calculatedHomePenaltyScore;
    final away = awayPenaltyScore ?? calculatedAwayPenaltyScore;
    if (home > away) return homeTeamId;
    if (away > home) return awayTeamId;
    return null;
  }

  Map<String, Object?> toJson() => {
    'matchId': matchId,
    'homeTeamId': homeTeamId,
    'awayTeamId': awayTeamId,
    'homeScore': homeScore,
    'awayScore': awayScore,
    'period': period.name,
    'submittedByUserId': submittedByUserId,
    'submittedByRole': submittedByRole.name,
    'submittedAt': submittedAt,
    'homePenaltyScore': homePenaltyScore,
    'awayPenaltyScore': awayPenaltyScore,
    'penaltyKicks': penaltyKicks.map((kick) => kick.toJson()).toList(),
    'winnerTeamId': winnerTeamId,
    'isConfirmed': isConfirmed,
    'notes': notes,
  };

  factory TfcMatchResult.fromJson(Map<String, dynamic> json) => TfcMatchResult(
    matchId: json['matchId'] as String,
    homeTeamId: json['homeTeamId'] as String,
    awayTeamId: json['awayTeamId'] as String,
    homeScore: (json['homeScore'] as num).toInt(),
    awayScore: (json['awayScore'] as num).toInt(),
    period: TfcMatchPeriod.values.firstWhere(
      (e) => e.name == json['period'],
      orElse: () => TfcMatchPeriod.fullTime,
    ),
    submittedByUserId: json['submittedByUserId'] as String,
    submittedByRole: TfcResultSubmitterRole.values.firstWhere(
      (e) => e.name == json['submittedByRole'],
      orElse: () => TfcResultSubmitterRole.referee,
    ),
    submittedAt: json['submittedAt'] as String,
    homePenaltyScore: (json['homePenaltyScore'] as num?)?.toInt(),
    awayPenaltyScore: (json['awayPenaltyScore'] as num?)?.toInt(),
    penaltyKicks: (json['penaltyKicks'] as List<dynamic>? ?? [])
        .map((e) => TfcPenaltyKick.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList(),
    winnerTeamId: json['winnerTeamId'] as String?,
    isConfirmed: json['isConfirmed'] as bool? ?? false,
    notes: json['notes'] as String?,
  );
}
