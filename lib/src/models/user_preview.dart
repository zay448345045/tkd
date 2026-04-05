import 'dart:convert';

UserPreview userPreviewFromJson(String str) =>
    UserPreview.fromJson(json.decode(str));

String userPreviewToJson(UserPreview data) => json.encode(data.toJson());

/// Represents a user preview response from the GetUserPreviewApi.
///
/// Example:
/// ```json
/// {
///   "userId": 11451419,
///   "userName": "ＳＥＧＡ",
///   "isLogin": false,
///   "lastGameId": null,
///   "lastRomVersion": "1.63.00",
///   "lastDataVersion": "1.60.12",
///   "lastLoginDate": "1970-01-01 00:00:00",
///   "lastPlayDate": "1970-01-01 00:00:00",
///   "playerRating": 0,
///   "nameplateId": 0,
///   "iconId": 0,
///   "trophyId": 0,
///   "isNetMember": 1,
///   "isInherit": false,
///   "totalAwake": 0,
///   "dispRate": 7,
///   "dailyBonusDate": "1970-01-01 08:00:00",
///   "headPhoneVolume": null,
///   "banState": 0,
///   "errorId": 0
/// }
/// ```
class UserPreview {
  /// User ID
  final int userId;

  /// User name
  final String userName;

  /// Whether the user is currently logged in
  final bool isLogin;

  /// Last game ID (usually null)
  final dynamic lastGameId;

  /// Last ROM version
  final String? lastRomVersion;

  /// Last data version
  final String? lastDataVersion;

  /// Last login date
  final DateTime? lastLoginDate;

  /// Last play date
  final DateTime? lastPlayDate;

  /// Player rating
  final int playerRating;

  /// Nameplate ID
  final int? nameplateId;

  /// Icon ID
  final int iconId;

  /// Trophy ID
  final int? trophyId;

  /// Whether the user is a NET member (1 = yes)
  final int? isNetMember;

  /// Whether the user has inherited data
  final bool? isInherit;

  /// Total awake count
  final int totalAwake;

  /// Display rate setting
  final int? dispRate;

  /// Daily bonus date
  final DateTime? dailyBonusDate;

  /// Headphone volume setting (usually null)
  final dynamic headPhoneVolume;

  /// Ban state (0 = not banned)
  final int banState;

  /// Error ID (0 = success)
  final int errorId;

  UserPreview({
    required this.userId,
    required this.userName,
    required this.isLogin,
    required this.lastGameId,
    required this.lastRomVersion,
    required this.lastDataVersion,
    required this.lastLoginDate,
    required this.lastPlayDate,
    required this.playerRating,
    required this.nameplateId,
    required this.iconId,
    required this.trophyId,
    required this.isNetMember,
    required this.isInherit,
    required this.totalAwake,
    required this.dispRate,
    required this.dailyBonusDate,
    required this.headPhoneVolume,
    required this.banState,
    required this.errorId,
  });

  factory UserPreview.fromJson(Map<String, dynamic> json) => UserPreview(
    userId: json["userId"],
    userName: json["userName"],
    isLogin: json["isLogin"],
    lastGameId: json["lastGameId"],
    lastRomVersion: json["lastRomVersion"],
    lastDataVersion: json["lastDataVersion"],
    lastLoginDate: json["lastLoginDate"] == null
        ? null
        : DateTime.parse(json["lastLoginDate"]),
    lastPlayDate: json["lastPlayDate"] == null
        ? null
        : DateTime.parse(json["lastPlayDate"]),
    playerRating: json["playerRating"],
    nameplateId: json["nameplateId"],
    iconId: json["iconId"],
    trophyId: json["trophyId"],
    isNetMember: json["isNetMember"],
    isInherit: json["isInherit"],
    totalAwake: json["totalAwake"],
    dispRate: json["dispRate"],
    dailyBonusDate: json["dailyBonusDate"] == null
        ? null
        : DateTime.parse(json["dailyBonusDate"]),
    headPhoneVolume: json["headPhoneVolume"],
    banState: json["banState"],
    errorId: json["errorId"],
  );

  Map<String, dynamic> toJson() => {
    "userId": userId,
    "userName": userName,
    "isLogin": isLogin,
    "lastGameId": lastGameId,
    "lastRomVersion": lastRomVersion,
    "lastDataVersion": lastDataVersion,
    "lastLoginDate": lastLoginDate?.toIso8601String(),
    "lastPlayDate": lastPlayDate?.toIso8601String(),
    "playerRating": playerRating,
    "nameplateId": nameplateId,
    "iconId": iconId,
    "trophyId": trophyId,
    "isNetMember": isNetMember,
    "isInherit": isInherit,
    "totalAwake": totalAwake,
    "dispRate": dispRate,
    "dailyBonusDate": dailyBonusDate?.toIso8601String(),
    "headPhoneVolume": headPhoneVolume,
    "banState": banState,
    "errorId": errorId,
  };

  @override
  String toString() {
    return 'UserPreview(userId: $userId, userName: $userName, playerRating: $playerRating, isLogin: $isLogin)';
  }
}
