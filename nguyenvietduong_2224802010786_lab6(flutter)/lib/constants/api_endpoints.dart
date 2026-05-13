import 'package:flutter/foundation.dart';

class ApiEndpoints {
  static String get apiUri {
    if (kIsWeb) {
      return "https://localhost:7253";
    }
    return "https://localhost:7253";
  }

  static String get login => "$apiUri/api/Account/login";

  static String get register => "$apiUri/api/Account/register";

  static String get adminUsersCrud => "$apiUri/api/Admin/users";

  static String get adminRolesCrud => "$apiUri/api/Admin/roles";

  static String get adminChangeUserRole => "$apiUri/api/Admin/change-user-role";

  static String get adminInfoGetAndUpdate => "$apiUri/api/Admin/admin-info";

  static String get adminChangePassword =>
      "$apiUri/api/Admin/change-admin-password";

  static String get userInfoReadUpdate => "$apiUri/api/User/user-info";

  static String get userDeleteProfile => "$apiUri/api/User/delete-user";

  static String get userChangePassword => "$apiUri/api/User/change-password";
}
