import 'dart:convert';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:techno_kitchen_dart/src/config.dart';
import 'package:techno_kitchen_dart/src/models/login_result.dart';
import 'package:techno_kitchen_dart/src/models/player_data.dart';
import 'package:techno_kitchen_dart/src/models/user_preview.dart';
import 'package:techno_kitchen_dart/src/techno_kitchen.dart';

/// Exception thrown when an operation requires the session to be initialized
/// but it hasn't been initialized yet.
class NotInitializedException implements Exception {
  final String message;
  NotInitializedException([
    this.message = 'Session not initialized. Call init() first.',
  ]);
  @override
  String toString() => 'NotInitializedException: $message';
}

/// Exception thrown when an operation requires the session to be logged in
/// but it hasn't been logged in yet.
class NotLoggedInException implements Exception {
  final String message;
  NotLoggedInException([this.message = 'Not logged in. Call login() first.']);
  @override
  String toString() => 'NotLoggedInException: $message';
}

/// Exception thrown when the session has been invalidated (logged out).
class SessionInvalidatedException implements Exception {
  final String message;
  SessionInvalidatedException([this.message = 'Session has been invalidated.']);
  @override
  String toString() => 'SessionInvalidatedException: $message';
}

/// Exception thrown when the session has expired (exceeded 20 minutes).
class SessionExpiredException implements Exception {
  final String message;
  SessionExpiredException([
    this.message = 'Session has expired (exceeded 20 minutes).',
  ]);
  @override
  String toString() => 'SessionExpiredException: $message';
}

/// Exception thrown when the QR code has expired (exceeded 10 minutes).
class QRCodeExpiredException implements Exception {
  final String message;
  QRCodeExpiredException([
    this.message = 'QR code has expired (exceeded 10 minutes).',
  ]);
  @override
  String toString() => 'QRCodeExpiredException: $message';
}

/// Exception thrown when the account cannot log in due to its ban state.
class UserBannedException implements Exception {
  final String message;
  UserBannedException([
    this.message = 'User cannot log in because banState is 2.',
  ]);
  @override
  String toString() => 'UserBannedException: $message';
}

/// Represents a user session for interacting with the SDGB API.
///
/// Usage:
/// ```dart
/// final session = UserSession(qrCode, config);
/// await session.init();
/// await session.login();
/// final userData = await session.getUserData();
/// await session.logout();
/// ```
class UserSession {
  /// The QR code used for authentication.
  /// Format: SGWCMAID<16-digit timestamp YYMMDDHHMMSS><64-character QR code>
  final String qrCode;

  /// The configuration for API requests.
  final Config config;

  /// The underlying TechnoKitchen instance.
  late final TechnoKitchen _technoKitchen;

  /// Cookie jar for managing cookies.
  final CookieJar _cookieJar;

  /// Session state
  bool _initialized = false;
  bool _loggedIn = false;
  bool _invalidated = false;

  /// Session data
  int? _userId;
  String? _token;
  int? _timestamp;
  String? _loginId;
  LoginResult? _loginResult;

  /// User data cache
  PlayerData? _playerData;

  /// Login time in milliseconds since epoch
  int? _loginTime;

  /// Session timeout duration (20 minutes)
  static const int _sessionTimeoutMs = 20 * 60 * 1000;

  /// QR code validity duration (10 minutes)
  static const int _qrCodeTimeoutMs = 10 * 60 * 1000;

  /// Creates a new [UserSession] with the given [qrCode] and [config].
  ///
  /// The [qrCode] should be in the format:
  /// SGWCMAID<16-digit timestamp YYMMDDHHMMSS><64-character QR code>
  ///
  /// Each [UserSession] has its own isolated [CookieJar] to prevent
  /// cookie interference between different sessions.
  UserSession(this.qrCode, this.config, {CookieJar? cookieJar})
    : _cookieJar = cookieJar ?? CookieJar() {
    _technoKitchen = TechnoKitchen(config, cookieJar: _cookieJar);
  }

