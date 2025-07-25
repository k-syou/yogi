class ApiEndpoints {
  // Base
  static const String baseUrl = 'https://api.example.com';

  // Version
  static const String version = 'v1';

  // Path
  static const String path = '$baseUrl/api/$version';

  // User
  static const String userSignup = '$path/user/signup';
  static const String userLogin = '$path/user/login';
  static const String userLogout = '$path/user/logout';
  static const String userDelete = '$path/user/delete';
  static const String userVerify = '$path/user/verify';
  // static const String authRefresh = '$path/auth/refresh';

  // Search
  static const String search = '$path/search';

  // Item
  static const String itemList = '$path/item/list';
  static const String itemDetail = '$path/item/detail/{item_id}';
  static const String itemSearch = '$path/item/search';
  static const String reportItemList = '$path/item/my';
  static const String reportItem = '$path/item/report';
  static const String reportItemUpdate = '$path/item/report/update/{item_id}';
  static const String reportItemDelete = '$path/item/report/delete/{item_id}';

  static const String itemPickup = '$path/item/pickup/{item_id}';
  static const String itemPickupCancel = '$path/item/pickup/cancel/{item_id}';
  static const String itemPickupFailure = '$path/item/pickup/failure';
  static const String itemPickupConfirm = '$path/item/pickup/confirm';

  // robot
  static const String robotLocation = '$path/robot/location';
}
