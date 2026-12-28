abstract final class AppConfig {
  static const useFirebase = bool.fromEnvironment('USE_FIREBASE', defaultValue: false);
  static const rentalId = 'elvano_station';
}