  /// Creates a [UserSession] from environment variables.
  ///
  /// Each [UserSession] has its own isolated [CookieJar] to prevent
  /// cookie interference between different sessions.
  UserSession.fromEnv(this.qrCode, {required this.config, CookieJar? cookieJar})
    : _cookieJar = cookieJar ?? CookieJar() {
    _technoKitchen = TechnoKitchen(config, cookieJar: _cookieJar);
  }

  /// Parses a QR code URL and creates a [UserSession].
  ///
  /// Supports URL format:
  /// `https://wq.waleak.net/qrcode/req/MAID<timestamp><code>.html?...`
  ///
  /// The URL will be parsed to extract the standard QR code format:
  /// `SGWCMAID<16-digit timestamp YYMMDDHHMMSS><64-character QR code>`
  ///
  /// Example:
  /// ```dart
  /// final url = 'https://wq.waleak.net/qrcode/req/MAID26072....html?l=...';
  /// final session = UserSession.fromUrl(url, config: config);
  /// ```
  factory UserSession.fromUrl(
    String url, {
    required Config config,
    CookieJar? cookieJar,
  }) {
    final qrCode = _parseQRCodeUrl(url);
    return UserSession(qrCode, config, cookieJar: cookieJar);
  }

  /// Parses a QR code URL and extracts the standard QR code format.
  ///
  /// Input URL format:
  /// `https://wq.waleak.net/qrcode/req/MAID<timestamp><code>.html?...`
  ///
  /// Output QR code format:
  /// `SGWCMAID<16-digit timestamp YYMMDDHHMMSS><64-character QR code>`
  ///
  /// Throws [FormatException] if the URL format is invalid.
  static String _parseQRCodeUrl(String url) {
    // Extract the MAIDxxx.html part from the URL path
    final uri = Uri.parse(url);
    final path = uri.path;

    // Expected path format: /qrcode/req/MAID<timestamp><code>.html
    final maidRegex = RegExp(r'/req/MAID(\d{14}[A-Fa-f0-9]{64})\.html');
    final match = maidRegex.firstMatch(path);

    if (match == null) {
      throw FormatException(
        'Invalid QR code URL format. Expected: /req/MAID<timestamp><code>.html',
      );
    }

    // Extract the content after MAID and before .html
    final maidContent = match.group(1)!;

    // Assemble into standard QR code format: SGWCMAID<timestamp><code>
    return 'SGWCMAID$maidContent';
  }

  /// Whether the session has been initialized (qrApi called successfully).
  bool get isInitialized => _initialized && !_invalidated;

  /// Whether the session is currently logged in.
  bool get isLoggedIn => _loggedIn && !_invalidated;

  /// Whether the session has been invalidated.
  bool get isInvalidated => _invalidated;

  /// The user ID obtained after initialization.
  int get userId {
    _checkState();
    if (_userId == null) {
      throw NotInitializedException();
    }
    return _userId!;
  }

  /// The token obtained after initialization.
  String get token {
    _checkState();
    if (_token == null) {
      throw NotInitializedException();
    }
    return _token!;
  }

  /// The timestamp obtained after login.
  int get timestamp {
    _checkState();
    if (_timestamp == null) {
      throw NotLoggedInException();
    }
    return _timestamp!;
  }

  /// The login ID obtained after login.
  String? get loginId => _loginId;

  /// The login result obtained after login.
  LoginResult? get loginResult => _loginResult;

  /// The cookie jar used by this session.
  CookieJar get cookieJar => _cookieJar;

  /// The login time in milliseconds since epoch.
  ///
  /// Returns null if not logged in yet.
  int? get loginTime => _loginTime;

  /// Whether the session has expired (exceeded 20 minutes since login).
  bool get isExpired {
    if (_loginTime == null) return false;
    final elapsed = DateTime.now().millisecondsSinceEpoch - _loginTime!;
    return elapsed > _sessionTimeoutMs;
  }

  /// The remaining time in milliseconds before the session expires.
  ///
  /// Returns 0 if the session has already expired or not logged in.
  int get remainingTimeMs {
    if (_loginTime == null) return 0;
    final elapsed = DateTime.now().millisecondsSinceEpoch - _loginTime!;
    final remaining = _sessionTimeoutMs - elapsed;
    return remaining > 0 ? remaining : 0;
  }

