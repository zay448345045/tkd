import 'package:dotenv/dotenv.dart';

/// Configuration class that encapsulates all settings for the SDGB API.
///
/// This includes request adapter settings, music data, and arcade information.
class Config {
  /// Request adapter for API parameters and encryption settings.
  final RequestAdapter requestAdapter;

  /// Default music data for API requests.
  final MusicData musicData;

  /// Arcade information for location-based API requests.
  final ArcadeInfo arcadeInfo;

  Config({
    required this.requestAdapter,
    required this.musicData,
    required this.arcadeInfo,
  });

  /// Construct from a given [DotEnv] instance.
  ///
  /// Uses default values for [MusicData] and [ArcadeInfo].
  factory Config.fromEnv(DotEnv env) {
    return Config(
      requestAdapter: RequestAdapter.fromEnv(env),
      musicData: MusicData.fromEnv(env),
      arcadeInfo: ArcadeInfo.fromEnv(env),
    );
  }

  /// Construct with default values for all components.
  factory Config.defaultConfig() {
    return Config(
      requestAdapter: RequestAdapter.defaultAdapter(),
      musicData: MusicData.defaultData(),
      arcadeInfo: ArcadeInfo.defaultInfo(),
    );
  }
}

/// Request adapter for API parameters and encryption settings.
class RequestAdapter {
  /// AES encryption key (must match the server's key).
  final String aesKey;

  /// AES initialization vector (must be 16 bytes).
  final String aesIv;

  /// Obfuscation parameter used in API hash calculation.
  final String obfuscateParam;

  /// Keychip ID, typically identifying a specific machine.
  final String keychipID;

  /// Salt used in the SHA-256 hash for authentication.
  final String salt;

  /// Open game ID, typically used to identify the game.
  final String openGameID;

  /// Endpoint for CHIME QR code authentication.
  final String chimeEndpoint;

  /// Endpoint for encrypted and compressed title server requests.
  final String titleEndpoint;

  /// Mai-Encoding version for API requests.
  final String maiEncoding;

  RequestAdapter({
    required this.aesKey,
    required this.aesIv,
    required this.obfuscateParam,
    required this.keychipID,
    required this.salt,
    required this.openGameID,
    required this.chimeEndpoint,
    required this.titleEndpoint,
    required this.maiEncoding,
  });

  /// Construct from a given [DotEnv] instance.
  factory RequestAdapter.fromEnv(DotEnv env) {
    return RequestAdapter(
      aesKey: env['AES_KEY'] ?? '',
      aesIv: env['AES_IV'] ?? '',
      obfuscateParam: env['OBFUSCATE_PARAM'] ?? '',
      keychipID: env['KEYCHIP_ID'] ?? '',
      salt: env['SALT'] ?? '',
      openGameID: env['OPEN_GAME_ID'] ?? '',
      chimeEndpoint: env['CHIME_ENDPOINT'] ?? '',
      titleEndpoint: env['TITLE_ENDPOINT'] ?? '',
      maiEncoding: env['MAI_ENCODING'] ?? '1.53',
    );
  }

  /// Default adapter with empty values.
  ///
  /// Note: This should only be used for testing or when you plan to
  /// override values programmatically.
  factory RequestAdapter.defaultAdapter() {
    return RequestAdapter(
      aesKey: '',
      aesIv: '',
      obfuscateParam: '',
      keychipID: '',
      salt: '',
      openGameID: '',
      chimeEndpoint: '',
      titleEndpoint: '',
      maiEncoding: '1.53',
    );
  }

  @override
  String toString() {
    return 'RequestAdapter(aesKey: $aesKey, aesIv: $aesIv, obfuscateParam: $obfuscateParam, keychipID: $keychipID, salt: $salt, openGameID: $openGameID, chimeEndpoint: $chimeEndpoint, titleEndpoint: $titleEndpoint, maiEncoding: $maiEncoding)';
  }
}

/// Music data model for SDGB API.
class MusicData {
  final int musicId;
  final int level;
  final int playCount;
  final int achievement;
  final int comboStatus;
  final int syncStatus;
  final int deluxscoreMax;
  final int scoreRank;
  final int extNum1;

  MusicData({
    required this.musicId,
    required this.level,
    required this.playCount,
    required this.achievement,
    required this.comboStatus,
    required this.syncStatus,
    required this.deluxscoreMax,
    required this.scoreRank,
    required this.extNum1,
  });

  factory MusicData.defaultData() {
    return MusicData(
      musicId: 834,
      level: 4,
      playCount: 11,
      achievement: 91000,
      comboStatus: 0,
      syncStatus: 0,
      deluxscoreMax: 2102,
      scoreRank: 5,
      extNum1: 0,
    );
  }

  /// Constructs from a given [DotEnv] instance.
  ///
  /// Falls back to [defaultData] if environment variables are not set.
  factory MusicData.fromEnv(DotEnv env) {
    return MusicData(
      musicId: int.tryParse(env['MUSIC_ID'] ?? '') ?? 834,
      level: int.tryParse(env['MUSIC_LEVEL'] ?? '') ?? 4,
      playCount: int.tryParse(env['MUSIC_PLAY_COUNT'] ?? '') ?? 11,
      achievement: int.tryParse(env['MUSIC_ACHIEVEMENT'] ?? '') ?? 91000,
      comboStatus: int.tryParse(env['MUSIC_COMBO_STATUS'] ?? '') ?? 0,
      syncStatus: int.tryParse(env['MUSIC_SYNC_STATUS'] ?? '') ?? 0,
      deluxscoreMax: int.tryParse(env['MUSIC_DELUXSCORE_MAX'] ?? '') ?? 2102,
      scoreRank: int.tryParse(env['MUSIC_SCORE_RANK'] ?? '') ?? 5,
      extNum1: int.tryParse(env['MUSIC_EXT_NUM1'] ?? '') ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'musicId': musicId,
    'level': level,
    'playCount': playCount,
    'achievement': achievement,
    'comboStatus': comboStatus,
    'syncStatus': syncStatus,
    'deluxscoreMax': deluxscoreMax,
    'scoreRank': scoreRank,
    'extNum1': extNum1,
  };
}

/// Arcade information model for SDGB API.
class ArcadeInfo {
  final int regionId;
  final String regionName;
  final int placeId;
  final String placeName;
  final String clientId;

  ArcadeInfo({
    required this.regionId,
    required this.regionName,
    required this.placeId,
    required this.placeName,
    required this.clientId,
  });

  factory ArcadeInfo.defaultInfo() {
    return ArcadeInfo(
      regionId: 1,
      regionName: "北京",
      placeId: 1403,
      placeName: "插电师电玩北京西单大悦城店",
      clientId: "A63E01C2805",
    );
  }

  /// Constructs from a given [DotEnv] instance.
  ///
  /// Falls back to [defaultInfo] if environment variables are not set.
  factory ArcadeInfo.fromEnv(DotEnv env) {
    return ArcadeInfo(
      regionId: int.tryParse(env['ARCADE_REGION_ID'] ?? '') ?? 1,
      regionName: env['ARCADE_REGION_NAME'] ?? '北京',
      placeId: int.tryParse(env['ARCADE_PLACE_ID'] ?? '') ?? 1403,
      placeName: env['ARCADE_PLACE_NAME'] ?? '插电师电玩北京西单大悦城店',
      clientId: env['ARCADE_CLIENT_ID'] ?? 'A63E01C2805',
    );
  }

  Map<String, dynamic> toJson() => {
    'regionId': regionId,
    'regionName': regionName,
    'placeId': placeId,
    'placeName': placeName,
    'clientId': clientId,
  };
}
