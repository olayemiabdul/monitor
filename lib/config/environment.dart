enum Environment { dev, staging, production }

class EnvironmentConfig {
  static Environment _current = Environment.dev;

  static Environment get current => _current;

  static void setEnvironment(Environment env) => _current = env;

  static String get baseUrl {
    switch (_current) {
      case Environment.dev:
        return 'https://dev-api.gasplant.com';
      case Environment.staging:
        return 'https://staging-api.gasplant.com';
      case Environment.production:
        return 'https://api.gasplant.com';
    }
  }

  static String get mqttBroker {
    switch (_current) {
      case Environment.dev:
        return 'dev-mqtt.gasplant.com';
      case Environment.staging:
        return 'staging-mqtt.gasplant.com';
      case Environment.production:
        return 'mqtt.gasplant.com';
    }
  }

  // Azure AD Application (client) ID
  static const String aadClientId = '7372fca1-0f72-4b28-a751-f0fc9d69f880';

  // Azure AD Tenant ID
  static const String aadTenantId = '94bd28a7-0d59-4d64-a534-8014f94734b0';
  
  // The authority for your tenant.
  static String get aadAuthority {
    return 'https://login.microsoftonline.com/$aadTenantId';
  }

  // Android-specific redirect URI. This is a common format for public clients.
  // The first part is 'msal', followed by the client ID and a custom path.
 // Android-specific redirect URI to match Azure AD configuration
static String get aadAndroidRedirectUri {
  return 'msauth://com.gasplant.monitor.monitor/M61nf%2BaC69kCXmFY1ejcX83rDNc%3D';
}
  
  // iOS-specific redirect URI.
  // The format is msauth.<BUNDLE_ID>://auth
  // For the `msal_auth` package, a common practice is to use a URL scheme.
  // This value will depend on your app's bundle ID.
  static String get aadIosRedirectUri {
    return 'msal$aadClientId://auth'; // This is a common pattern for the URL scheme
  }

//   final class Environment {
//   Environment._();

//   static const aadClientId = String.fromEnvironment('AAD_CLIENT_ID');
//   static const aadDebugAndroidRedirectUri =
//       String.fromEnvironment('AAD_DEBUG_ANDROID_REDIRECT_URI');
//   static const aadReleaseAndroidRedirectUri =
//       String.fromEnvironment('AAD_RELEASE_ANDROID_REDIRECT_URI');
//   static const aadIosAuthority = String.fromEnvironment('AAD_APPLE_AUTHORITY');
// }
}