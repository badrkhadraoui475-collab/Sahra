/// Noms des routes de l'application (routes nommées).
abstract final class Routes {
  static const splash = '/';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const home = '/home';

  static const eventDetails = '/event';
  static const artist = '/event/artist';
  static const booking = '/booking';
  static const checkout = '/booking/checkout';
  static const konnectPayment = '/booking/checkout/konnect';
  static const bookingConfirmation = '/booking/confirmation';

  static const ticketDetails = '/ticket';
  static const notifications = '/notifications';
  static const favorites = '/favorites';
  static const transactions = '/transactions';
  static const settings = '/settings';
  static const editProfile = '/profile/edit';

  static const admin = '/admin';
  static const eventForm = '/admin/event';

  /// Route initiale de chaque navigateur imbriqué (un par onglet).
  static const tabRoot = '/';
}
