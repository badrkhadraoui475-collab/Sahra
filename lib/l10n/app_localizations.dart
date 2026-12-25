import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @appName.
  ///
  /// In fr, this message translates to:
  /// **'Sahra'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In fr, this message translates to:
  /// **'Vos soirées, vos billets'**
  String get appTagline;

  /// No description provided for @commonRetry.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get commonRetry;

  /// No description provided for @commonCancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get commonCancel;

  /// No description provided for @commonConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer'**
  String get commonConfirm;

  /// No description provided for @commonSave.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get commonSave;

  /// No description provided for @commonClose.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get commonClose;

  /// No description provided for @commonDelete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get commonDelete;

  /// No description provided for @commonEdit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get commonEdit;

  /// No description provided for @commonContinue.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get commonContinue;

  /// No description provided for @commonSeeAll.
  ///
  /// In fr, this message translates to:
  /// **'Tout voir'**
  String get commonSeeAll;

  /// No description provided for @commonUndo.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get commonUndo;

  /// No description provided for @commonLoading.
  ///
  /// In fr, this message translates to:
  /// **'Chargement…'**
  String get commonLoading;

  /// No description provided for @commonOr.
  ///
  /// In fr, this message translates to:
  /// **'ou'**
  String get commonOr;

  /// No description provided for @commonBack.
  ///
  /// In fr, this message translates to:
  /// **'Retour'**
  String get commonBack;

  /// No description provided for @offlineBanner.
  ///
  /// In fr, this message translates to:
  /// **'Hors ligne : billets et favoris disponibles'**
  String get offlineBanner;

  /// No description provided for @errorGeneric.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue. Réessayez dans un instant.'**
  String get errorGeneric;

  /// No description provided for @errorNetwork.
  ///
  /// In fr, this message translates to:
  /// **'Connexion impossible. Vérifiez votre réseau puis réessayez.'**
  String get errorNetwork;

  /// No description provided for @errorTimeout.
  ///
  /// In fr, this message translates to:
  /// **'Le serveur met trop de temps à répondre. Réessayez.'**
  String get errorTimeout;

  /// No description provided for @errorServer.
  ///
  /// In fr, this message translates to:
  /// **'Le serveur a rencontré un problème. Réessayez plus tard.'**
  String get errorServer;

  /// No description provided for @errorUnauthorized.
  ///
  /// In fr, this message translates to:
  /// **'Votre session a expiré. Reconnectez-vous.'**
  String get errorUnauthorized;

  /// No description provided for @errorNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Élément introuvable.'**
  String get errorNotFound;

  /// No description provided for @errorLoadEvents.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger les événements.'**
  String get errorLoadEvents;

  /// No description provided for @errorPaymentService.
  ///
  /// In fr, this message translates to:
  /// **'Service de paiement injoignable. Vérifiez que les Cloud Functions sont déployées.'**
  String get errorPaymentService;

  /// No description provided for @errorNotificationService.
  ///
  /// In fr, this message translates to:
  /// **'Service de notifications injoignable. Vérifiez que les Cloud Functions sont déployées.'**
  String get errorNotificationService;

  /// No description provided for @errorForbidden.
  ///
  /// In fr, this message translates to:
  /// **'Cette action n\'est pas autorisée pour ce compte.'**
  String get errorForbidden;

  /// No description provided for @authErrorInvalidCredentials.
  ///
  /// In fr, this message translates to:
  /// **'E-mail ou mot de passe incorrect.'**
  String get authErrorInvalidCredentials;

  /// No description provided for @authErrorUserDisabled.
  ///
  /// In fr, this message translates to:
  /// **'Ce compte a été désactivé.'**
  String get authErrorUserDisabled;

  /// No description provided for @authErrorTooManyRequests.
  ///
  /// In fr, this message translates to:
  /// **'Trop de tentatives. Réessayez dans quelques minutes.'**
  String get authErrorTooManyRequests;

  /// No description provided for @authErrorEmailInUse.
  ///
  /// In fr, this message translates to:
  /// **'Un compte existe déjà avec cet e-mail.'**
  String get authErrorEmailInUse;

  /// No description provided for @authErrorWeakPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe trop faible.'**
  String get authErrorWeakPassword;

  /// No description provided for @authErrorOperationNotAllowed.
  ///
  /// In fr, this message translates to:
  /// **'Cette méthode de connexion n\'est pas activée dans la console Firebase.'**
  String get authErrorOperationNotAllowed;

  /// No description provided for @authErrorAccountExists.
  ///
  /// In fr, this message translates to:
  /// **'Cet e-mail est déjà lié à une autre méthode de connexion.'**
  String get authErrorAccountExists;

  /// No description provided for @authErrorGoogleCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Connexion Google annulée.'**
  String get authErrorGoogleCancelled;

  /// No description provided for @authErrorGoogleConfig.
  ///
  /// In fr, this message translates to:
  /// **'Google Sign-In n\'est pas configuré : ajoutez l\'empreinte SHA-1 et activez Google dans Firebase.'**
  String get authErrorGoogleConfig;

  /// No description provided for @validationRequired.
  ///
  /// In fr, this message translates to:
  /// **'Ce champ est obligatoire.'**
  String get validationRequired;

  /// No description provided for @validationEmailRequired.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez votre adresse e-mail.'**
  String get validationEmailRequired;

  /// No description provided for @validationEmailInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail invalide (ex. nom@exemple.com).'**
  String get validationEmailInvalid;

  /// No description provided for @validationPasswordRequired.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez votre mot de passe.'**
  String get validationPasswordRequired;

  /// No description provided for @validationPasswordLength.
  ///
  /// In fr, this message translates to:
  /// **'Au moins {min} caractères.'**
  String validationPasswordLength(int min);

  /// No description provided for @validationPasswordUppercase.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez au moins une lettre majuscule.'**
  String get validationPasswordUppercase;

  /// No description provided for @validationPasswordDigit.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez au moins un chiffre.'**
  String get validationPasswordDigit;

  /// No description provided for @validationPasswordMismatch.
  ///
  /// In fr, this message translates to:
  /// **'Les mots de passe ne correspondent pas.'**
  String get validationPasswordMismatch;

  /// No description provided for @validationNameShort.
  ///
  /// In fr, this message translates to:
  /// **'Le nom doit contenir au moins 3 caractères.'**
  String get validationNameShort;

  /// No description provided for @validationNameInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Le nom ne doit pas contenir de chiffres.'**
  String get validationNameInvalid;

  /// No description provided for @validationPhoneInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Numéro tunisien invalide : 8 chiffres, ex. 22 123 456.'**
  String get validationPhoneInvalid;

  /// No description provided for @validationTermsRequired.
  ///
  /// In fr, this message translates to:
  /// **'Acceptez les conditions pour continuer.'**
  String get validationTermsRequired;

  /// No description provided for @validationTierRequired.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez un type de billet.'**
  String get validationTierRequired;

  /// No description provided for @validationQuantityRange.
  ///
  /// In fr, this message translates to:
  /// **'{max, plural, =1{Vous ne pouvez choisir qu\'un billet.} other{Choisissez entre 1 et {max} billets.}}'**
  String validationQuantityRange(int max);

  /// No description provided for @validationPriceInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Prix entre 1 et 10000, 2 décimales au plus (ex. 35,5).'**
  String get validationPriceInvalid;

  /// No description provided for @validationIntInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Nombre entier entre 1 et 100000, sans séparateur (ex. 1500).'**
  String get validationIntInvalid;

  /// No description provided for @validationCapacityBelowSold.
  ///
  /// In fr, this message translates to:
  /// **'{sold, plural, =1{La capacité ne peut pas être inférieure à 1 billet déjà vendu.} other{La capacité ne peut pas être inférieure aux {sold} billets déjà vendus.}}'**
  String validationCapacityBelowSold(int sold);

  /// No description provided for @validationUrlInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Lien invalide : il doit commencer par https://'**
  String get validationUrlInvalid;

  /// No description provided for @validationDateRequired.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez une date.'**
  String get validationDateRequired;

  /// No description provided for @validationDateFuture.
  ///
  /// In fr, this message translates to:
  /// **'La date doit être dans le futur.'**
  String get validationDateFuture;

  /// No description provided for @validationMaxLength.
  ///
  /// In fr, this message translates to:
  /// **'{max, plural, =1{1 caractère maximum.} other{{max} caractères maximum.}}'**
  String validationMaxLength(int max);

  /// No description provided for @validationLatitude.
  ///
  /// In fr, this message translates to:
  /// **'Latitude entre -90 et 90.'**
  String get validationLatitude;

  /// No description provided for @validationLongitude.
  ///
  /// In fr, this message translates to:
  /// **'Longitude entre -180 et 180.'**
  String get validationLongitude;

  /// No description provided for @validationVipCapacity.
  ///
  /// In fr, this message translates to:
  /// **'Indiquez le nombre de places VIP.'**
  String get validationVipCapacity;

  /// No description provided for @validationCityRequired.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez une ville.'**
  String get validationCityRequired;

  /// No description provided for @validationCategoryRequired.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez une catégorie.'**
  String get validationCategoryRequired;

  /// No description provided for @onboardingTitle1.
  ///
  /// In fr, this message translates to:
  /// **'Toutes vos sorties au même endroit'**
  String get onboardingTitle1;

  /// No description provided for @onboardingBody1.
  ///
  /// In fr, this message translates to:
  /// **'Concerts, festivals, théâtre, matchs : découvrez ce qui se passe près de chez vous.'**
  String get onboardingBody1;

  /// No description provided for @onboardingTitle2.
  ///
  /// In fr, this message translates to:
  /// **'Réservez en quelques secondes'**
  String get onboardingTitle2;

  /// No description provided for @onboardingBody2.
  ///
  /// In fr, this message translates to:
  /// **'Payez par carte ou avec Konnect et recevez la confirmation aussitôt.'**
  String get onboardingBody2;

  /// No description provided for @onboardingTitle3.
  ///
  /// In fr, this message translates to:
  /// **'Vos billets, même sans réseau'**
  String get onboardingTitle3;

  /// No description provided for @onboardingBody3.
  ///
  /// In fr, this message translates to:
  /// **'Votre QR code reste disponible hors ligne, jusqu\'à l\'entrée.'**
  String get onboardingBody3;

  /// No description provided for @onboardingSkip.
  ///
  /// In fr, this message translates to:
  /// **'Passer'**
  String get onboardingSkip;

  /// No description provided for @onboardingNext.
  ///
  /// In fr, this message translates to:
  /// **'Suivant'**
  String get onboardingNext;

  /// No description provided for @onboardingStart.
  ///
  /// In fr, this message translates to:
  /// **'Commencer'**
  String get onboardingStart;

  /// No description provided for @loginTitle.
  ///
  /// In fr, this message translates to:
  /// **'Bon retour'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous pour retrouver vos billets.'**
  String get loginSubtitle;

  /// No description provided for @emailLabel.
  ///
  /// In fr, this message translates to:
  /// **'E-mail'**
  String get emailLabel;

  /// No description provided for @emailHint.
  ///
  /// In fr, this message translates to:
  /// **'nom@exemple.com'**
  String get emailHint;

  /// No description provided for @passwordLabel.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get passwordLabel;

  /// No description provided for @showPassword.
  ///
  /// In fr, this message translates to:
  /// **'Afficher le mot de passe'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In fr, this message translates to:
  /// **'Masquer le mot de passe'**
  String get hidePassword;

  /// No description provided for @loginForgotPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié ?'**
  String get loginForgotPassword;

  /// No description provided for @loginButton.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get loginButton;

  /// No description provided for @loginWithGoogle.
  ///
  /// In fr, this message translates to:
  /// **'Continuer avec Google'**
  String get loginWithGoogle;

  /// No description provided for @loginNoAccount.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore de compte ?'**
  String get loginNoAccount;

  /// No description provided for @loginCreateAccount.
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte'**
  String get loginCreateAccount;

  /// No description provided for @registerTitle.
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte'**
  String get registerTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Quelques informations et votre prochaine soirée est à portée de main.'**
  String get registerSubtitle;

  /// No description provided for @fullNameLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nom complet'**
  String get fullNameLabel;

  /// No description provided for @phoneLabel.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone'**
  String get phoneLabel;

  /// No description provided for @phoneHint.
  ///
  /// In fr, this message translates to:
  /// **'22 123 456'**
  String get phoneHint;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In fr, this message translates to:
  /// **'Confirmation'**
  String get confirmPasswordLabel;

  /// No description provided for @passwordStrengthWeak.
  ///
  /// In fr, this message translates to:
  /// **'faible'**
  String get passwordStrengthWeak;

  /// No description provided for @passwordStrengthMedium.
  ///
  /// In fr, this message translates to:
  /// **'moyenne'**
  String get passwordStrengthMedium;

  /// No description provided for @passwordStrengthStrong.
  ///
  /// In fr, this message translates to:
  /// **'forte'**
  String get passwordStrengthStrong;

  /// No description provided for @passwordStrengthLabel.
  ///
  /// In fr, this message translates to:
  /// **'Sécurité du mot de passe : {level}'**
  String passwordStrengthLabel(String level);

  /// No description provided for @registerTerms.
  ///
  /// In fr, this message translates to:
  /// **'J\'accepte les conditions d\'utilisation et la politique de confidentialité'**
  String get registerTerms;

  /// No description provided for @registerButton.
  ///
  /// In fr, this message translates to:
  /// **'Créer mon compte'**
  String get registerButton;

  /// No description provided for @registerHaveAccount.
  ///
  /// In fr, this message translates to:
  /// **'Déjà inscrit ?'**
  String get registerHaveAccount;

  /// No description provided for @registerLogin.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get registerLogin;

  /// No description provided for @registerSuccess.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue {name} ! Un e-mail de vérification vous a été envoyé.'**
  String registerSuccess(String name);

  /// No description provided for @forgotTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié'**
  String get forgotTitle;

  /// No description provided for @forgotSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez votre e-mail : vous recevrez un lien pour choisir un nouveau mot de passe.'**
  String get forgotSubtitle;

  /// No description provided for @forgotButton.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer le lien'**
  String get forgotButton;

  /// No description provided for @forgotSentTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez votre boîte mail'**
  String get forgotSentTitle;

  /// No description provided for @forgotSentBody.
  ///
  /// In fr, this message translates to:
  /// **'Un lien de réinitialisation a été envoyé à {email}.'**
  String forgotSentBody(String email);

  /// No description provided for @forgotBackToLogin.
  ///
  /// In fr, this message translates to:
  /// **'Retour à la connexion'**
  String get forgotBackToLogin;

  /// No description provided for @navExplore.
  ///
  /// In fr, this message translates to:
  /// **'Explorer'**
  String get navExplore;

  /// No description provided for @navTickets.
  ///
  /// In fr, this message translates to:
  /// **'Billets'**
  String get navTickets;

  /// No description provided for @navAssistant.
  ///
  /// In fr, this message translates to:
  /// **'Assistant'**
  String get navAssistant;

  /// No description provided for @navProfile.
  ///
  /// In fr, this message translates to:
  /// **'Profil'**
  String get navProfile;

  /// No description provided for @menuOpen.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir le menu'**
  String get menuOpen;

  /// No description provided for @drawerFavorites.
  ///
  /// In fr, this message translates to:
  /// **'Mes favoris'**
  String get drawerFavorites;

  /// No description provided for @drawerNotifications.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get drawerNotifications;

  /// No description provided for @drawerPayments.
  ///
  /// In fr, this message translates to:
  /// **'Mes paiements'**
  String get drawerPayments;

  /// No description provided for @drawerSettings.
  ///
  /// In fr, this message translates to:
  /// **'Paramètres'**
  String get drawerSettings;

  /// No description provided for @drawerOrganizer.
  ///
  /// In fr, this message translates to:
  /// **'Espace organisateur'**
  String get drawerOrganizer;

  /// No description provided for @drawerLogout.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter'**
  String get drawerLogout;

  /// No description provided for @drawerDarkMode.
  ///
  /// In fr, this message translates to:
  /// **'Mode sombre'**
  String get drawerDarkMode;

  /// No description provided for @logoutConfirmTitle.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter ?'**
  String get logoutConfirmTitle;

  /// No description provided for @logoutConfirmBody.
  ///
  /// In fr, this message translates to:
  /// **'Vos billets restent enregistrés sur votre compte.'**
  String get logoutConfirmBody;

  /// No description provided for @themeToggleTooltip.
  ///
  /// In fr, this message translates to:
  /// **'Changer de thème'**
  String get themeToggleTooltip;

  /// No description provided for @languageTooltip.
  ///
  /// In fr, this message translates to:
  /// **'Changer de langue'**
  String get languageTooltip;

  /// No description provided for @greetingMorning.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour {name}'**
  String greetingMorning(String name);

  /// No description provided for @greetingAfternoon.
  ///
  /// In fr, this message translates to:
  /// **'Bon après-midi {name}'**
  String greetingAfternoon(String name);

  /// No description provided for @greetingEvening.
  ///
  /// In fr, this message translates to:
  /// **'Bonsoir {name}'**
  String greetingEvening(String name);

  /// No description provided for @exploreSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Trouvez votre prochaine sortie.'**
  String get exploreSubtitle;

  /// No description provided for @searchHint.
  ///
  /// In fr, this message translates to:
  /// **'Concert, ville, artiste…'**
  String get searchHint;

  /// No description provided for @clearSearch.
  ///
  /// In fr, this message translates to:
  /// **'Effacer la recherche'**
  String get clearSearch;

  /// No description provided for @categoryAll.
  ///
  /// In fr, this message translates to:
  /// **'Tout'**
  String get categoryAll;

  /// No description provided for @categoryConcert.
  ///
  /// In fr, this message translates to:
  /// **'Concerts'**
  String get categoryConcert;

  /// No description provided for @categoryFestival.
  ///
  /// In fr, this message translates to:
  /// **'Festivals'**
  String get categoryFestival;

  /// No description provided for @categoryTheatre.
  ///
  /// In fr, this message translates to:
  /// **'Théâtre'**
  String get categoryTheatre;

  /// No description provided for @categorySport.
  ///
  /// In fr, this message translates to:
  /// **'Sport'**
  String get categorySport;

  /// No description provided for @categoryConference.
  ///
  /// In fr, this message translates to:
  /// **'Conférences'**
  String get categoryConference;

  /// No description provided for @categoryComedy.
  ///
  /// In fr, this message translates to:
  /// **'Humour'**
  String get categoryComedy;

  /// No description provided for @exploreFeatured.
  ///
  /// In fr, this message translates to:
  /// **'À l\'affiche'**
  String get exploreFeatured;

  /// No description provided for @exploreForYou.
  ///
  /// In fr, this message translates to:
  /// **'Pour vous'**
  String get exploreForYou;

  /// No description provided for @exploreForYouHint.
  ///
  /// In fr, this message translates to:
  /// **'Calculé sur votre téléphone d\'après vos favoris et réservations'**
  String get exploreForYouHint;

  /// No description provided for @exploreUpcoming.
  ///
  /// In fr, this message translates to:
  /// **'Prochains événements'**
  String get exploreUpcoming;

  /// No description provided for @exploreResults.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun résultat} =1{1 résultat} other{{count} résultats}}'**
  String exploreResults(int count);

  /// No description provided for @exploreNoResultsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucun événement trouvé'**
  String get exploreNoResultsTitle;

  /// No description provided for @exploreNoResultsBody.
  ///
  /// In fr, this message translates to:
  /// **'Essayez un autre mot-clé ou une autre catégorie.'**
  String get exploreNoResultsBody;

  /// No description provided for @exploreClearFilters.
  ///
  /// In fr, this message translates to:
  /// **'Effacer les filtres'**
  String get exploreClearFilters;

  /// No description provided for @exploreEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucun événement pour le moment'**
  String get exploreEmptyTitle;

  /// No description provided for @exploreEmptyBody.
  ///
  /// In fr, this message translates to:
  /// **'Le catalogue est vide. Un organisateur peut importer les événements de démo depuis l\'espace organisateur.'**
  String get exploreEmptyBody;

  /// No description provided for @exploreCachedData.
  ///
  /// In fr, this message translates to:
  /// **'Hors ligne : catalogue enregistré le {date}'**
  String exploreCachedData(String date);

  /// No description provided for @priceFrom.
  ///
  /// In fr, this message translates to:
  /// **'Dès {price}'**
  String priceFrom(String price);

  /// No description provided for @soldOut.
  ///
  /// In fr, this message translates to:
  /// **'Complet'**
  String get soldOut;

  /// No description provided for @seatsLeft.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucune place restante} one{{count} place restante} other{{count} places restantes}}'**
  String seatsLeft(int count);

  /// No description provided for @notificationsTooltip.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get notificationsTooltip;

  /// No description provided for @eventDetailsAbout.
  ///
  /// In fr, this message translates to:
  /// **'À propos'**
  String get eventDetailsAbout;

  /// No description provided for @eventReadMore.
  ///
  /// In fr, this message translates to:
  /// **'Lire la suite'**
  String get eventReadMore;

  /// No description provided for @eventReadLess.
  ///
  /// In fr, this message translates to:
  /// **'Réduire'**
  String get eventReadLess;

  /// No description provided for @eventOrganizer.
  ///
  /// In fr, this message translates to:
  /// **'Organisé par {name}'**
  String eventOrganizer(String name);

  /// No description provided for @eventOpenMap.
  ///
  /// In fr, this message translates to:
  /// **'Voir l\'itinéraire'**
  String get eventOpenMap;

  /// No description provided for @eventTickets.
  ///
  /// In fr, this message translates to:
  /// **'Billets'**
  String get eventTickets;

  /// No description provided for @eventBook.
  ///
  /// In fr, this message translates to:
  /// **'Réserver'**
  String get eventBook;

  /// No description provided for @eventPast.
  ///
  /// In fr, this message translates to:
  /// **'Événement terminé'**
  String get eventPast;

  /// No description provided for @eventArtistTitle.
  ///
  /// In fr, this message translates to:
  /// **'L\'artiste'**
  String get eventArtistTitle;

  /// No description provided for @eventArtistCta.
  ///
  /// In fr, this message translates to:
  /// **'Découvrir l\'artiste'**
  String get eventArtistCta;

  /// No description provided for @eventAddFavorite.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter aux favoris'**
  String get eventAddFavorite;

  /// No description provided for @eventRemoveFavorite.
  ///
  /// In fr, this message translates to:
  /// **'Retirer des favoris'**
  String get eventRemoveFavorite;

  /// No description provided for @favoriteAdded.
  ///
  /// In fr, this message translates to:
  /// **'Ajouté à vos favoris.'**
  String get favoriteAdded;

  /// No description provided for @favoriteRemoved.
  ///
  /// In fr, this message translates to:
  /// **'Retiré de vos favoris.'**
  String get favoriteRemoved;

  /// No description provided for @weatherTitle.
  ///
  /// In fr, this message translates to:
  /// **'Météo prévue'**
  String get weatherTitle;

  /// No description provided for @weatherUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Les prévisions s\'affichent 16 jours avant l\'événement.'**
  String get weatherUnavailable;

  /// No description provided for @weatherNoLocation.
  ///
  /// In fr, this message translates to:
  /// **'Lieu sans coordonnées : météo indisponible.'**
  String get weatherNoLocation;

  /// No description provided for @weatherError.
  ///
  /// In fr, this message translates to:
  /// **'Météo indisponible pour le moment.'**
  String get weatherError;

  /// No description provided for @weatherRain.
  ///
  /// In fr, this message translates to:
  /// **'Pluie : {percent} %'**
  String weatherRain(int percent);

  /// No description provided for @weatherClear.
  ///
  /// In fr, this message translates to:
  /// **'Ciel dégagé'**
  String get weatherClear;

  /// No description provided for @weatherPartlyCloudy.
  ///
  /// In fr, this message translates to:
  /// **'Éclaircies'**
  String get weatherPartlyCloudy;

  /// No description provided for @weatherCloudy.
  ///
  /// In fr, this message translates to:
  /// **'Nuageux'**
  String get weatherCloudy;

  /// No description provided for @weatherFog.
  ///
  /// In fr, this message translates to:
  /// **'Brouillard'**
  String get weatherFog;

  /// No description provided for @weatherDrizzle.
  ///
  /// In fr, this message translates to:
  /// **'Bruine'**
  String get weatherDrizzle;

  /// No description provided for @weatherRainLabel.
  ///
  /// In fr, this message translates to:
  /// **'Pluie'**
  String get weatherRainLabel;

  /// No description provided for @weatherSnow.
  ///
  /// In fr, this message translates to:
  /// **'Neige'**
  String get weatherSnow;

  /// No description provided for @weatherStorm.
  ///
  /// In fr, this message translates to:
  /// **'Orage'**
  String get weatherStorm;

  /// No description provided for @tierStandard.
  ///
  /// In fr, this message translates to:
  /// **'Standard'**
  String get tierStandard;

  /// No description provided for @tierVip.
  ///
  /// In fr, this message translates to:
  /// **'VIP'**
  String get tierVip;

  /// No description provided for @tierAvailability.
  ///
  /// In fr, this message translates to:
  /// **'{available} sur {capacity} disponibles'**
  String tierAvailability(int available, int capacity);

  /// No description provided for @artistTitle.
  ///
  /// In fr, this message translates to:
  /// **'Artiste'**
  String get artistTitle;

  /// No description provided for @artistFans.
  ///
  /// In fr, this message translates to:
  /// **'{count} fans'**
  String artistFans(String count);

  /// No description provided for @artistAlbums.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{aucun album} one{{count} album} other{{count} albums}}'**
  String artistAlbums(int count);

  /// No description provided for @artistTopTracks.
  ///
  /// In fr, this message translates to:
  /// **'Titres populaires'**
  String get artistTopTracks;

  /// No description provided for @artistOpenDeezer.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir dans Deezer'**
  String get artistOpenDeezer;

  /// No description provided for @artistNotFoundTitle.
  ///
  /// In fr, this message translates to:
  /// **'Artiste introuvable'**
  String get artistNotFoundTitle;

  /// No description provided for @artistNotFoundBody.
  ///
  /// In fr, this message translates to:
  /// **'Deezer ne trouve pas « {name} ».'**
  String artistNotFoundBody(String name);

  /// No description provided for @artistPlayPreview.
  ///
  /// In fr, this message translates to:
  /// **'Écouter un extrait'**
  String get artistPlayPreview;

  /// No description provided for @artistStopPreview.
  ///
  /// In fr, this message translates to:
  /// **'Arrêter l\'extrait'**
  String get artistStopPreview;

  /// No description provided for @artistSource.
  ///
  /// In fr, this message translates to:
  /// **'Données et extraits : API Deezer'**
  String get artistSource;

  /// No description provided for @artistNoTracks.
  ///
  /// In fr, this message translates to:
  /// **'Aucun titre disponible.'**
  String get artistNoTracks;

  /// No description provided for @bookingTitle.
  ///
  /// In fr, this message translates to:
  /// **'Réservation'**
  String get bookingTitle;

  /// No description provided for @bookingStepTickets.
  ///
  /// In fr, this message translates to:
  /// **'Billets'**
  String get bookingStepTickets;

  /// No description provided for @bookingStepPayment.
  ///
  /// In fr, this message translates to:
  /// **'Paiement'**
  String get bookingStepPayment;

  /// No description provided for @bookingStepDone.
  ///
  /// In fr, this message translates to:
  /// **'Confirmation'**
  String get bookingStepDone;

  /// No description provided for @bookingChooseTier.
  ///
  /// In fr, this message translates to:
  /// **'Type de billet'**
  String get bookingChooseTier;

  /// No description provided for @bookingQuantity.
  ///
  /// In fr, this message translates to:
  /// **'Nombre de billets'**
  String get bookingQuantity;

  /// No description provided for @bookingDecrease.
  ///
  /// In fr, this message translates to:
  /// **'Retirer un billet'**
  String get bookingDecrease;

  /// No description provided for @bookingIncrease.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un billet'**
  String get bookingIncrease;

  /// No description provided for @bookingAttendee.
  ///
  /// In fr, this message translates to:
  /// **'Titulaire des billets'**
  String get bookingAttendee;

  /// No description provided for @bookingTotal.
  ///
  /// In fr, this message translates to:
  /// **'Total'**
  String get bookingTotal;

  /// No description provided for @bookingContinue.
  ///
  /// In fr, this message translates to:
  /// **'Continuer vers le paiement'**
  String get bookingContinue;

  /// No description provided for @bookingMaxPerOrder.
  ///
  /// In fr, this message translates to:
  /// **'10 billets maximum par commande.'**
  String get bookingMaxPerOrder;

  /// No description provided for @checkoutTitle.
  ///
  /// In fr, this message translates to:
  /// **'Paiement'**
  String get checkoutTitle;

  /// No description provided for @checkoutSummary.
  ///
  /// In fr, this message translates to:
  /// **'Récapitulatif'**
  String get checkoutSummary;

  /// No description provided for @checkoutMethod.
  ///
  /// In fr, this message translates to:
  /// **'Moyen de paiement'**
  String get checkoutMethod;

  /// No description provided for @checkoutStripe.
  ///
  /// In fr, this message translates to:
  /// **'Carte bancaire'**
  String get checkoutStripe;

  /// No description provided for @checkoutStripeHint.
  ///
  /// In fr, this message translates to:
  /// **'Stripe en mode test, montant débité : {amount}'**
  String checkoutStripeHint(String amount);

  /// No description provided for @checkoutKonnect.
  ///
  /// In fr, this message translates to:
  /// **'Konnect'**
  String get checkoutKonnect;

  /// No description provided for @checkoutKonnectHint.
  ///
  /// In fr, this message translates to:
  /// **'Wallet, carte ou e-DINAR, en dinars (sandbox)'**
  String get checkoutKonnectHint;

  /// No description provided for @checkoutTestModeStripe.
  ///
  /// In fr, this message translates to:
  /// **'Mode test : carte 4242 4242 4242 4242, une date future et le CVC 123.'**
  String get checkoutTestModeStripe;

  /// No description provided for @checkoutTestModeKonnect.
  ///
  /// In fr, this message translates to:
  /// **'Mode sandbox : aucun débit réel. Suivez les instructions de la page Konnect.'**
  String get checkoutTestModeKonnect;

  /// No description provided for @checkoutPay.
  ///
  /// In fr, this message translates to:
  /// **'Payer {amount}'**
  String checkoutPay(String amount);

  /// No description provided for @checkoutPreparing.
  ///
  /// In fr, this message translates to:
  /// **'Préparation du paiement…'**
  String get checkoutPreparing;

  /// No description provided for @checkoutConfirming.
  ///
  /// In fr, this message translates to:
  /// **'Vérification du paiement…'**
  String get checkoutConfirming;

  /// No description provided for @checkoutCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Paiement annulé. Aucun montant n\'a été débité.'**
  String get checkoutCancelled;

  /// No description provided for @checkoutFailed.
  ///
  /// In fr, this message translates to:
  /// **'Le paiement a échoué. Aucun billet n\'a été émis.'**
  String get checkoutFailed;

  /// No description provided for @checkoutNotCompleted.
  ///
  /// In fr, this message translates to:
  /// **'Paiement non finalisé : la réservation n\'a pas été confirmée.'**
  String get checkoutNotCompleted;

  /// No description provided for @checkoutSoldOut.
  ///
  /// In fr, this message translates to:
  /// **'Il ne reste plus assez de places. Le paiement a été remboursé.'**
  String get checkoutSoldOut;

  /// No description provided for @checkoutSoldOutNoCharge.
  ///
  /// In fr, this message translates to:
  /// **'Il ne reste plus assez de places. Aucun montant n\'a été débité.'**
  String get checkoutSoldOutNoCharge;

  /// No description provided for @checkoutSoldOutRefundPending.
  ///
  /// In fr, this message translates to:
  /// **'Il ne reste plus assez de places. Votre remboursement est en cours de traitement.'**
  String get checkoutSoldOutRefundPending;

  /// No description provided for @checkoutBookingClosed.
  ///
  /// In fr, this message translates to:
  /// **'Cette réservation n\'est plus valable. Si un montant a été débité, il a été remboursé.'**
  String get checkoutBookingClosed;

  /// No description provided for @checkoutBookingClosedRefunded.
  ///
  /// In fr, this message translates to:
  /// **'Cette réservation n\'est plus valable : le paiement a été remboursé.'**
  String get checkoutBookingClosedRefunded;

  /// No description provided for @checkoutBookingClosedRefundPending.
  ///
  /// In fr, this message translates to:
  /// **'Cette réservation n\'est plus valable : votre remboursement est en cours de traitement.'**
  String get checkoutBookingClosedRefundPending;

  /// No description provided for @checkoutVerificationUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de vérifier le paiement pour le moment. Si vous avez été débité, votre billet sera confirmé automatiquement.'**
  String get checkoutVerificationUnavailable;

  /// No description provided for @checkoutVerifyPayment.
  ///
  /// In fr, this message translates to:
  /// **'Vérifier le paiement'**
  String get checkoutVerifyPayment;

  /// No description provided for @checkoutPaymentUnverified.
  ///
  /// In fr, this message translates to:
  /// **'Votre paiement a peut-être abouti, mais il n\'a pas encore pu être vérifié. Ne payez pas une seconde fois : appuyez sur « Vérifier le paiement ». Si vous avez été débité, votre billet sera confirmé automatiquement.'**
  String get checkoutPaymentUnverified;

  /// No description provided for @checkoutKonnectPending.
  ///
  /// In fr, this message translates to:
  /// **'Konnect n\'a pas encore confirmé ce paiement. Si vous avez payé, vérifiez-le dans un instant ; sinon, reprenez-le.'**
  String get checkoutKonnectPending;

  /// No description provided for @checkoutResumePayment.
  ///
  /// In fr, this message translates to:
  /// **'Reprendre le paiement'**
  String get checkoutResumePayment;

  /// No description provided for @checkoutPreviousPending.
  ///
  /// In fr, this message translates to:
  /// **'Un paiement est déjà en cours pour cet événement. Terminez-le ou vérifiez-le avant d\'en lancer un autre.'**
  String get checkoutPreviousPending;

  /// No description provided for @checkoutAlreadyPaid.
  ///
  /// In fr, this message translates to:
  /// **'Votre paiement précédent avait abouti : voici votre billet. Rien d\'autre n\'a été débité.'**
  String get checkoutAlreadyPaid;

  /// No description provided for @checkoutEventPast.
  ///
  /// In fr, this message translates to:
  /// **'Cet événement a déjà commencé : il n\'est plus possible de réserver.'**
  String get checkoutEventPast;

  /// No description provided for @checkoutEventUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Cet événement ne peut pas être réservé pour le moment.'**
  String get checkoutEventUnavailable;

  /// No description provided for @checkoutInvalidOrder.
  ///
  /// In fr, this message translates to:
  /// **'Commande refusée : vérifiez le type de billet, la quantité et les coordonnées du titulaire.'**
  String get checkoutInvalidOrder;

  /// No description provided for @checkoutStripeMissing.
  ///
  /// In fr, this message translates to:
  /// **'Clé Stripe de test absente : vérifiez STRIPE_PUBLISHABLE_KEY (pk_test_…).'**
  String get checkoutStripeMissing;

  /// No description provided for @checkoutGatewayNotConfigured.
  ///
  /// In fr, this message translates to:
  /// **'Ce moyen de paiement n\'est pas encore configuré. Choisissez l\'autre : rien n\'a été débité.'**
  String get checkoutGatewayNotConfigured;

  /// No description provided for @checkoutSecure.
  ///
  /// In fr, this message translates to:
  /// **'Vos données bancaires sont saisies chez Stripe ou Konnect, jamais dans Sahra.'**
  String get checkoutSecure;

  /// No description provided for @konnectTitle.
  ///
  /// In fr, this message translates to:
  /// **'Paiement Konnect'**
  String get konnectTitle;

  /// No description provided for @konnectVerify.
  ///
  /// In fr, this message translates to:
  /// **'J\'ai payé'**
  String get konnectVerify;

  /// No description provided for @konnectAbandonTitle.
  ///
  /// In fr, this message translates to:
  /// **'Abandonner le paiement ?'**
  String get konnectAbandonTitle;

  /// No description provided for @konnectAbandonBody.
  ///
  /// In fr, this message translates to:
  /// **'Votre réservation sera annulée.'**
  String get konnectAbandonBody;

  /// No description provided for @konnectAbandon.
  ///
  /// In fr, this message translates to:
  /// **'Abandonner'**
  String get konnectAbandon;

  /// No description provided for @konnectStay.
  ///
  /// In fr, this message translates to:
  /// **'Continuer le paiement'**
  String get konnectStay;

  /// No description provided for @konnectLoadError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'afficher la page de paiement.'**
  String get konnectLoadError;

  /// No description provided for @konnectRefused.
  ///
  /// In fr, this message translates to:
  /// **'Paiement refusé. Vous pouvez réessayer, par exemple avec une autre carte.'**
  String get konnectRefused;

  /// No description provided for @confirmationTitle.
  ///
  /// In fr, this message translates to:
  /// **'C\'est réservé !'**
  String get confirmationTitle;

  /// No description provided for @confirmationBody.
  ///
  /// In fr, this message translates to:
  /// **'Votre billet est prêt. Une notification de confirmation arrive sur votre téléphone.'**
  String get confirmationBody;

  /// No description provided for @confirmationPending.
  ///
  /// In fr, this message translates to:
  /// **'Paiement reçu, émission du billet en cours…'**
  String get confirmationPending;

  /// No description provided for @confirmationViewTickets.
  ///
  /// In fr, this message translates to:
  /// **'Voir mes billets'**
  String get confirmationViewTickets;

  /// No description provided for @confirmationBackHome.
  ///
  /// In fr, this message translates to:
  /// **'Retour à l\'accueil'**
  String get confirmationBackHome;

  /// No description provided for @bookingReference.
  ///
  /// In fr, this message translates to:
  /// **'Réf. {ref}'**
  String bookingReference(String ref);

  /// No description provided for @ticketsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mes billets'**
  String get ticketsTitle;

  /// No description provided for @ticketsUpcoming.
  ///
  /// In fr, this message translates to:
  /// **'À venir'**
  String get ticketsUpcoming;

  /// No description provided for @ticketsPast.
  ///
  /// In fr, this message translates to:
  /// **'Passés'**
  String get ticketsPast;

  /// No description provided for @ticketsCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Annulés'**
  String get ticketsCancelled;

  /// No description provided for @ticketsEmptyUpcomingTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucun billet à venir'**
  String get ticketsEmptyUpcomingTitle;

  /// No description provided for @ticketsEmptyUpcomingBody.
  ///
  /// In fr, this message translates to:
  /// **'Votre prochaine sortie vous attend.'**
  String get ticketsEmptyUpcomingBody;

  /// No description provided for @ticketsEmptyPastTitle.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore de souvenirs'**
  String get ticketsEmptyPastTitle;

  /// No description provided for @ticketsEmptyPastBody.
  ///
  /// In fr, this message translates to:
  /// **'Les événements auxquels vous avez assisté apparaîtront ici.'**
  String get ticketsEmptyPastBody;

  /// No description provided for @ticketsEmptyCancelledTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune annulation'**
  String get ticketsEmptyCancelledTitle;

  /// No description provided for @ticketsEmptyCancelledBody.
  ///
  /// In fr, this message translates to:
  /// **'Les réservations annulées ou non payées apparaîtront ici.'**
  String get ticketsEmptyCancelledBody;

  /// No description provided for @ticketsExplore.
  ///
  /// In fr, this message translates to:
  /// **'Explorer les événements'**
  String get ticketsExplore;

  /// No description provided for @ticketsOfflineNote.
  ///
  /// In fr, this message translates to:
  /// **'Hors ligne : billets enregistrés sur ce téléphone'**
  String get ticketsOfflineNote;

  /// No description provided for @ticketCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun billet} one{{count} billet} other{{count} billets}}'**
  String ticketCount(int count);

  /// No description provided for @ticketDetailsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mon billet'**
  String get ticketDetailsTitle;

  /// No description provided for @ticketShowAtEntrance.
  ///
  /// In fr, this message translates to:
  /// **'Présentez ce QR code à l\'entrée'**
  String get ticketShowAtEntrance;

  /// No description provided for @ticketQrLabel.
  ///
  /// In fr, this message translates to:
  /// **'QR code du billet'**
  String get ticketQrLabel;

  /// No description provided for @ticketHolder.
  ///
  /// In fr, this message translates to:
  /// **'Titulaire'**
  String get ticketHolder;

  /// No description provided for @ticketTier.
  ///
  /// In fr, this message translates to:
  /// **'Catégorie'**
  String get ticketTier;

  /// No description provided for @ticketQuantity.
  ///
  /// In fr, this message translates to:
  /// **'Quantité'**
  String get ticketQuantity;

  /// No description provided for @ticketPaidWith.
  ///
  /// In fr, this message translates to:
  /// **'Payé avec {gateway}'**
  String ticketPaidWith(String gateway);

  /// No description provided for @ticketCancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la réservation'**
  String get ticketCancel;

  /// No description provided for @ticketCancelTitle.
  ///
  /// In fr, this message translates to:
  /// **'Annuler cette réservation ?'**
  String get ticketCancelTitle;

  /// No description provided for @ticketCancelBody.
  ///
  /// In fr, this message translates to:
  /// **'Vos places seront libérées. Les paiements Stripe sont remboursés automatiquement.'**
  String get ticketCancelBody;

  /// No description provided for @ticketCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Réservation annulée.'**
  String get ticketCancelled;

  /// No description provided for @ticketCancelTooLate.
  ///
  /// In fr, this message translates to:
  /// **'Annulation impossible moins de 24 h avant l\'événement.'**
  String get ticketCancelTooLate;

  /// No description provided for @ticketCancelUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Cette réservation n\'est plus active : elle ne peut pas être annulée.'**
  String get ticketCancelUnavailable;

  /// No description provided for @ticketPaymentConfirmed.
  ///
  /// In fr, this message translates to:
  /// **'Paiement vérifié : votre billet est confirmé.'**
  String get ticketPaymentConfirmed;

  /// No description provided for @ticketNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Billet introuvable. Connectez-vous à internet pour le charger.'**
  String get ticketNotFound;

  /// No description provided for @ticketNotOnAccount.
  ///
  /// In fr, this message translates to:
  /// **'Ce billet n\'existe pas ou appartient à un autre compte.'**
  String get ticketNotOnAccount;

  /// No description provided for @statusPending.
  ///
  /// In fr, this message translates to:
  /// **'En attente'**
  String get statusPending;

  /// No description provided for @statusConfirmed.
  ///
  /// In fr, this message translates to:
  /// **'Confirmé'**
  String get statusConfirmed;

  /// No description provided for @statusCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Annulé'**
  String get statusCancelled;

  /// No description provided for @statusFailed.
  ///
  /// In fr, this message translates to:
  /// **'Paiement échoué'**
  String get statusFailed;

  /// No description provided for @statusExpired.
  ///
  /// In fr, this message translates to:
  /// **'Expiré'**
  String get statusExpired;

  /// No description provided for @assistantTitle.
  ///
  /// In fr, this message translates to:
  /// **'Assistant Sahra'**
  String get assistantTitle;

  /// No description provided for @assistantIntroTitle.
  ///
  /// In fr, this message translates to:
  /// **'Que voulez-vous faire ?'**
  String get assistantIntroTitle;

  /// No description provided for @assistantIntroBody.
  ///
  /// In fr, this message translates to:
  /// **'Décrivez votre envie, je vous propose des événements du catalogue.'**
  String get assistantIntroBody;

  /// No description provided for @assistantSuggestion1.
  ///
  /// In fr, this message translates to:
  /// **'Une sortie ce week-end à Tunis ?'**
  String get assistantSuggestion1;

  /// No description provided for @assistantSuggestion2.
  ///
  /// In fr, this message translates to:
  /// **'Un concert à moins de 50 DT'**
  String get assistantSuggestion2;

  /// No description provided for @assistantSuggestion3.
  ///
  /// In fr, this message translates to:
  /// **'Une idée de soirée en famille'**
  String get assistantSuggestion3;

  /// No description provided for @assistantInputHint.
  ///
  /// In fr, this message translates to:
  /// **'Écrivez votre message…'**
  String get assistantInputHint;

  /// No description provided for @assistantSend.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer'**
  String get assistantSend;

  /// No description provided for @assistantReset.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle conversation'**
  String get assistantReset;

  /// No description provided for @assistantThinking.
  ///
  /// In fr, this message translates to:
  /// **'L\'assistant réfléchit…'**
  String get assistantThinking;

  /// No description provided for @assistantOffline.
  ///
  /// In fr, this message translates to:
  /// **'L\'assistant a besoin d\'une connexion internet.'**
  String get assistantOffline;

  /// No description provided for @assistantErrorNotEnabled.
  ///
  /// In fr, this message translates to:
  /// **'L\'assistant n\'est pas configuré sur le serveur : clé Gemini absente ou refusée.'**
  String get assistantErrorNotEnabled;

  /// No description provided for @assistantErrorQuota.
  ///
  /// In fr, this message translates to:
  /// **'Limite d\'utilisation atteinte. Réessayez plus tard.'**
  String get assistantErrorQuota;

  /// No description provided for @assistantError.
  ///
  /// In fr, this message translates to:
  /// **'L\'assistant n\'a pas pu répondre.'**
  String get assistantError;

  /// No description provided for @assistantPoweredBy.
  ///
  /// In fr, this message translates to:
  /// **'Réponses générées par Gemini : vérifiez les détails avant de réserver.'**
  String get assistantPoweredBy;

  /// No description provided for @profileTitle.
  ///
  /// In fr, this message translates to:
  /// **'Profil'**
  String get profileTitle;

  /// No description provided for @profileEdit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le profil'**
  String get profileEdit;

  /// No description provided for @profileUpcoming.
  ///
  /// In fr, this message translates to:
  /// **'À venir'**
  String get profileUpcoming;

  /// No description provided for @profileFavorites.
  ///
  /// In fr, this message translates to:
  /// **'Favoris'**
  String get profileFavorites;

  /// No description provided for @profileSpent.
  ///
  /// In fr, this message translates to:
  /// **'Dépensé'**
  String get profileSpent;

  /// No description provided for @profileOrganizer.
  ///
  /// In fr, this message translates to:
  /// **'Organisateur'**
  String get profileOrganizer;

  /// No description provided for @editProfileTitle.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le profil'**
  String get editProfileTitle;

  /// No description provided for @cityLabel.
  ///
  /// In fr, this message translates to:
  /// **'Ville'**
  String get cityLabel;

  /// No description provided for @profileSaved.
  ///
  /// In fr, this message translates to:
  /// **'Profil enregistré.'**
  String get profileSaved;

  /// No description provided for @emailReadOnly.
  ///
  /// In fr, this message translates to:
  /// **'L\'e-mail ne peut pas être modifié.'**
  String get emailReadOnly;

  /// No description provided for @settingsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Paramètres'**
  String get settingsTitle;

  /// No description provided for @settingsAppearance.
  ///
  /// In fr, this message translates to:
  /// **'Apparence'**
  String get settingsAppearance;

  /// No description provided for @themeLight.
  ///
  /// In fr, this message translates to:
  /// **'Clair'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In fr, this message translates to:
  /// **'Sombre'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In fr, this message translates to:
  /// **'Système'**
  String get themeSystem;

  /// No description provided for @settingsLanguage.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get settingsLanguage;

  /// No description provided for @settingsNotifications.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// No description provided for @settingsTestNotification.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer une notification de test'**
  String get settingsTestNotification;

  /// No description provided for @settingsTestNotificationHint.
  ///
  /// In fr, this message translates to:
  /// **'Elle arrive dans 5 secondes : passez l\'app en arrière-plan pour tester.'**
  String get settingsTestNotificationHint;

  /// No description provided for @settingsTestNotificationScheduled.
  ///
  /// In fr, this message translates to:
  /// **'Notification programmée : elle arrive dans 5 secondes.'**
  String get settingsTestNotificationScheduled;

  /// No description provided for @settingsTestNotificationNotDelivered.
  ///
  /// In fr, this message translates to:
  /// **'La notification n\'a atteint aucun appareil : autorisez les notifications de Sahra, puis reconnectez-vous.'**
  String get settingsTestNotificationNotDelivered;

  /// No description provided for @settingsTestNotificationTooSoon.
  ///
  /// In fr, this message translates to:
  /// **'Patientez 30 secondes entre deux notifications de test.'**
  String get settingsTestNotificationTooSoon;

  /// No description provided for @settingsAds.
  ///
  /// In fr, this message translates to:
  /// **'Publicités'**
  String get settingsAds;

  /// No description provided for @settingsTestAd.
  ///
  /// In fr, this message translates to:
  /// **'Voir une publicité interstitielle de test'**
  String get settingsTestAd;

  /// No description provided for @settingsTestAdHint.
  ///
  /// In fr, this message translates to:
  /// **'Annonce de test Google (AdMob), sans réservation ni paiement.'**
  String get settingsTestAdHint;

  /// No description provided for @settingsTestAdNotReady.
  ///
  /// In fr, this message translates to:
  /// **'Publicité en cours de chargement, réessayez dans quelques secondes.'**
  String get settingsTestAdNotReady;

  /// No description provided for @settingsOfflineData.
  ///
  /// In fr, this message translates to:
  /// **'Données hors ligne'**
  String get settingsOfflineData;

  /// No description provided for @settingsLastSync.
  ///
  /// In fr, this message translates to:
  /// **'Catalogue synchronisé le {date}'**
  String settingsLastSync(String date);

  /// No description provided for @settingsNeverSynced.
  ///
  /// In fr, this message translates to:
  /// **'Catalogue jamais synchronisé'**
  String get settingsNeverSynced;

  /// No description provided for @settingsClearCache.
  ///
  /// In fr, this message translates to:
  /// **'Vider le cache du catalogue'**
  String get settingsClearCache;

  /// No description provided for @settingsCacheCleared.
  ///
  /// In fr, this message translates to:
  /// **'Cache du catalogue vidé.'**
  String get settingsCacheCleared;

  /// No description provided for @settingsAbout.
  ///
  /// In fr, this message translates to:
  /// **'À propos'**
  String get settingsAbout;

  /// No description provided for @settingsVersion.
  ///
  /// In fr, this message translates to:
  /// **'Version {version}'**
  String settingsVersion(String version);

  /// No description provided for @notificationsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsMarkAllRead.
  ///
  /// In fr, this message translates to:
  /// **'Tout marquer comme lu'**
  String get notificationsMarkAllRead;

  /// No description provided for @notificationsEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Rien de neuf'**
  String get notificationsEmptyTitle;

  /// No description provided for @notificationsEmptyBody.
  ///
  /// In fr, this message translates to:
  /// **'Les confirmations et rappels de vos billets apparaîtront ici.'**
  String get notificationsEmptyBody;

  /// No description provided for @notificationChannelName.
  ///
  /// In fr, this message translates to:
  /// **'Réservations'**
  String get notificationChannelName;

  /// No description provided for @notificationChannelDescription.
  ///
  /// In fr, this message translates to:
  /// **'Confirmations de réservation et rappels de vos événements'**
  String get notificationChannelDescription;

  /// No description provided for @favoritesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mes favoris'**
  String get favoritesTitle;

  /// No description provided for @favoritesEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucun favori'**
  String get favoritesEmptyTitle;

  /// No description provided for @favoritesEmptyBody.
  ///
  /// In fr, this message translates to:
  /// **'Touchez le cœur d\'un événement pour le retrouver ici, même hors ligne.'**
  String get favoritesEmptyBody;

  /// No description provided for @transactionsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mes paiements'**
  String get transactionsTitle;

  /// No description provided for @transactionsTotal.
  ///
  /// In fr, this message translates to:
  /// **'Total payé'**
  String get transactionsTotal;

  /// No description provided for @transactionsEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucun paiement'**
  String get transactionsEmptyTitle;

  /// No description provided for @transactionsEmptyBody.
  ///
  /// In fr, this message translates to:
  /// **'Chaque paiement, réussi ou non, est enregistré ici.'**
  String get transactionsEmptyBody;

  /// No description provided for @txSucceeded.
  ///
  /// In fr, this message translates to:
  /// **'Réussi'**
  String get txSucceeded;

  /// No description provided for @txFailed.
  ///
  /// In fr, this message translates to:
  /// **'Échoué'**
  String get txFailed;

  /// No description provided for @txPending.
  ///
  /// In fr, this message translates to:
  /// **'En cours'**
  String get txPending;

  /// No description provided for @txRefunded.
  ///
  /// In fr, this message translates to:
  /// **'Remboursé'**
  String get txRefunded;

  /// No description provided for @txRefundPending.
  ///
  /// In fr, this message translates to:
  /// **'Remboursement en cours'**
  String get txRefundPending;

  /// No description provided for @adminTitle.
  ///
  /// In fr, this message translates to:
  /// **'Espace organisateur'**
  String get adminTitle;

  /// No description provided for @adminEvents.
  ///
  /// In fr, this message translates to:
  /// **'Événements'**
  String get adminEvents;

  /// No description provided for @adminBookings.
  ///
  /// In fr, this message translates to:
  /// **'Réservations'**
  String get adminBookings;

  /// No description provided for @adminNewEvent.
  ///
  /// In fr, this message translates to:
  /// **'Nouvel événement'**
  String get adminNewEvent;

  /// No description provided for @adminImportDemo.
  ///
  /// In fr, this message translates to:
  /// **'Importer les événements de démo'**
  String get adminImportDemo;

  /// No description provided for @adminImportTitle.
  ///
  /// In fr, this message translates to:
  /// **'Importer les événements de démo ?'**
  String get adminImportTitle;

  /// No description provided for @adminImportBody.
  ///
  /// In fr, this message translates to:
  /// **'Les événements de démo absents du catalogue sont créés.\n\nCeux qui sont déjà passés reçoivent une nouvelle date, à venir : leurs places vendues sont conservées et les billets déjà achetés suivent cette date.\n\nLes événements à venir et ceux que vous avez créés ne changent pas.'**
  String get adminImportBody;

  /// No description provided for @adminImportConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Importer'**
  String get adminImportConfirm;

  /// No description provided for @adminImportDone.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Rien à importer : tous les événements de démo sont à venir.} =1{1 événement de démo créé ou reprogrammé.} other{{count} événements de démo créés ou reprogrammés.}}'**
  String adminImportDone(int count);

  /// No description provided for @adminDeleteTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer cet événement ?'**
  String get adminDeleteTitle;

  /// No description provided for @adminDeleteBody.
  ///
  /// In fr, this message translates to:
  /// **'Les billets déjà vendus restent valables.'**
  String get adminDeleteBody;

  /// No description provided for @adminDeleted.
  ///
  /// In fr, this message translates to:
  /// **'Événement supprimé.'**
  String get adminDeleted;

  /// No description provided for @adminSold.
  ///
  /// In fr, this message translates to:
  /// **'{sold} sur {capacity} vendus'**
  String adminSold(int sold, int capacity);

  /// No description provided for @adminEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucun événement'**
  String get adminEmptyTitle;

  /// No description provided for @adminEmptyBody.
  ///
  /// In fr, this message translates to:
  /// **'Créez un événement ou importez la démo pour remplir le catalogue.'**
  String get adminEmptyBody;

  /// No description provided for @adminNoBookings.
  ///
  /// In fr, this message translates to:
  /// **'Aucune réservation pour l\'instant.'**
  String get adminNoBookings;

  /// No description provided for @adminForbidden.
  ///
  /// In fr, this message translates to:
  /// **'Accès réservé aux organisateurs.'**
  String get adminForbidden;

  /// No description provided for @eventFormCreateTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouvel événement'**
  String get eventFormCreateTitle;

  /// No description provided for @eventFormEditTitle.
  ///
  /// In fr, this message translates to:
  /// **'Modifier l\'événement'**
  String get eventFormEditTitle;

  /// No description provided for @eventFormTitleLabel.
  ///
  /// In fr, this message translates to:
  /// **'Titre'**
  String get eventFormTitleLabel;

  /// No description provided for @eventFormDescriptionLabel.
  ///
  /// In fr, this message translates to:
  /// **'Description'**
  String get eventFormDescriptionLabel;

  /// No description provided for @eventFormTranslationsHint.
  ///
  /// In fr, this message translates to:
  /// **'Le français est obligatoire, l\'anglais et l\'arabe sont optionnels.'**
  String get eventFormTranslationsHint;

  /// No description provided for @eventFormCategory.
  ///
  /// In fr, this message translates to:
  /// **'Catégorie'**
  String get eventFormCategory;

  /// No description provided for @eventFormVenue.
  ///
  /// In fr, this message translates to:
  /// **'Lieu'**
  String get eventFormVenue;

  /// No description provided for @eventFormDate.
  ///
  /// In fr, this message translates to:
  /// **'Date'**
  String get eventFormDate;

  /// No description provided for @eventFormTime.
  ///
  /// In fr, this message translates to:
  /// **'Heure'**
  String get eventFormTime;

  /// No description provided for @eventFormImageUrl.
  ///
  /// In fr, this message translates to:
  /// **'Image (lien https)'**
  String get eventFormImageUrl;

  /// No description provided for @eventFormArtist.
  ///
  /// In fr, this message translates to:
  /// **'Artiste (optionnel)'**
  String get eventFormArtist;

  /// No description provided for @eventFormArtistHint.
  ///
  /// In fr, this message translates to:
  /// **'Nom tel qu\'il apparaît sur Deezer'**
  String get eventFormArtistHint;

  /// No description provided for @eventFormLatitude.
  ///
  /// In fr, this message translates to:
  /// **'Latitude'**
  String get eventFormLatitude;

  /// No description provided for @eventFormLongitude.
  ///
  /// In fr, this message translates to:
  /// **'Longitude'**
  String get eventFormLongitude;

  /// No description provided for @eventFormStandardPrice.
  ///
  /// In fr, this message translates to:
  /// **'Prix standard (DT)'**
  String get eventFormStandardPrice;

  /// No description provided for @eventFormStandardCapacity.
  ///
  /// In fr, this message translates to:
  /// **'Places standard'**
  String get eventFormStandardCapacity;

  /// No description provided for @eventFormVipPrice.
  ///
  /// In fr, this message translates to:
  /// **'Prix VIP (DT, optionnel)'**
  String get eventFormVipPrice;

  /// No description provided for @eventFormVipCapacity.
  ///
  /// In fr, this message translates to:
  /// **'Places VIP'**
  String get eventFormVipCapacity;

  /// No description provided for @eventFormFeatured.
  ///
  /// In fr, this message translates to:
  /// **'Mettre à l\'affiche'**
  String get eventFormFeatured;

  /// No description provided for @eventFormOrganizer.
  ///
  /// In fr, this message translates to:
  /// **'Organisateur'**
  String get eventFormOrganizer;

  /// No description provided for @eventFormSaved.
  ///
  /// In fr, this message translates to:
  /// **'Événement enregistré.'**
  String get eventFormSaved;

  /// No description provided for @eventFormPricing.
  ///
  /// In fr, this message translates to:
  /// **'Billetterie'**
  String get eventFormPricing;

  /// No description provided for @eventFormLocation.
  ///
  /// In fr, this message translates to:
  /// **'Lieu et date'**
  String get eventFormLocation;

  /// No description provided for @eventFormMedia.
  ///
  /// In fr, this message translates to:
  /// **'Visuel et artiste'**
  String get eventFormMedia;

  /// No description provided for @eventFormLanguageError.
  ///
  /// In fr, this message translates to:
  /// **'Onglet ⁨{language}⁩ : {error}'**
  String eventFormLanguageError(String language, String error);

  /// No description provided for @langFr.
  ///
  /// In fr, this message translates to:
  /// **'Français'**
  String get langFr;

  /// No description provided for @langEn.
  ///
  /// In fr, this message translates to:
  /// **'English'**
  String get langEn;

  /// No description provided for @langAr.
  ///
  /// In fr, this message translates to:
  /// **'العربية'**
  String get langAr;

  /// No description provided for @currencySuffix.
  ///
  /// In fr, this message translates to:
  /// **'DT'**
  String get currencySuffix;

  /// No description provided for @listSeparator.
  ///
  /// In fr, this message translates to:
  /// **', '**
  String get listSeparator;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
