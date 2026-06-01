// ── Constantes globales de l'application ──

class AppConstants {
  // 👉  cette IP  (visible dans le terminal Flask)
  //static const String baseUrl = 'http://10.106.104.231:5000';
  //static const String baseUrl = 'http://192.168.0.139:5000';
  static const String baseUrl = 'http://10.14.75.231:5000';
  // Clé de stockage du token JWT
  static const String tokenKey = 'jwt_token';

  // Catégories disponibles
  static const List<String> categories = [
    'Alimentation',
    'Transport',
    'Santé',
    'Loisirs',
    'Logement',
    'Vêtements',
    'Éducation',
    'Divers',
  ];

  // Emoji par catégorie
  static const Map<String, String> categoryEmoji = {
    'Alimentation': '🛒',
    'Transport': '🚗',
    'Santé': '🏥',
    'Loisirs': '🎮',
    'Logement': '🏠',
    'Vêtements': '👗',
    'Éducation': '📚',
    'Divers': '📦',
  };
}
