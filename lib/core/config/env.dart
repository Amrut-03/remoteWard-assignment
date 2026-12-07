/// Build-time configuration, passed with `--dart-define`.
abstract final class Env {
  /// The Web OAuth client id from the Firebase project. On Android, google_sign_in
  /// picks it up from google-services.json (`default_web_client_id`) on its own;
  /// set this only to override that or to build without the gradle plugin.
  static const googleServerClientId = String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID');

  /// Seconds the thank-you screen waits before going back to a fresh form.
  static const thankYouRedirectSeconds = int.fromEnvironment('THANK_YOU_SECONDS', defaultValue: 6);
}
