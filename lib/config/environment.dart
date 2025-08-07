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
}