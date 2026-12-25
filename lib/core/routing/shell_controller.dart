import 'package:flutter/material.dart';

enum HomeTab { explore, tickets, assistant, profile }

/// Pilote la coquille principale (BottomNavigationBar + Drawer) depuis
/// n'importe quel écran, y compris ceux poussés sur le navigateur racine
/// (ex. : « Voir mes billets » après une réservation).
class ShellController extends ChangeNotifier {
  GlobalKey<ScaffoldState>? _scaffoldKey;
  List<GlobalKey<NavigatorState>> _navigatorKeys = const [];
  HomeTab _tab = HomeTab.explore;

  HomeTab get tab => _tab;

  void attach(
    GlobalKey<ScaffoldState> scaffoldKey,
    List<GlobalKey<NavigatorState>> navigatorKeys,
  ) {
    _scaffoldKey = scaffoldKey;
    _navigatorKeys = navigatorKeys;
  }

  void detach(GlobalKey<ScaffoldState> scaffoldKey) {
    if (_scaffoldKey != scaffoldKey) return;
    _scaffoldKey = null;
    _navigatorKeys = const [];
    _tab = HomeTab.explore;
  }

  /// Navigateur imbriqué de l'onglet [tab].
  NavigatorState? navigatorOf(HomeTab tab) => _navigatorKeys.length > tab.index
      ? _navigatorKeys[tab.index].currentState
      : null;

  NavigatorState? get currentNavigator => navigatorOf(_tab);

  void selectTab(HomeTab tab, {bool popToRoot = false}) {
    if (popToRoot) {
      navigatorOf(tab)?.popUntil((route) => route.isFirst);
    }
    if (tab == _tab) return;
    _tab = tab;
    notifyListeners();
  }

  void openDrawer() => _scaffoldKey?.currentState?.openDrawer();

  void closeDrawer() => _scaffoldKey?.currentState?.closeDrawer();
}
