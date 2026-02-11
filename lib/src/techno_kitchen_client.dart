import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive_io.dart';
import 'package:cookie_jar/cookie_jar.dart';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:intl/intl.dart';
import 'package:techno_kitchen_dart/src/config.dart';
import 'package:techno_kitchen_dart/src/encrypt_utils.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// A client for interacting with the SDGB API,
/// including CHIME QR code authentication and secure game data communication.
class TechnoKitchenClient {
  /// A adapter for request parameters and encryption settings.
  final RequestAdapter requestAdapter;

  /// Dio instance for making HTTP requests.
  late final Dio _dio;

  /// Cookie manager for handling cookies.
  late final CookieManager _cookieManager;

  /// The cookie jar used for storing cookies.
  CookieJar get cookieJar => _cookieManager.cookieJar;

  /// Extracts the host (including port if present) from a URL.
  String _extractHost(String url) {
    try {
      final uri = Uri.parse(url);
      if (uri.hasPort) {
        return '${uri.host}:${uri.port}';
      }
      return uri.host;
    } catch (e) {
      // Fallback: try to extract host manually
      final regex = RegExp(r'https?://([^/]+)');
      final match = regex.firstMatch(url);
      return match?.group(1) ?? url;
    }
  }

  /// Constructs a [TechnoKitchenClient] with custom parameters.
  TechnoKitchenClient(this.requestAdapter, {CookieJar? cookieJar}) {
    _dio = Dio();
    _cookieManager = CookieManager(cookieJar ?? CookieJar());
    _dio.interceptors.add(_cookieManager);
  }

  /// Constructs a [TechnoKitchenClient] with default parameters.
  ///
  /// Support Version: ?? ?.??<br>
  /// This is a deprecated constructor and will be removed in future versions.
  @Deprecated(' Use TechnoKitchenClient(RequestAdapter) instead.')
  TechnoKitchenClient.defaultValues(this.requestAdapter) {
    throw UnimplementedError(
      'This constructor is deprecated. Use TechnoKitchenClient(RequestAdapter) instead.',
    );
  }

  /// Sends a QR code authentication request to the Chime server.
  ///
  /// This is typically used to verify AIME card login.
  ///
  /// [qrCode]: CHIME QR code string.
  ///
  /// QRCode Structure: SGWCMAID<16-digit timestamp YYMMDDHHMMSS><64-character QR code>
  ///
  /// Returns a `Map<String, dynamic>` containing the server's response data.
  Future<Map<String, dynamic>> qrApi(String qrCode) async {
    // Ensure QR code is within valid length
    if (qrCode.length > 64) {
      qrCode = qrCode.substring(qrCode.length - 64);
    }

    // Get current timestamp in Asia/Tokyo timezone
    tzdata.initializeTimeZones();
    final tokyo = tz.getLocation('Asia/Tokyo');
    final now = tz.TZDateTime.now(tokyo);
    final timeStamp = DateFormat("yyMMddHHmmss").format(now);

    // Calculate authentication key using SHA256
    final authKey = sha256
        .convert(
          utf8.encode(
            requestAdapter.keychipID + timeStamp + requestAdapter.salt,
          ),
        )
        .toString()
        .toUpperCase();

    // Compose POST body
    final param = {
      "chipID": requestAdapter.keychipID,
      "openGameID": requestAdapter.openGameID,
      "key": authKey,
      "qrCode": qrCode,
      "timestamp": timeStamp,
    };

    // Custom headers required by the server
    final headers = {
      "Contention": "Keep-Alive",
      "Host": _extractHost(requestAdapter.chimeEndpoint),
      "User-Agent": "WC_AIME_LIB",
    };

    try {
      final res = await _dio.post(
        requestAdapter.chimeEndpoint,
        options: Options(headers: headers),
        data: jsonEncode(param),
      );

      if (res.statusCode != 200) {
        throw Exception("Response error: ${res.statusCode}");
      }

      return res.data is Map ? res.data : jsonDecode(res.data.toString());
    } on DioException catch (e) {
      throw Exception("Network error: ${e.message}");
    }
  }

  /// Sends encrypted and compressed game data to the title server.
  ///
  /// [data]: Raw JSON or string content to be sent.
  /// [useApi]: API endpoint name (without hashing).
  /// [userId]: User identifier used in headers for authentication.
  ///
  /// Returns the decrypted string response from the server.
  Future<String> sdgbApi(String data, String useApi, int userId) async {
    final aes = AESPKCS7(requestAdapter.aesKey, requestAdapter.aesIv);

    // Encrypt and compress the payload
    final compressedData = ZLibEncoder().encode(utf8.encode(data));
    final encryptedData = aes.encryptBytes(Uint8List.fromList(compressedData));

    // Generate obfuscated API hash
    final hashApi = getHashApi(
      useApi,
      "MaimaiChn",
      requestAdapter.obfuscateParam,
    );

    // Build headers
    final headers = <String, String>{
      "User-Agent": "$hashApi#$userId",
      "Content-Type": "application/json",
      "Mai-Encoding": requestAdapter.maiEncoding,
      "Accept-Encoding": "",
      "Charset": "UTF-8",
      "Content-Encoding": "deflate",
      "Host": _extractHost(requestAdapter.titleEndpoint),
    };

    try {
      final response = await _dio.post(
        requestAdapter.titleEndpoint + hashApi,
        options: Options(headers: headers, responseType: ResponseType.bytes),
        data: Stream.fromIterable([encryptedData]),
      );

      if (response.statusCode != 200) {
        throw Exception(
          "Response error: ${response.statusCode}\n${response.data}",
        );
      }

      // Decrypt and decompress server response
      final decrypted = aes.decryptBytes(response.data);
      final decompressed = ZLibDecoder().decodeBytes(decrypted);
      return utf8.decode(decompressed);
    } on DioException catch (e) {
      throw Exception("Network error: ${e.message}");
    }
  }
}
