/// Backend-independent TFC domain models.
/// Blood group is optional emergency information. It must never be exposed in
/// public player profiles or ordinary club directory views.
enum TfcApprovalStatus { draft, submitted, underReview, moreInfoRequired, approved, rejected, active, suspended }

enum TfcMatchStatus { scheduled, live, halfTime, fullTime, postponed, cancelled }

enum TfcTournamentFormat { league, knockout, groupsAndKnockout }

enum TfcPlayerPosition { goalkeeper, defender, midfielder, forward, unknown }

String approvalStatusName(TfcApprovalStatus value) => value.name;
TfcApprovalStatus approvalStatusFromName(String? value) =>
    TfcApprovalStatus.values.firstWhere((e) => e.name == value, orElse: () => TfcApprovalStatus.draft);

class TfcPlayer {
  const TfcPlayer({
    required this.id,
    required this.fullName,
    this.dateOfBirth,
    this.bloodGroup,
    this.photoPath,
    this.clubId,
    this.position = TfcPlayerPosition.unknown,
    this.shirtNumber,
    this.registrationNumber,
    this.status = TfcApprovalStatus.draft,
    this.createdAt,
    this.updatedAt,
  });
  final String id;
  final String fullName;
  final String? dateOfBirth;
  final String? bloodGroup;
  final String? photoPath;
  final String? clubId;
  final TfcPlayerPosition position;
  final int? shirtNumber;
  final String? registrationNumber;
  final TfcApprovalStatus status;
  final String? createdAt;
  final String? updatedAt;

  Map<String, Object?> toJson() => {
    'id': id, 'fullName': fullName, 'dateOfBirth': dateOfBirth,
    'bloodGroup': bloodGroup, 'photoPath': photoPath, 'clubId': clubId, 'position': position.name,
    'shirtNumber': shirtNumber, 'registrationNumber': registrationNumber,
    'status': status.name, 'createdAt': createdAt, 'updatedAt': updatedAt,
  };
  factory TfcPlayer.fromJson(Map<String, dynamic> json) => TfcPlayer(
    id: json['id'] as String,
    fullName: json['fullName'] as String,
    dateOfBirth: json['dateOfBirth'] as String?,
    bloodGroup: json['bloodGroup'] as String?,
    photoPath: json['photoPath'] as String?,
    clubId: json['clubId'] as String?,
    position: TfcPlayerPosition.values.firstWhere((e) => e.name == json['position'], orElse: () => TfcPlayerPosition.unknown),
    shirtNumber: json['shirtNumber'] as int?,
    registrationNumber: json['registrationNumber'] as String?,
    status: approvalStatusFromName(json['status'] as String?),
    createdAt: json['createdAt'] as String?,
    updatedAt: json['updatedAt'] as String?,
  );
}

class TfcClub {
  const TfcClub({
    required this.id, required this.name, this.logoPath, this.address,
    this.chairmanName, this.chairmanPhotoPath, this.managerName, this.managerPhotoPath, this.ownerName, this.ownerPhotoPath, this.contactPhone, this.status = TfcApprovalStatus.draft,
    this.foundedOn, this.createdAt, this.updatedAt,
  });
  final String id, name;
  final String? logoPath, managerPhotoPath, ownerName, ownerPhotoPath, address, chairmanName, chairmanPhotoPath, managerName, contactPhone, foundedOn, createdAt, updatedAt;
  final TfcApprovalStatus status;
  Map<String, Object?> toJson() => {
    'id': id, 'name': name, 'logoPath': logoPath, 'address': address,
    'chairmanName': chairmanName, 'chairmanPhotoPath': chairmanPhotoPath, 'managerName': managerName, 'managerPhotoPath': managerPhotoPath, 'ownerName': ownerName, 'ownerPhotoPath': ownerPhotoPath, 'contactPhone': contactPhone,
    'status': status.name, 'foundedOn': foundedOn, 'createdAt': createdAt, 'updatedAt': updatedAt,
  };
  factory TfcClub.fromJson(Map<String, dynamic> json) => TfcClub(
    id: json['id'] as String, name: json['name'] as String,
    logoPath: json['logoPath'] as String?, address: json['address'] as String?,
    chairmanName: json['chairmanName'] as String?, chairmanPhotoPath: json['chairmanPhotoPath'] as String?, managerName: json['managerName'] as String?, managerPhotoPath: json['managerPhotoPath'] as String?, ownerName: json['ownerName'] as String?, ownerPhotoPath: json['ownerPhotoPath'] as String?, contactPhone: json['contactPhone'] as String?,
    status: approvalStatusFromName(json['status'] as String?),
    foundedOn: json['foundedOn'] as String?, createdAt: json['createdAt'] as String?, updatedAt: json['updatedAt'] as String?,
  );
}

