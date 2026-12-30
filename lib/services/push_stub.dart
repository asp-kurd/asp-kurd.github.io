/// ل Android/iOS (ئەپا ئاسایی) Web Push نینە.
bool get pushSupported => false;
String get pushPermission => 'unsupported';
Future<Map<String, dynamic>?> subscribePush(String vapidPublicKey) async => null;
Future<Map<String, dynamic>?> refreshPush(String vapidPublicKey) async => null;
void listenPush(void Function() onPush) {}
String get platformKind => 'other';
bool get isStandalone => true;
bool get canPromptInstall => false;
Future<bool> promptInstall() async => false;
void prepareHomeScreenHandoff(String code) {}
void prepareNewHome() {}


bool get isAdminPage => false;

void prepareAdminHomeScreen() {}

void openUrl(String url) {}
Future<String> loadLockedBook(String url, String key, String name, void Function(int) on) async => 'net';
void saveLockedBook() {}
void downloadFile(String url, String name) {}
bool get canScan => false;
Future<String> scanBook(Map<String, String> labels) async => 'manual';
void carryToHomeScreen(String k) {}
void openExternal(String url) {}
bool get oauthOverlay => false;
bool get barsVisible => false;
bool get inAppBrowser => false;
bool get iosNonSafari => false;
Future<void> copyText(String t) async {}
Future<bool> openShareSheet() async => false;
String get browserLang => '';
void onBackOnline(void Function() cb) {}