  /// The remaining time as a [Duration] before the session expires.
  ///
  /// Returns Duration.zero if the session has already expired or not logged in.
  Duration get remainingTime => Duration(milliseconds: remainingTimeMs);

  /// Checks if the session is in a valid state.
  void _checkState() {
    if (_invalidated) {
      throw SessionInvalidatedException();
    }
  }

  /// Checks if the session is initialized.
  void _checkInitialized() {
    _checkState();
    if (!_initialized) {
      throw NotInitializedException();
    }
  }

  /// Checks if the session is logged in and not expired.
  void _checkLoggedIn() {
    _checkInitialized();
    if (!_loggedIn) {
      throw NotLoggedInException();
    }
    _checkExpired();
  }

  /// Checks if the session has expired (exceeded 20 minutes).
  ///
  /// If expired, invalidates the session and throws [SessionExpiredException].
  void _checkExpired() {
    if (_loginTime == null) return;
    final elapsed = DateTime.now().millisecondsSinceEpoch - _loginTime!;
    if (elapsed > _sessionTimeoutMs) {
      _invalidated = true;
      _loggedIn = false;
      throw SessionExpiredException();
    }
  }

  /// Checks if the QR code has expired (exceeded 10 minutes).
  ///
  /// QR code format: SGWCMAID<16-digit timestamp YYMMDDHHMMSS><64-character QR code>
  /// Throws [QRCodeExpiredException] if the QR code has expired.
  void _checkQRCodeExpired() {
    // QR code must be at least 8 + 12 = 20 characters long
    if (qrCode.length < 20) {
      throw FormatException('Invalid QR code format: too short');
    }

    // Extract timestamp (YYMMDDHHMMSS) from position 8 to 20
    final timestampStr = qrCode.substring(8, 20);
    if (timestampStr.length != 12) {
      throw FormatException('Invalid QR code timestamp format');
    }

    // Parse timestamp: YYMMDDHHMMSS
    final year = int.parse(timestampStr.substring(0, 2)) + 2000; // 20YY
    final month = int.parse(timestampStr.substring(2, 4));
    final day = int.parse(timestampStr.substring(4, 6));
    final hour = int.parse(timestampStr.substring(6, 8));
    final minute = int.parse(timestampStr.substring(8, 10));
    final second = int.parse(timestampStr.substring(10, 12));

    final qrTime = DateTime(year, month, day, hour, minute, second);
    final now = DateTime.now();
    final elapsed = now.difference(qrTime);

    if (elapsed.inMilliseconds > _qrCodeTimeoutMs) {
      throw QRCodeExpiredException(
        'QR code expired: generated at ${qrTime.toIso8601String()}, elapsed: ${elapsed.inMinutes} minutes',
      );
    }
  }

  /// Initializes the session by calling qrApi to get userID and token.
  ///
  /// The QR code is valid for 10 minutes after generation.
  /// Throws [QRCodeExpiredException] if the QR code has expired.
  /// Returns the userId on success.
  Future<int> init() async {
    if (_initialized) {
      throw StateError('Session already initialized');
    }
    _checkState();

    // Check QR code expiration before calling API
    _checkQRCodeExpired();

    final result = await _technoKitchen.client.qrApi(qrCode);

    if (result['errorID'] != 0) {
      throw Exception('QR login failed with errorID: ${result['errorID']}');
    }

    _userId = result['userID'] as int;
    _token = result['token'] as String;
    _initialized = true;

    return _userId!;
  }

  /// Logs in the user to obtain timestamp, token, loginId and cookie.
  ///
  /// Must call [init] before calling this method.
  /// Returns the login result string on success.
  Future<String> login() async {
    _checkInitialized();

    if (_loggedIn) {
      throw StateError('Already logged in');
    }

    final userPreview = await getUserPreview();
    if (userPreview.isLogin) {
      throw StateError('User is already logged in');
    }
    if (userPreview.banState == 2) {
      throw UserBannedException(
        'User cannot log in because banState is 2 for userId: ${userPreview.userId}',
      );
    }

    _timestamp = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    _loginTime = DateTime.now().millisecondsSinceEpoch;

    final result = await _technoKitchen.login(_userId!, _token!, _timestamp!);

    // Parse login result using LoginResult model
    try {
      _loginResult = loginResultFromJson(result);
      if (_loginResult!.returnCode != 1) {
        throw Exception(
          'Login failed with returnCode: ${_loginResult!.returnCode}',
        );
      }
      _loginId = _loginResult!.loginId.toString();
    } catch (e) {
      // If parsing fails, try to extract loginId manually as fallback
      try {
        final jsonResult = jsonDecode(result);
        if (jsonResult['returnCode'] != 1) {
          throw Exception(
            'Login failed with returnCode: ${jsonResult['returnCode']}',
          );
        }
        _loginId = jsonResult['loginId']?.toString();
      } catch (_) {
        rethrow;
      }
    }

    _loggedIn = true;
    return result;
  }

