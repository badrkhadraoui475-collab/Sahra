import 'package:flutter/material.dart';

import '../../screens/admin/admin_events_screen.dart';
import '../../screens/admin/event_form_screen.dart';
import '../../screens/assistant/assistant_screen.dart';
import '../../screens/auth/forgot_password_screen.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/register_screen.dart';
import '../../screens/booking/booking_confirmation_screen.dart';
import '../../screens/booking/booking_screen.dart';
import '../../screens/booking/checkout_screen.dart';
import '../../screens/booking/konnect_payment_screen.dart';
import '../../screens/event/artist_screen.dart';
import '../../screens/event/event_details_screen.dart';
import '../../screens/explore/explore_screen.dart';
import '../../screens/favorites/favorites_screen.dart';
import '../../screens/notifications/notifications_screen.dart';
import '../../screens/onboarding/onboarding_screen.dart';
import '../../screens/payments/transactions_screen.dart';
import '../../screens/profile/edit_profile_screen.dart';
import '../../screens/profile/profile_screen.dart';
import '../../screens/settings/settings_screen.dart';
import '../../screens/shell/main_shell.dart';
import '../../screens/splash/splash_screen.dart';
import '../../screens/tickets/my_tickets_screen.dart';
import '../../screens/tickets/ticket_details_screen.dart';
import '../../screens/unknown_route_screen.dart';
import 'route_args.dart';
import 'routes.dart';
import 'shell_controller.dart';

/// Table des routes nommées. Les arguments sont des objets typés
/// (`route_args.dart`) ; une route appelée sans les bons arguments mène à
/// un écran d'erreur plutôt qu'à un plantage.
///
/// Les routes produites sont des `Route<dynamic>` : appeler `pushNamed` sans
/// argument de type et tester le résultat (`returned == true`) ; un
/// `pushNamed<bool>` lèverait une TypeError.
abstract final class AppRouter {
  static const _fadeRoutes = {
    Routes.splash,
    Routes.onboarding,
    Routes.login,
    Routes.home,
  };

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final args = settings.arguments;
    final Widget page = switch (settings.name) {
      Routes.splash => const SplashScreen(),
      Routes.onboarding => const OnboardingScreen(),
      Routes.login => const LoginScreen(),
      Routes.register => const RegisterScreen(),
      Routes.forgotPassword => ForgotPasswordScreen(
        initialEmail: args is String ? args : null,
      ),
      Routes.home => const MainShell(),
      Routes.eventDetails when args is EventDetailsArgs => EventDetailsScreen(
        args: args,
      ),
      Routes.artist when args is ArtistArgs => ArtistScreen(args: args),
      Routes.booking when args is BookingArgs => BookingScreen(args: args),
      Routes.checkout when args is CheckoutArgs => CheckoutScreen(args: args),
      Routes.konnectPayment when args is KonnectPaymentArgs =>
        KonnectPaymentScreen(args: args),
      Routes.bookingConfirmation when args is BookingConfirmationArgs =>
        BookingConfirmationScreen(args: args),
      Routes.ticketDetails when args is TicketDetailsArgs =>
        TicketDetailsScreen(args: args),
      Routes.notifications => const NotificationsScreen(),
      Routes.favorites => const FavoritesScreen(),
      Routes.transactions => const TransactionsScreen(),
      Routes.settings => const SettingsScreen(),
      Routes.editProfile => const EditProfileScreen(),
      Routes.admin => const AdminEventsScreen(),
      Routes.eventForm => EventFormScreen(
        args: args is EventFormArgs ? args : const EventFormArgs(),
      ),
      _ => UnknownRouteScreen(name: settings.name),
    };

    if (_fadeRoutes.contains(settings.name)) {
      return PageRouteBuilder<dynamic>(
        settings: settings,
        transitionDuration: const Duration(milliseconds: 450),
        pageBuilder: (_, _, _) => page,
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      );
    }
    return MaterialPageRoute<dynamic>(settings: settings, builder: (_) => page);
  }

  /// Routes des navigateurs imbriqués : la racine dépend de l'onglet, les
  /// autres routes sont communes (détail, artiste, billet, profil…).
  static Route<dynamic> tabRoute(HomeTab tab, RouteSettings settings) {
    if (settings.name == Routes.tabRoot) {
      final Widget root = switch (tab) {
        HomeTab.explore => const ExploreScreen(),
        HomeTab.tickets => const MyTicketsScreen(),
        HomeTab.assistant => const AssistantScreen(),
        HomeTab.profile => const ProfileScreen(),
      };
      return MaterialPageRoute<dynamic>(
        settings: settings,
        builder: (_) => root,
      );
    }
    return onGenerateRoute(settings);
  }
}
