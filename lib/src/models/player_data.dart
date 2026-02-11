import 'dart:convert';

PlayerData playerDataFromJson(String str) =>
    PlayerData.fromJson(json.decode(str));

String playerDataToJson(PlayerData data) => json.encode(data.toJson());

class PlayerData {
  int userId;
  UserData userData;
  int banState;

  PlayerData({
    required this.userId,
    required this.userData,
    required this.banState,
  });

  factory PlayerData.fromJson(Map<String, dynamic> json) => PlayerData(
    userId: json["userId"],
    userData: UserData.fromJson(json["userData"]),
    banState: json["banState"],
  );

  Map<String, dynamic> toJson() => {
    "userId": userId,
    "userData": userData.toJson(),
    "banState": banState,
  };
}

class UserData {
  /// Access Code 目前国服没有使用 Aime, 所以总是 null
  dynamic accessCode;

  /// 用户名
  String userName;

  /// 好友码
  dynamic friendCode;

  /// 是否为 NET 成员，一般为 1
  int isNetMember;

  /// 点数
  int point;

  /// 总点数
  int totalPoint;

  /// 玩家 Rating (gradeRating + musicRating 之和)
  int playerRating;

  /// 玩家往期版本 Rating (即 Best 35 Rating)
  int playerOldRating;

  /// 玩家当期版本 Rating (即 Best 15 Rating)
  int playerNewRating;

  /// 玩家历史最高 Rating
  int highestRating;

  /// 玩家段位 Rating (DX 2023 后弃用，一般为 0)
  int gradeRating;

  /// 玩家曲目 Rating
  int musicRating;

  /// 玩家当前段位 (DX 2023 后弃用，一般为 0)
  int gradeRank;

  /// 玩家当前段位 (DX 2023+)
  int courseRank;
  // 玩家当前友人对战阶级
  int classRank;

  /// 装备的姓名框 ID
  int nameplateId;

  /// 装备的背景 ID
  int frameId;

  /// 装备的头像 ID
  int iconId;

  /// 装备的称号 ID (一般为 0, 这里疑似使用 plateId 和 titleId 单独区分内容和颜色)
  int trophyId;

  /// 装备的称号（颜色？） ID
  int plateId;

  /// 装备的称号（文本？） ID
  int titleId;

  /// 搭档 ID
  int partnerId;

  /// 旅行伙伴配置 (5 个槽位)
  List<int> charaSlot;

  /// 旅行伙伴锁定配置 (5 个槽位)
  List<int> charaLockSlot;
  int contentBit;
  int selectMapId;
  int playCount;
  int currentPlayCount;
  int playVsCount;
  int playSyncCount;
  int winCount;
  int helpCount;
  int comboCount;

  /// 玩家总 DX 分数
  int totalDeluxscore;

  /// 玩家 Basic 难度总 DX 分数
  int totalBasicDeluxscore;

  /// 玩家 Advanced 难度总 DX 分数
  int totalAdvancedDeluxscore;

  /// 玩家 Expert 难度总 DX 分数
  int totalExpertDeluxscore;

  /// 玩家 Master 难度总 DX 分数
  int totalMasterDeluxscore;

  /// 玩家 Re:Master 难度总 DX 分数
  int totalReMasterDeluxscore;

  /// 玩家总 SYNC 数
  int totalSync;

  /// 玩家 Basic 难度总 SYNC 数
  int totalBasicSync;

  /// 玩家 Advanced 难度总 SYNC 数
  int totalAdvancedSync;

  /// 玩家 Expert 难度总 SYNC 数
  int totalExpertSync;

  /// 玩家 Master 难度总 SYNC 数
  int totalMasterSync;

  /// 玩家 Re:Master 难度总 SYNC 数
  int totalReMasterSync;

  /// 玩家总达成率
  int totalAchievement;

  /// 玩家 Basic 难度总达成率
  int totalBasicAchievement;

  /// 玩家 Advanced 难度总达成率
  int totalAdvancedAchievement;

  /// 玩家 Expert 难度总达成率
  int totalExpertAchievement;

  /// 玩家 Master 难度总达成率
  int totalMasterAchievement;

  /// 玩家 Re:Master 难度总达成率
  int totalReMasterAchievement;
  //上次阅读活动公告的时间
  DateTime eventWatchedDate;
  // 上次游玩游戏的 ID (一般为 null)
  dynamic lastGameId;

  /// 上次游玩游戏的版本
  String lastRomVersion;