  /// Gets the user preview information.
  ///
  /// Can be called after [init] but before [login].
  /// Returns a [UserPreview] object containing user preview data.
  Future<UserPreview> getUserPreview() async {
    _checkInitialized();
    final result = await _technoKitchen.preview(_userId!, _token!);
    print('User preview result: $result');
    return userPreviewFromJson(result);
  }

  /// Gets the user data.
  ///
  /// Must call [login] before calling this method.
  Future<PlayerData> getUserData() async {
    _checkLoggedIn();

    final result = await _technoKitchen.getUserData(_userId!);
    _playerData = playerDataFromJson(result);
    return _playerData!;
  }

  /// Gets the user music data.
  ///
  /// Must call [login] before calling this method.
  /// [nextIndex] - The starting index for pagination.
  /// [maxCount] - The maximum number of records to return.
  Future<String> getUserMusic({int nextIndex = 0, int maxCount = 10000}) async {
    _checkLoggedIn();
    return await _technoKitchen.getUserMusic(
      _userId!,
      nextIndex: nextIndex,
      maxCount: maxCount,
    );
  }

  /// Sends a request to a custom API endpoint.
  ///
  /// Must call [login] before calling this method.
  ///
  /// [apiName] - The API endpoint name (e.g., "GetUserItemApi", "GetUserCharacterApi").
  /// [data] - The request data as a JSON-encodable Map. If null, defaults to {"userId": userId}.
  ///
  /// Returns the decrypted string response from the server.
  ///
  /// Example:
  /// ```dart
  /// // Call custom endpoint
  /// final response = await session.requestEndpoint('GetUserItemApi', {
  ///   'userId': session.userId,
  ///   'nextIndex': 0,
  ///   'maxCount': 100,
  /// });
  /// print(response);
  /// ```
  Future<String> requestEndpoint(
    String apiName, [
    Map<String, dynamic>? data,
  ]) async {
    _checkLoggedIn();

    final requestData = data ?? {'userId': _userId};
    final jsonData = jsonEncode(requestData);

    return await _technoKitchen.client.sdgbApi(jsonData, apiName, _userId!);
  }

  /// Logs out the user and invalidates the session.
  ///
  /// After calling this method, the session cannot be used anymore.
  Future<String> logout() async {
    _checkLoggedIn();

    try {
      final result = await _technoKitchen.logout(_userId!, _timestamp!);

      // Parse logout result and check returnCode
      final jsonResult = jsonDecode(result);
      if (jsonResult['returnCode'] != 1) {
        throw Exception(
          'Logout failed with returnCode: ${jsonResult['returnCode']}',
        );
      }

      _invalidated = true;
      _loggedIn = false;
      return result;
    } catch (e) {
      _invalidated = true;
      _loggedIn = false;
      rethrow;
    }
  }

  /// Invalidates the session without calling the logout API.
  ///
  /// This can be used to clean up resources when the session is no longer needed.
  void invalidate() {
    _invalidated = true;
    _loggedIn = false;
  }

  /// Gets the cached player data if available.
  PlayerData? get cachedPlayerData => _playerData;

  @override
  String toString() {
    final expiredInfo = _loggedIn
        ? ', expired: $isExpired, remaining: ${remainingTime.inMinutes}m'
        : '';
    return 'UserSession(userId: $_userId, initialized: $_initialized, loggedIn: $_loggedIn, invalidated: $_invalidated$expiredInfo)';
  }
}
