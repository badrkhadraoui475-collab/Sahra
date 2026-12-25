import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/routing/app_router.dart';
import '../../core/routing/routes.dart';
import '../../core/routing/shell_controller.dart';
import '../../core/utils/snackbars.dart';
import '../../core/widgets/offline_banner.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/assistant_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/connectivity_provider.dart';
import '../../providers/events_provider.dart';
import '../../services/notification_service.dart';
import 'app_drawer.dart';

/// Coquille principale : BottomNavigationBar + Drawer.
///
/// Navigation imbriquée : chaque onglet possède son propre `Navigator`
/// (conservé dans un IndexedStack) ; on peut ouvrir un événement puis son
/// artiste dans l'onglet Explorer sans perdre la pile des autres onglets.
///
/// Retour Android : il ferme le Drawer, puis la page ouverte dans l'onglet,
/// puis ramène à Explorer. À la racine d'Explorer, le système le gère seul
/// et ferme l'application (avec l'aperçu du retour prédictif, Android 14+).
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _navigatorKeys = [
    for (final _ in HomeTab.values) GlobalKey<NavigatorState>(),
  ];
  late final ShellController _shell;
  late final ConnectivityProvider _connectivity;
  late final NotificationService _notifications;
  late final AuthProvider _auth;
  bool _wasOnline = true;
  bool _drawerOpen = false;
  bool _wasSignedIn = false;
  bool _signedOut = false;

  /// Rien à fermer dans la coquille (racine d'Explorer, Drawer fermé) : le
  /// retour est laissé au système (PopScope.canPop), qui ferme l'application
  /// avec son animation ; sinon la coquille le gère. Notifier à part : seul
  /// le PopScope est reconstruit, pas les pages des onglets.
  final _systemHandlesBack = ValueNotifier<bool>(true);

  @override
  void initState() {
    super.initState();
    _shell = context.read<ShellController>()
      ..attach(_scaffoldKey, _navigatorKeys)
      ..addListener(_onTabChanged);
    _connectivity = context.read<ConnectivityProvider>()
      ..addListener(_onConnectivityChanged);
    _wasOnline = _connectivity.isOnline;
    _auth = context.read<AuthProvider>()..addListener(_onSessionChanged);
    _wasSignedIn = _auth.status == AuthStatus.signedIn;
    _updateBackHandling();
    _notifications = context.read<NotificationService>();
    // Un appui sur une notification reçu avant l'affichage de la coquille
    // (application fermée) est rejoué maintenant.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _notifications.markShellReady(),
    );
  }

  void _onTabChanged() {
    setState(() {});
    _updateBackHandling();
  }

  /// Retour du réseau : on resynchronise le catalogue, et le compte si son
  /// initialisation avait échoué hors ligne (profil, jeton FCM).
  void _onConnectivityChanged() {
    final online = _connectivity.isOnline;
    if (online && !_wasOnline) {
      context.read<EventsProvider>().refresh();
      _auth.retryBootstrap();
    }
    _wasOnline = online;
  }

  /// Fin de session, demandée depuis le menu ou imposée par Firebase (compte
  /// désactivé, mot de passe changé sur un autre appareil) : retour à
  /// l'écran de connexion, par ce seul chemin. Seul le passage « connecté →
  /// déconnecté » compte : juste après la connexion, l'état peut arriver
  /// après l'ouverture de la coquille.
  void _onSessionChanged() {
    if (_auth.status == AuthStatus.signedIn) _wasSignedIn = true;
    if (!mounted ||
        !_wasSignedIn ||
        _signedOut ||
        _auth.status != AuthStatus.signedOut) {
      return;
    }
    _signedOut = true;
    context.read<AssistantProvider>().reset();
    if (!_auth.signedOutByUser) {
      showAppSnackBar(
        context,
        AppLocalizations.of(context).errorUnauthorized,
        kind: SnackKind.error,
      );
    }
    Navigator.of(
      context,
      rootNavigator: true,
    ).pushNamedAndRemoveUntil(Routes.login, (_) => false);
  }

  void _onDrawerChanged(bool open) {
    _drawerOpen = open;
    _updateBackHandling();
  }

  void _updateBackHandling() {
    if (!mounted) return;
    _systemHandlesBack.value =
        !_drawerOpen &&
        _shell.tab == HomeTab.explore &&
        !(_navigatorKeys[HomeTab.explore.index].currentState?.canPop() ??
            false);
  }

  void _onTap(int index) {
    final tab = HomeTab.values[index];
    // Second appui sur l'onglet actif : retour à sa racine.
    _shell.selectTab(tab, popToRoot: tab == _shell.tab);
  }

  Future<void> _handleBack() async {
    // 1. Drawer ouvert : le PopScope (canPop: false) empêche la route de le
    // fermer d'elle-même, on le ferme ici.
    final scaffold = _scaffoldKey.currentState;
    if (scaffold != null && scaffold.isDrawerOpen) {
      scaffold.closeDrawer();
      return;
    }
    // 2. Page ouverte dans l'onglet (maybePop respecte ses PopScope).
    final navigator = _navigatorKeys[_shell.tab.index].currentState;
    if (navigator != null && await navigator.maybePop()) return;
    if (!mounted) return;
    // 3. Retour à Explorer, puis sortie de l'application.
    if (_shell.tab != HomeTab.explore) {
      _shell.selectTab(HomeTab.explore);
    } else {
      await SystemNavigator.pop();
    }
  }

  @override
  void dispose() {
    _shell
      ..removeListener(_onTabChanged)
      ..detach(_scaffoldKey);
    _connectivity.removeListener(_onConnectivityChanged);
    _auth.removeListener(_onSessionChanged);
    _systemHandlesBack.dispose();
    _notifications.markShellGone();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tab = _shell.tab;
    return ValueListenableBuilder<bool>(
      valueListenable: _systemHandlesBack,
      builder: (context, systemHandlesBack, child) => PopScope(
        canPop: systemHandlesBack,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) unawaited(_handleBack());
        },
        child: child!,
      ),
      child: Scaffold(
        key: _scaffoldKey,
        drawer: const AppDrawer(),
        onDrawerChanged: _onDrawerChanged,
        body: IndexedStack(
          index: tab.index,
          children: [
            for (final item in HomeTab.values)
              _TabNavigator(
                navigatorKey: _navigatorKeys[item.index],
                tab: item,
                onHistoryChanged: _updateBackHandling,
              ),
          ],
        ),
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const OfflineBanner(),
            BottomNavigationBar(
              currentIndex: tab.index,
              onTap: _onTap,
              items: [
                BottomNavigationBarItem(
                  icon: const Icon(Icons.explore_outlined),
                  activeIcon: const Icon(Icons.explore_rounded),
                  label: l10n.navExplore,
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.confirmation_number_outlined),
                  activeIcon: const Icon(Icons.confirmation_number_rounded),
                  label: l10n.navTickets,
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.auto_awesome_outlined),
                  activeIcon: const Icon(Icons.auto_awesome_rounded),
                  label: l10n.navAssistant,
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.person_outline_rounded),
                  activeIcon: const Icon(Icons.person_rounded),
                  label: l10n.navProfile,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Navigateur imbriqué d'un onglet, avec son propre HeroController pour que
/// les animations Hero fonctionnent à l'intérieur de l'onglet.
class _TabNavigator extends StatefulWidget {
  const _TabNavigator({
    required this.navigatorKey,
    required this.tab,
    required this.onHistoryChanged,
  });

  final GlobalKey<NavigatorState> navigatorKey;
  final HomeTab tab;
  final VoidCallback onHistoryChanged;

  @override
  State<_TabNavigator> createState() => _TabNavigatorState();
}

class _TabNavigatorState extends State<_TabNavigator> {
  final _heroController = MaterialApp.createMaterialHeroController();

  @override
  void dispose() {
    _heroController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return HeroControllerScope(
      controller: _heroController,
      // Les NavigationNotification de l'onglet s'arrêtent ici : revenu à sa
      // racine, il annoncerait « rien à dépiler » et Android 13+ fermerait
      // l'application au lieu de revenir à Explorer. Seule la coquille
      // (PopScope de MainShell) indique au système qui gère le retour.
      child: NotificationListener<NavigationNotification>(
        onNotification: (_) {
          widget.onHistoryChanged();
          return true;
        },
        child: Navigator(
          key: widget.navigatorKey,
          initialRoute: Routes.tabRoot,
          onGenerateRoute: (settings) =>
              AppRouter.tabRoute(widget.tab, settings),
        ),
      ),
    );
  }
}