  /// 上次游玩游戏的数据版本
  String lastDataVersion;

  /// 上次登录时间
  DateTime lastLoginDate;

  /// 上次游玩时间
  DateTime lastPlayDate;

  /// 上次双人登录时间
  DateTime lastPairLoginDate;

  /// 上次试玩时间 (Free Play)
  DateTime lastTrialPlayDate;

  /// 上次游玩所使用的点数
  int lastPlayCredit;

  /// 上次游玩模式
  int lastPlayMode;

  /// 上次游玩地点 ID
  int lastPlaceId;

  /// 上次游玩地点名称 (国服一般为 null)
  dynamic lastPlaceName;
  int lastAllNetId;
  int lastRegionId;

  /// 上次游玩地区名称
  String lastRegionName;
  dynamic lastClientId;

  /// 上次游玩国家代码 (国服为 "CHN")
  String lastCountryCode;

  /// 上次选择的电子货币支付方式 (仅日服使用)
  int lastSelectEMoney;

  /// 上次选择的倍券
  int lastSelectTicket;
  int lastSelectCourse;
  int lastCountCourse;
  String firstGameId;
  String firstRomVersion;
  String firstDataVersion;

  /// 首次游玩时间
  DateTime firstPlayDate;
  String compatibleCmVersion;

  /// 旅行伙伴总觉醒数
  int totalAwake;
  DateTime dailyBonusDate;
  DateTime dailyCourseBonusDate;

  /// 储存的区域前进距离
  int mapStock;

  /// 修改玩家名称所需的点数 (仅日服使用)
  int renameCredit;
  int friendRegistSkip;
  int cmLastEmoneyCredit;
  int cmLastEmoneyBrand;
  dynamic dateTime;

  UserData({
    required this.accessCode,
    required this.userName,
    required this.friendCode,
    required this.isNetMember,
    required this.point,
    required this.totalPoint,
    required this.playerRating,
    required this.playerOldRating,
    required this.playerNewRating,
    required this.highestRating,
    required this.gradeRating,
    required this.musicRating,
    required this.gradeRank,
    required this.courseRank,
    required this.classRank,
    required this.nameplateId,
    required this.frameId,
    required this.iconId,
    required this.trophyId,
    required this.plateId,
    required this.titleId,
    required this.partnerId,
    required this.charaSlot,
    required this.charaLockSlot,
    required this.contentBit,
    required this.selectMapId,
    required this.playCount,
    required this.currentPlayCount,
    required this.playVsCount,
    required this.playSyncCount,
    required this.winCount,
    required this.helpCount,
    required this.comboCount,
    required this.totalDeluxscore,
    required this.totalBasicDeluxscore,
    required this.totalAdvancedDeluxscore,
    required this.totalExpertDeluxscore,
    required this.totalMasterDeluxscore,
    required this.totalReMasterDeluxscore,
    required this.totalSync,
    required this.totalBasicSync,
    required this.totalAdvancedSync,
    required this.totalExpertSync,
    required this.totalMasterSync,
    required this.totalReMasterSync,
    required this.totalAchievement,
    required this.totalBasicAchievement,
    required this.totalAdvancedAchievement,
    required this.totalExpertAchievement,
    required this.totalMasterAchievement,
    required this.totalReMasterAchievement,
    required this.eventWatchedDate,
    required this.lastGameId,
    required this.lastRomVersion,
    required this.lastDataVersion,
    required this.lastLoginDate,
    required this.lastPlayDate,
    required this.lastPairLoginDate,
    required this.lastTrialPlayDate,
    required this.lastPlayCredit,
    required this.lastPlayMode,
    required this.lastPlaceId,
    required this.lastPlaceName,
    required this.lastAllNetId,
    required this.lastRegionId,
    required this.lastRegionName,
    required this.lastClientId,
    required this.lastCountryCode,
    required this.lastSelectEMoney,
    required this.lastSelectTicket,
    required this.lastSelectCourse,
    required this.lastCountCourse,
    required this.firstGameId,
    required this.firstRomVersion,
    required this.firstDataVersion,
    required this.firstPlayDate,
    required this.compatibleCmVersion,
    required this.totalAwake,
    required this.dailyBonusDate,
    required this.dailyCourseBonusDate,
    required this.mapStock,
    required this.renameCredit,
    required this.friendRegistSkip,
    required this.cmLastEmoneyCredit,
    required this.cmLastEmoneyBrand,
    required this.dateTime,
  });

