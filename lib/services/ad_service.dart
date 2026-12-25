import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Identifiants de TEST fournis par Google (aucun identifiant réel).
/// https://developers.google.com/admob/flutter/test-ads
abstract final class AdIds {
  static String get banner => Platform.isAndroid
      ? 'ca-app-pub-3940256099942544/9214589741'
      : 'ca-app-pub-3940256099942544/2435281174';

  static String get interstitial => Platform.isAndroid
      ? 'ca-app-pub-3940256099942544/1033173712'
      : 'ca-app-pub-3940256099942544/4411468910';
}

/// Publicités Google Mobile Ads : la bannière est dans `BannerAdWidget`,
/// l'interstitielle est préchargée ici. Elle s'affiche après une
/// réservation, au retour de la fiche d'un événement (voir
/// [eventDetailsClosed], sans paiement) et depuis les Paramètres.
class AdService {
  /// Interstitielle automatique : une fermeture de fiche d'événement sur
  /// [eventViewsPerAd], au plus une fois toutes les [minAutoInterval].
  static const eventViewsPerAd = 3;
  static const minAutoInterval = Duration(minutes: 2);

  InterstitialAd? _interstitial;
  bool _loading = false;
  int _failedLoads = 0;
  int _eventViews = 0;
  DateTime? _lastShownAt;

  Future<void> init() async {
    await MobileAds.instance.initialize();
    preloadInterstitial();
  }

  void preloadInterstitial() {
    if (_interstitial != null || _loading) return;
    _loading = true;
    InterstitialAd.load(
      adUnitId: AdIds.interstitial,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitial = ad;
          _loading = false;
          _failedLoads = 0;
        },
        onAdFailedToLoad: (error) {
          debugPrint('Interstitielle non chargée : ${error.message}');
          _loading = false;
          _failedLoads++;
          if (_failedLoads < 3) {
            Timer(Duration(seconds: 10 * _failedLoads), preloadInterstitial);
          }
        },
      ),
    );
  }

  /// Affiche l'interstitielle si elle est prête, puis appelle [onClosed]
  /// (immédiatement si aucune publicité n'est disponible). Renvoie `true`
  /// si la publicité a été affichée.
  Future<bool> showInterstitial({required VoidCallback onClosed}) async {
    final ad = _interstitial;
    if (ad == null) {
      // Pas encore chargée, ou préchargement arrêté après 3 échecs : on
      // relance un cycle complet de chargement.
      _failedLoads = 0;
      preloadInterstitial();
      onClosed();
      return false;
    }
    _interstitial = null;
    _lastShownAt = DateTime.now();
    ad.fullScreenContentCallback = FullScreenContentCallback<InterstitialAd>(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        onClosed();
        preloadInterstitial();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        onClosed();
        preloadInterstitial();
      },
    );
    await ad.show();
    return true;
  }

  /// Fiche d'un événement refermée (retour à la liste) : point de transition
  /// naturel pour une interstitielle, indépendant de tout paiement.
  void eventDetailsClosed() {
    _eventViews++;
    final due = shouldShowAutomatic(
      views: _eventViews,
      lastShownAt: _lastShownAt,
      now: DateTime.now(),
    );
    if (!due) return;
    if (_interstitial == null) {
      // Pas encore prête : elle s'affichera à une prochaine fermeture.
      preloadInterstitial();
      return;
    }
    _eventViews = 0;
    unawaited(showInterstitial(onClosed: () {}));
  }

  /// Règle de fréquence de l'interstitielle automatique : assez de
  /// consultations, et aucune interstitielle (réservation, Paramètres ou
  /// automatique) depuis [minAutoInterval].
  static bool shouldShowAutomatic({
    required int views,
    required DateTime? lastShownAt,
    required DateTime now,
  }) =>
      views >= eventViewsPerAd &&
      (lastShownAt == null || now.difference(lastShownAt) >= minAutoInterval);
}
