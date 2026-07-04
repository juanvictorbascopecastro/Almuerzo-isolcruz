class Env {
  static Future<void> init() async {
    // await dotenv.load(fileName: '.env'); // Deshabilitado por ahora
  }

  static String get collectionBase =>
      'isolcruz'; // dotenv.env['COLLECTION_BASE'] ?? 'isolcruz';

  static String get rootDocument => 'almuerzos';

  // URL de la Cloud Function (reemplaza 'tu-proyecto' con el ID real de tu proyecto Firebase)
  static String get enableUserAccessUrl =>
      'https://us-central1-my-apps-5d107.cloudfunctions.net/enableUserAccess';
}
