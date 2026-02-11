import 'dart:convert';

LoginResult loginResultFromJson(String str) =>
    LoginResult.fromJson(json.decode(str));

String loginResultToJson(LoginResult data) => json.encode(data.toJson());

class LoginResult {
  int returnCode;
  DateTime lastLoginDate;
  int loginCount;
  int consecutiveLoginCount;
  double loginId;
  String token;

  LoginResult({
    required this.returnCode,
    required this.lastLoginDate,
    required this.loginCount,
    required this.consecutiveLoginCount,
    required this.loginId,
    required this.token,
  });

  factory LoginResult.fromJson(Map<String, dynamic> json) => LoginResult(
    returnCode: json["returnCode"],
    lastLoginDate: DateTime.parse(json["lastLoginDate"]),
    loginCount: json["loginCount"],
    consecutiveLoginCount: json["consecutiveLoginCount"],
    loginId: json["loginId"]?.toDouble(),
    token: json["token"],
  );

  Map<String, dynamic> toJson() => {
    "returnCode": returnCode,
    "lastLoginDate": lastLoginDate.toIso8601String(),
    "loginCount": loginCount,
    "consecutiveLoginCount": consecutiveLoginCount,
    "loginId": loginId,
    "token": token,
  };
}
