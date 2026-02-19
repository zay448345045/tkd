import 'dart:convert';

import 'package:dotenv/dotenv.dart';
import 'package:techno_kitchen_dart/techno_kitchen_dart.dart';
import 'package:test/test.dart';
import 'package:timezone/data/latest_10y.dart' as tzdata;

/// Tests for the SDGB API using the TechnoKitchenClient.
///
/// You need to have a valid QR code in `test/qr_code.txt`
///
/// The QR code should be in the format: SGWCMAID<16-digit timestamp YYMMDDHHMMSS><64-character QR code>
///
/// USE TEST ACCOUNT ONLY.
/// WE ARE NOT RESIPONSIBLE FOR YOUR ACCOUNT.
void main() {
  group('SDGB API Test', () {
    late TechnoKitchenClient client;
    late TechnoKitchen technoKitchen;
    late DotEnv env;
    late String qrCode;
    late int userId;
    late String token;

    setUp(() {
      env = DotEnv()..load();
      technoKitchen = TechnoKitchen.fromEnv(env);
      client = technoKitchen.client;
      tzdata.initializeTimeZones();

      // Leave qrCode empty will be read from file
      qrCode =
          'SGWCMAID2602120332341E7D48221858D5AF87AD28C5725F154A4BAD8AC1EF6A689F3CC5D9CFAA816CD5';
    });

    test('QR Code Test', () async {
      if (qrCode.isEmpty) {
        final qrCode = env['QR_CODE'];
        expect(qrCode, isNotNull, reason: 'QR_CODE undefined');
        expect(qrCode!.isNotEmpty, isTrue, reason: 'qrCode is empty');
      } else {
        print('Using provided QR code: $qrCode');
      }

      final result = await client.qrApi(qrCode);

      print(jsonEncode(result));

      expect(result, isA<Map<String, dynamic>>());

      expect(result.containsKey('errorID'), isTrue, reason: 'Missing errorID');
      expect(result.containsKey('userID'), isTrue, reason: 'Missing userID');

      expect(
        result['errorID'],
        equals(0),
        reason: 'errorID should be 0 for successful response',
      );
    });

    test("User Preview", () async {
      final qrResult = await client.qrApi(qrCode);
      userId = qrResult['userID'] as int;
      token = qrResult['token'] as String;

      final previewResult = await technoKitchen.preview(userId, token);

      print(previewResult);

      expect(
        previewResult.isNotEmpty,
        isTrue,
        reason: 'Preview result should not be empty',
      );
    });

    test("Get User Data", () async {
      final timestamp = DateTime.now().millisecondsSinceEpoch ~/ 1000;

      final qrResult = await client.qrApi(qrCode);
      userId = qrResult['userID'] as int;
      token = qrResult['token'] as String;

      final loginResult = await technoKitchen.login(userId, token, timestamp);
      print(loginResult);
      print(
        'login successful, timestamp: $timestamp, userId: $userId, token: $token',
      );
      try {
        final userDataResult = await technoKitchen.getUserData(userId);
        print(userDataResult);
        final logoutResult = await technoKitchen.logout(userId, timestamp);
        print(logoutResult);
      } catch (e) {
        fail('User data test failed with exception: $e');
      }
    });

    test("logout", () async {
      final timestamp = 1770799915;
      userId = 11901192;
      try {
        final logoutResult = await technoKitchen.logout(userId, timestamp);
        print(logoutResult);
      } catch (e) {
        fail('Logout test failed with exception: $e');
      }
    });

    test("get User Music", () async {
      //final timestamp = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      expect(
        userId,
        isNot(equals(0)),
        reason: 'userId should be set after QR code test or manually',
      );
      //final loginResult = await technoKitchen.login(userId, timestamp);
      //print(loginResult);
      final userMusicResult = await technoKitchen.getUserMusic(
        userId,
        maxCount: 50,
      );
      print(userMusicResult);
      //final logoutResult = await technoKitchen.logout(userId, timestamp);
      //print(logoutResult);
    });

    group('UserSession Tests', () {
      late UserSession session;

      final qrCode1 =
          "SGWCMAID260219182046CAFE986F2C3341903A535BB448B36496B773A57CDA78115F54EEB30CE757501F";

      setUp(() {
        session = technoKitchen.createSession(qrCode1);
      });

      tearDown(() async {
        if (session.isLoggedIn) {
          try {
            await session.logout();
          } catch (e) {
            // Ignore logout errors
          }
        }
      });

      test('UserSession Init Test', () async {
        expect(session.isInitialized, isFalse);
        expect(session.isLoggedIn, isFalse);

        final userId = await session.init();

        expect(session.isInitialized, isTrue);
        expect(session.userId, equals(userId));
        expect(session.token, isNotEmpty);
        print('UserSession initialized: userId=$userId');
      });

      test('UserSession Login Test', () async {
        await session.init();
        
        final loginResult = await session.login();

        expect(session.isLoggedIn, isTrue);
        expect(loginResult, isNotEmpty);
        print('UserSession login successful: ${session.loginId}');
        print('Session info: $session');
      });

      test('UserSession Get User Preview Test', () async {
        await session.init();

        final previewResult = await session.getUserPreview();

        expect(previewResult, isA<UserPreview>());
        expect(previewResult.userId, equals(session.userId));
        expect(previewResult.userName, isNotEmpty);
        expect(previewResult.errorId, equals(0));
        print('UserSession preview: ${previewResult.userName}, Rating: ${previewResult.playerRating}');
      });

      test('UserSession Exception Test - Not Initialized', () async {
        expect(
          () => session.login(),
          throwsA(isA<NotInitializedException>()),
        );

        expect(
          () => session.userId,
          throwsA(isA<NotInitializedException>()),
        );
      });

      test('UserSession Exception Test - Not Logged In', () async {
        await session.init();

        expect(
          () => session.getUserData(),
          throwsA(isA<NotLoggedInException>()),
        );

        expect(
          () => session.timestamp,
          throwsA(isA<NotLoggedInException>()),
        );
      });

      test('UserSession fromUrl Test', () {
        final url = 'https://wq.waleak.net/qrcode/req/MAID2602120332341E7D48221858D5AF87AD28C5725F154A4BAD8AC1EF6A689F3CC5D9CFAA816CD5.html?l=CN&t=1234567890';
        
        final sessionFromUrl = UserSession.fromUrl(url, config: technoKitchen.config);
        
        expect(sessionFromUrl.qrCode, equals(qrCode));
        expect(sessionFromUrl.isInitialized, isFalse);
        print('UserSession from URL: ${sessionFromUrl.qrCode}');
      });

      test('UserSession Full Flow Test', () async {
        // Step 1: Init
        final userId = await session.init();
        expect(session.isInitialized, isTrue);
        print('Step 1 - Initialized: userId=$userId');

        // Step 2: Get preview
        final preview = await session.getUserPreview();
        expect(preview, isA<UserPreview>());
        expect(preview.userId, equals(userId));
        expect(preview.userName, isNotEmpty);
        expect(preview.errorId, equals(0));
        print('Step 2 - Got preview: ${preview.userName}, Rating: ${preview.playerRating}');

        // Step 3: Login
        await session.login();
        expect(session.isLoggedIn, isTrue);
        print('Step 3 - Logged in: loginId=${session.loginId}');

        // Step 4: Get user data
        final userData = await session.getUserData();
        expect(userData.userId, equals(userId));
        print('Step 4 - Got user data: ${userData.userData.userName}');

        // Step 5: Get user music
        final userMusic = await session.getUserMusic(maxCount: 10);
        expect(userMusic, isNotEmpty);
        print('Step 5 - Got user music');

        // Step 6: Logout
        final logoutResult = await session.logout();
        expect(session.isLoggedIn, isFalse);
        expect(session.isInvalidated, isTrue);
        print('Step 6 - Logged out: $logoutResult');
      });
    });
  });
}