class TfcTournament {
  const TfcTournament({required this.id, required this.name, required this.format, this.season, this.startDate, this.endDate, this.status = TfcApprovalStatus.draft, this.teamNames = const [], this.drawData = const {}});
  final String id, name;
  final TfcTournamentFormat format;
  final String? season, startDate, endDate;
  final TfcApprovalStatus status;
  final List<String> teamNames;
  final Map<String, Object?> drawData;
  Map<String, Object?> toJson() => {'id': id, 'name': name, 'format': format.name, 'season': season, 'startDate': startDate, 'endDate': endDate, 'status': status.name, 'teamNames': teamNames, 'drawData': drawData};
  factory TfcTournament.fromJson(Map<String, dynamic> json) => TfcTournament(
    id: json['id'] as String, name: json['name'] as String,
    format: TfcTournamentFormat.values.firstWhere((e) => e.name == json['format'], orElse: () => TfcTournamentFormat.league),
    season: json['season'] as String?, startDate: json['startDate'] as String?, endDate: json['endDate'] as String?,
    status: approvalStatusFromName(json['status'] as String?),
    teamNames: (json['teamNames'] as List<dynamic>? ?? const []).map((e) => e.toString()).toList(),
    drawData: Map<String, Object?>.from(json['drawData'] as Map? ?? const {}),
  );
}

class TfcMatch {
  const TfcMatch({required this.id, required this.tournamentId, required this.homeClubId, required this.awayClubId, this.kickoff, this.venue, this.homeScore = 0, this.awayScore = 0, this.status = TfcMatchStatus.scheduled});
  final String id, tournamentId, homeClubId, awayClubId;
  final String? kickoff, venue;
  final int homeScore, awayScore;
  final TfcMatchStatus status;
  Map<String, Object?> toJson() => {'id': id, 'tournamentId': tournamentId, 'homeClubId': homeClubId, 'awayClubId': awayClubId, 'kickoff': kickoff, 'venue': venue, 'homeScore': homeScore, 'awayScore': awayScore, 'status': status.name};
  factory TfcMatch.fromJson(Map<String, dynamic> json) => TfcMatch(
    id: json['id'] as String, tournamentId: json['tournamentId'] as String,
    homeClubId: json['homeClubId'] as String, awayClubId: json['awayClubId'] as String,
    kickoff: json['kickoff'] as String?, venue: json['venue'] as String?,
    homeScore: (json['homeScore'] as num?)?.toInt() ?? 0, awayScore: (json['awayScore'] as num?)?.toInt() ?? 0,
    status: TfcMatchStatus.values.firstWhere((e) => e.name == json['status'], orElse: () => TfcMatchStatus.scheduled),
  );
}

class TfcTransferRequest {
  const TfcTransferRequest({required this.id, required this.playerId, required this.fromClubId, required this.toClubId, this.status = TfcApprovalStatus.submitted, this.submittedAt});
  final String id, playerId, fromClubId, toClubId;
  final TfcApprovalStatus status;
  final String? submittedAt;
  Map<String, Object?> toJson() => {'id': id, 'playerId': playerId, 'fromClubId': fromClubId, 'toClubId': toClubId, 'status': status.name, 'submittedAt': submittedAt};
  factory TfcTransferRequest.fromJson(Map<String, dynamic> json) => TfcTransferRequest(
    id: json['id'] as String, playerId: json['playerId'] as String,
    fromClubId: json['fromClubId'] as String, toClubId: json['toClubId'] as String,
    status: approvalStatusFromName(json['status'] as String?), submittedAt: json['submittedAt'] as String?,
  );
}

class TfcNewsItem {
  const TfcNewsItem({required this.id, required this.title, required this.body, required this.category, this.language = 'en', this.source, this.publishedAt, this.isOfficial = true});
  final String id, title, body, category, language;
  final String? source, publishedAt;
  final bool isOfficial;
  Map<String, Object?> toJson() => {'id': id, 'title': title, 'body': body, 'category': category, 'language': language, 'source': source, 'publishedAt': publishedAt, 'isOfficial': isOfficial};
  factory TfcNewsItem.fromJson(Map<String, dynamic> json) => TfcNewsItem(
    id: json['id'] as String, title: json['title'] as String, body: json['body'] as String,
    category: json['category'] as String, language: json['language'] as String? ?? 'en',
    source: json['source'] as String?, publishedAt: json['publishedAt'] as String?,
    isOfficial: json['isOfficial'] as bool? ?? true,
  );
}
