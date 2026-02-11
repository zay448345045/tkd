import 'dart:convert';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:dotenv/dotenv.dart';
import 'package:techno_kitchen_dart/src/config.dart';
import 'package:techno_kitchen_dart/src/techno_kitchen_client.dart';
import 'package:techno_kitchen_dart/src/user_session.dart';

/// Main entry point for interacting with the SDGB API.
///
/// This class provides high-level methods for common operations like
/// login, logout, fetching user data, etc.
class TechnoKitchen {
  late final TechnoKitchenClient _client;
  late final Config _config;

  /// Creates a [TechnoKitchen] instance with a [Config].
  ///
  /// [config] - The configuration for API requests.
  /// [cookieJar] - Optional cookie jar for session isolation. If not provided,
  ///               a new [CookieJar] will be created.
  TechnoKitchen(this._config, {CookieJar? cookieJar}) {
    _client = TechnoKitchenClient(_config.requestAdapter, cookieJar: cookieJar);
  }

  /// Creates a [TechnoKitchen] instance from environment variables.
  TechnoKitchen.fromEnv(DotEnv env, {CookieJar? cookieJar})
    : this(Config.fromEnv(env), cookieJar: cookieJar);

  /// Creates a [TechnoKitchen] instance with custom components.
  ///
  /// [client] - A pre-configured [TechnoKitchenClient].
  /// [config] - A [Config] containing all settings.
  TechnoKitchen.custom(this._client, this._config);

  /// The underlying API client.
  TechnoKitchenClient get client => _client;

  /// The configuration containing request adapter, music data, and arcade info.
  Config get config => _config;

  /// The request adapter for low-level API access.
  RequestAdapter get requestAdapter => _config.requestAdapter;

  /// The default music data.
  MusicData get musicData => _config.musicData;

  /// The arcade information.
  ArcadeInfo get arcadeInfo => _config.arcadeInfo;

  /// Creates a new [UserSession] with the given [qrCode].
  ///
  /// The [qrCode] should be in the format:
  /// SGWCMAID<16-digit timestamp YYMMDDHHMMSS><64-character QR code>
  ///
  /// Each [UserSession] has its own isolated [CookieJar] to prevent
  /// cookie interference between different sessions.
  ///
  /// Example:
  /// ```dart
  /// final technoKitchen = TechnoKitchen(config);
  /// final session = technoKitchen.createSession(qrCode);
  /// await session.init();
  /// await session.login();
  /// ```
  UserSession createSession(String qrCode, {CookieJar? cookieJar}) {
    return UserSession(qrCode, _config, cookieJar: cookieJar);
  }

  Future<String> getUserId(String qrCode) async {
    return (await _client.qrApi(qrCode))['userID'] as String;
  }

  Future<String> login(int userId, String token, int timestamp) async {
    final data = {
      "userId": userId,
      "accessCode": "",
      "regionId": _config.arcadeInfo.regionId,
      "placeId": _config.arcadeInfo.placeId,
      "clientId": _config.arcadeInfo.clientId,
      "dateTime": timestamp - 600,
      "loginDateTime": timestamp,
      "isContinue": false,
      "genericFlag": 0,
      "token": token,
    };

    return await _client.sdgbApi(jsonEncode(data), "UserLoginApi", userId);
  }

  Future<String> logout(int userId, int timestamp) async {
    final data = {
      "userId": userId,
      "accessCode": "",
      "regionId": _config.arcadeInfo.regionId,
      "placeId": _config.arcadeInfo.placeId,
      "clientId": _config.arcadeInfo.clientId,
      "loginDateTime": timestamp,
      "type": 1,
    };

    final result = await _client.sdgbApi(
      jsonEncode(data),
      "UserLogoutApi",
      userId,
    );

    return result;
  }

  Future<String> preview(int userId, String token) async {
    final data = {
      "userId": userId,
      "segaIdAuthKey": "",
      "token": token,
      "clientId": _config.arcadeInfo.clientId,
    };
    final result = await _client.sdgbApi(
      jsonEncode(data),
      "GetUserPreviewApi",
      userId,
    );

    return result;
  }

  Future<String> getUserData(int userId) async {
    final data = {"userId": userId};

    return await _client.sdgbApi(jsonEncode(data), "GetUserDataApi", userId);
  }

  Future<String> getUserMusic(
    int userId, {
    int nextIndex = 0,
    int maxCount = 10000,
  }) async {
    final data = {
      "userId": userId,
      "nextIndex": nextIndex,
      "maxCount": maxCount,
    };

    return await _client.sdgbApi(jsonEncode(data), "GetUserMusicApi", userId);
  }
}