  factory UserData.fromJson(Map<String, dynamic> json) => UserData(
    accessCode: json["accessCode"],
    userName: json["userName"],
    friendCode: json["friendCode"],
    isNetMember: json["isNetMember"],
    point: json["point"],
    totalPoint: json["totalPoint"],
    playerRating: json["playerRating"],
    playerOldRating: json["playerOldRating"],
    playerNewRating: json["playerNewRating"],
    highestRating: json["highestRating"],
    gradeRating: json["gradeRating"],
    musicRating: json["musicRating"],
    gradeRank: json["gradeRank"],
    courseRank: json["courseRank"],
    classRank: json["classRank"],
    nameplateId: json["nameplateId"],
    frameId: json["frameId"],
    iconId: json["iconId"],
    trophyId: json["trophyId"],
    plateId: json["plateId"],
    titleId: json["titleId"],
    partnerId: json["partnerId"],
    charaSlot: List<int>.from(json["charaSlot"].map((x) => x)),
    charaLockSlot: List<int>.from(json["charaLockSlot"].map((x) => x)),
    contentBit: json["contentBit"],
    selectMapId: json["selectMapId"],
    playCount: json["playCount"],
    currentPlayCount: json["currentPlayCount"],
    playVsCount: json["playVsCount"],
    playSyncCount: json["playSyncCount"],
    winCount: json["winCount"],
    helpCount: json["helpCount"],
    comboCount: json["comboCount"],
    totalDeluxscore: json["totalDeluxscore"],
    totalBasicDeluxscore: json["totalBasicDeluxscore"],
    totalAdvancedDeluxscore: json["totalAdvancedDeluxscore"],
    totalExpertDeluxscore: json["totalExpertDeluxscore"],
    totalMasterDeluxscore: json["totalMasterDeluxscore"],
    totalReMasterDeluxscore: json["totalReMasterDeluxscore"],
    totalSync: json["totalSync"],
    totalBasicSync: json["totalBasicSync"],
    totalAdvancedSync: json["totalAdvancedSync"],
    totalExpertSync: json["totalExpertSync"],
    totalMasterSync: json["totalMasterSync"],
    totalReMasterSync: json["totalReMasterSync"],
    totalAchievement: json["totalAchievement"],
    totalBasicAchievement: json["totalBasicAchievement"],
    totalAdvancedAchievement: json["totalAdvancedAchievement"],
    totalExpertAchievement: json["totalExpertAchievement"],
    totalMasterAchievement: json["totalMasterAchievement"],
    totalReMasterAchievement: json["totalReMasterAchievement"],
    eventWatchedDate: DateTime.parse(json["eventWatchedDate"]),
    lastGameId: json["lastGameId"],
    lastRomVersion: json["lastRomVersion"],
    lastDataVersion: json["lastDataVersion"],
    lastLoginDate: DateTime.parse(json["lastLoginDate"]),
    lastPlayDate: DateTime.parse(json["lastPlayDate"]),
    lastPairLoginDate: DateTime.parse(json["lastPairLoginDate"]),
    lastTrialPlayDate: DateTime.parse(json["lastTrialPlayDate"]),
    lastPlayCredit: json["lastPlayCredit"],
    lastPlayMode: json["lastPlayMode"],
    lastPlaceId: json["lastPlaceId"],
    lastPlaceName: json["lastPlaceName"],
    lastAllNetId: json["lastAllNetId"],
    lastRegionId: json["lastRegionId"],
    lastRegionName: json["lastRegionName"],
    lastClientId: json["lastClientId"],
    lastCountryCode: json["lastCountryCode"],
    lastSelectEMoney: json["lastSelectEMoney"],
    lastSelectTicket: json["lastSelectTicket"],
    lastSelectCourse: json["lastSelectCourse"],
    lastCountCourse: json["lastCountCourse"],
    firstGameId: json["firstGameId"],
    firstRomVersion: json["firstRomVersion"],
    firstDataVersion: json["firstDataVersion"],
    firstPlayDate: DateTime.parse(json["firstPlayDate"]),
    compatibleCmVersion: json["compatibleCmVersion"],
    totalAwake: json["totalAwake"],
    dailyBonusDate: DateTime.parse(json["dailyBonusDate"]),
    dailyCourseBonusDate: DateTime.parse(json["dailyCourseBonusDate"]),
    mapStock: json["mapStock"],
    renameCredit: json["renameCredit"],
    friendRegistSkip: json["friendRegistSkip"],
    cmLastEmoneyCredit: json["cmLastEmoneyCredit"],
    cmLastEmoneyBrand: json["cmLastEmoneyBrand"],
    dateTime: json["dateTime"],
  );

