class Session {
  static Map<String, String>? loggedInUser;

  static void login(Map<String, dynamic> user) {
    loggedInUser = user.map((key, value) => MapEntry(key, value.toString()));
  }

  static void logout() {
    loggedInUser = null;
  }

  static bool get isLoggedIn => loggedInUser != null;
}
