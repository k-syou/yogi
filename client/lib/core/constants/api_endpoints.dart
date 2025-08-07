class ApiEndpoints {
  // Base
  static const String baseUrl = 'https://www.yo9i.store';

  // Version
  static const String version = 'v1';

  // Path
  static const String path = '$baseUrl/api/$version';

  // User
  static const String userSignup = '/user/signup';
  static const String userLogin = '/user/login';
  static const String userLogout = '/user/logout';
  static const String userDelete = '/user/delete';
  static const String userVerify = '/user/verify';
  // static const String authRefresh = '$path/auth/refresh';

  // Search
  static const String search = '/search';

  // Item
  static const String itemList = '/item/list';
  static const String itemListLatest = '/item/list/latest';
  static const String itemDetail = '/item/detail/{itemId}';
  static const String itemSearch = '/search/full';
  static const String reportItemList = '/item/my';
  static const String reportItem = '/item/report';
  static const String reportItemUpdate = '/item/report/update/{itemId}';
  static const String reportItemDelete = '/item/report/delete/{itemId}';

  static const String itemPickup = '/item/my/pickup/claim/{itemId}';
  static const String itemPickupCancel = '/item/my/pickup/cancel/{itemId}';
  static const String itemPickupFailure = '/item/my/pickup/failure';
  static const String itemPickupComplete = '/item/my/pickup/complete/{itemId}';

  // robot
  static const String robotLocation = '/robot/location';

  // category
  static const String colors = '/colors';
  static const String categories = '/categories/tree';
  static const String recommendKeywords = '/recommend-search';
}