  Map<String, dynamic> toJson() => {
    "accessCode": accessCode,
    "userName": userName,
    "friendCode": friendCode,
    "isNetMember": isNetMember,
    "point": point,
    "totalPoint": totalPoint,
    "playerRating": playerRating,
    "playerOldRating": playerOldRating,
    "playerNewRating": playerNewRating,
    "highestRating": highestRating,
    "gradeRating": gradeRating,
    "musicRating": musicRating,
    "gradeRank": gradeRank,
    "courseRank": courseRank,
    "classRank": classRank,
    "nameplateId": nameplateId,
    "frameId": frameId,
    "iconId": iconId,
    "trophyId": trophyId,
    "plateId": plateId,
    "titleId": titleId,
    "partnerId": partnerId,
    "charaSlot": List<dynamic>.from(charaSlot.map((x) => x)),
    "charaLockSlot": List<dynamic>.from(charaLockSlot.map((x) => x)),
    "contentBit": contentBit,
    "selectMapId": selectMapId,
    "playCount": playCount,
    "currentPlayCount": currentPlayCount,
    "playVsCount": playVsCount,
    "playSyncCount": playSyncCount,
    "winCount": winCount,
    "helpCount": helpCount,
    "comboCount": comboCount,
    "totalDeluxscore": totalDeluxscore,
    "totalBasicDeluxscore": totalBasicDeluxscore,
    "totalAdvancedDeluxscore": totalAdvancedDeluxscore,
    "totalExpertDeluxscore": totalExpertDeluxscore,
    "totalMasterDeluxscore": totalMasterDeluxscore,
    "totalReMasterDeluxscore": totalReMasterDeluxscore,
    "totalSync": totalSync,
    "totalBasicSync": totalBasicSync,
    "totalAdvancedSync": totalAdvancedSync,
    "totalExpertSync": totalExpertSync,
    "totalMasterSync": totalMasterSync,
    "totalReMasterSync": totalReMasterSync,
    "totalAchievement": totalAchievement,
    "totalBasicAchievement": totalBasicAchievement,
    "totalAdvancedAchievement": totalAdvancedAchievement,
    "totalExpertAchievement": totalExpertAchievement,
    "totalMasterAchievement": totalMasterAchievement,
    "totalReMasterAchievement": totalReMasterAchievement,
    "eventWatchedDate": eventWatchedDate.toIso8601String(),
    "lastGameId": lastGameId,
    "lastRomVersion": lastRomVersion,
    "lastDataVersion": lastDataVersion,
    "lastLoginDate": lastLoginDate.toIso8601String(),
    "lastPlayDate": lastPlayDate.toIso8601String(),
    "lastPairLoginDate": lastPairLoginDate.toIso8601String(),
    "lastTrialPlayDate": lastTrialPlayDate.toIso8601String(),
    "lastPlayCredit": lastPlayCredit,
    "lastPlayMode": lastPlayMode,
    "lastPlaceId": lastPlaceId,
    "lastPlaceName": lastPlaceName,
    "lastAllNetId": lastAllNetId,
    "lastRegionId": lastRegionId,
    "lastRegionName": lastRegionName,
    "lastClientId": lastClientId,
    "lastCountryCode": lastCountryCode,
    "lastSelectEMoney": lastSelectEMoney,
    "lastSelectTicket": lastSelectTicket,
    "lastSelectCourse": lastSelectCourse,
    "lastCountCourse": lastCountCourse,
    "firstGameId": firstGameId,
    "firstRomVersion": firstRomVersion,
    "firstDataVersion": firstDataVersion,
    "firstPlayDate": firstPlayDate.toIso8601String(),
    "compatibleCmVersion": compatibleCmVersion,
    "totalAwake": totalAwake,
    "dailyBonusDate": dailyBonusDate.toIso8601String(),
    "dailyCourseBonusDate": dailyCourseBonusDate.toIso8601String(),
    "mapStock": mapStock,
    "renameCredit": renameCredit,
    "friendRegistSkip": friendRegistSkip,
    "cmLastEmoneyCredit": cmLastEmoneyCredit,
    "cmLastEmoneyBrand": cmLastEmoneyBrand,
    "dateTime": dateTime,
  };
}
