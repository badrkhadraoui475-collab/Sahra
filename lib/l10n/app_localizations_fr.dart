// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Sahra';

  @override
  String get appTagline => 'Vos soirées, vos billets';

  @override
  String get commonRetry => 'Réessayer';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get commonConfirm => 'Confirmer';

  @override
  String get commonSave => 'Enregistrer';

  @override
  String get commonClose => 'Fermer';

  @override
  String get commonDelete => 'Supprimer';

  @override
  String get commonEdit => 'Modifier';

  @override
  String get commonContinue => 'Continuer';

  @override
  String get commonSeeAll => 'Tout voir';

  @override
  String get commonUndo => 'Annuler';

  @override
  String get commonLoading => 'Chargement…';

  @override
  String get commonOr => 'ou';

  @override
  String get commonBack => 'Retour';

  @override
  String get offlineBanner => 'Hors ligne : billets et favoris disponibles';

  @override
  String get errorGeneric =>
      'Une erreur est survenue. Réessayez dans un instant.';

  @override
  String get errorNetwork =>
      'Connexion impossible. Vérifiez votre réseau puis réessayez.';

  @override
  String get errorTimeout =>
      'Le serveur met trop de temps à répondre. Réessayez.';

  @override
  String get errorServer =>
      'Le serveur a rencontré un problème. Réessayez plus tard.';

  @override
  String get errorUnauthorized => 'Votre session a expiré. Reconnectez-vous.';

  @override
  String get errorNotFound => 'Élément introuvable.';

  @override
  String get errorLoadEvents => 'Impossible de charger les événements.';

  @override
  String get errorPaymentService =>
      'Service de paiement injoignable. Vérifiez que les Cloud Functions sont déployées.';

  @override
  String get errorNotificationService =>
      'Service de notifications injoignable. Vérifiez que les Cloud Functions sont déployées.';

  @override
  String get errorForbidden =>
      'Cette action n\'est pas autorisée pour ce compte.';

  @override
  String get authErrorInvalidCredentials => 'E-mail ou mot de passe incorrect.';

  @override
  String get authErrorUserDisabled => 'Ce compte a été désactivé.';

  @override
  String get authErrorTooManyRequests =>
      'Trop de tentatives. Réessayez dans quelques minutes.';

  @override
  String get authErrorEmailInUse => 'Un compte existe déjà avec cet e-mail.';

  @override
  String get authErrorWeakPassword => 'Mot de passe trop faible.';

  @override
  String get authErrorOperationNotAllowed =>
      'Cette méthode de connexion n\'est pas activée dans la console Firebase.';

  @override
  String get authErrorAccountExists =>
      'Cet e-mail est déjà lié à une autre méthode de connexion.';

  @override
  String get authErrorGoogleCancelled => 'Connexion Google annulée.';

  @override
  String get authErrorGoogleConfig =>
      'Google Sign-In n\'est pas configuré : ajoutez l\'empreinte SHA-1 et activez Google dans Firebase.';

  @override
  String get validationRequired => 'Ce champ est obligatoire.';

  @override
  String get validationEmailRequired => 'Saisissez votre adresse e-mail.';

  @override
  String get validationEmailInvalid =>
      'Adresse e-mail invalide (ex. nom@exemple.com).';

  @override
  String get validationPasswordRequired => 'Saisissez votre mot de passe.';

  @override
  String validationPasswordLength(int min) {
    return 'Au moins $min caractères.';
  }

  @override
  String get validationPasswordUppercase =>
      'Ajoutez au moins une lettre majuscule.';

  @override
  String get validationPasswordDigit => 'Ajoutez au moins un chiffre.';

  @override
  String get validationPasswordMismatch =>
      'Les mots de passe ne correspondent pas.';

  @override
  String get validationNameShort =>
      'Le nom doit contenir au moins 3 caractères.';

  @override
  String get validationNameInvalid =>
      'Le nom ne doit pas contenir de chiffres.';

  @override
  String get validationPhoneInvalid =>
      'Numéro tunisien invalide : 8 chiffres, ex. 22 123 456.';

  @override
  String get validationTermsRequired =>
      'Acceptez les conditions pour continuer.';

  @override
  String get validationTierRequired => 'Choisissez un type de billet.';

  @override
  String validationQuantityRange(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: 'Choisissez entre 1 et $max billets.',
      one: 'Vous ne pouvez choisir qu\'un billet.',
    );
    return '$_temp0';
  }

  @override
  String get validationPriceInvalid =>
      'Prix entre 1 et 10000, 2 décimales au plus (ex. 35,5).';

  @override
  String get validationIntInvalid =>
      'Nombre entier entre 1 et 100000, sans séparateur (ex. 1500).';

  @override
  String validationCapacityBelowSold(int sold) {
    String _temp0 = intl.Intl.pluralLogic(
      sold,
      locale: localeName,
      other:
          'La capacité ne peut pas être inférieure aux $sold billets déjà vendus.',
      one: 'La capacité ne peut pas être inférieure à 1 billet déjà vendu.',
    );
    return '$_temp0';
  }

  @override
  String get validationUrlInvalid =>
      'Lien invalide : il doit commencer par https://';

  @override
  String get validationDateRequired => 'Choisissez une date.';

  @override
  String get validationDateFuture => 'La date doit être dans le futur.';

  @override
  String validationMaxLength(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max caractères maximum.',
      one: '1 caractère maximum.',
    );
    return '$_temp0';
  }

  @override
  String get validationLatitude => 'Latitude entre -90 et 90.';

  @override
  String get validationLongitude => 'Longitude entre -180 et 180.';

  @override
  String get validationVipCapacity => 'Indiquez le nombre de places VIP.';

  @override
  String get validationCityRequired => 'Choisissez une ville.';

  @override
  String get validationCategoryRequired => 'Choisissez une catégorie.';

  @override
  String get onboardingTitle1 => 'Toutes vos sorties au même endroit';

  @override
  String get onboardingBody1 =>
      'Concerts, festivals, théâtre, matchs : découvrez ce qui se passe près de chez vous.';

  @override
  String get onboardingTitle2 => 'Réservez en quelques secondes';

  @override
  String get onboardingBody2 =>
      'Payez par carte ou avec Konnect et recevez la confirmation aussitôt.';

  @override
  String get onboardingTitle3 => 'Vos billets, même sans réseau';

  @override
  String get onboardingBody3 =>
      'Votre QR code reste disponible hors ligne, jusqu\'à l\'entrée.';

  @override
  String get onboardingSkip => 'Passer';

  @override
  String get onboardingNext => 'Suivant';

  @override
  String get onboardingStart => 'Commencer';

  @override
  String get loginTitle => 'Bon retour';

  @override
  String get loginSubtitle => 'Connectez-vous pour retrouver vos billets.';

  @override
  String get emailLabel => 'E-mail';

  @override
  String get emailHint => 'nom@exemple.com';

  @override
  String get passwordLabel => 'Mot de passe';

  @override
  String get showPassword => 'Afficher le mot de passe';

  @override
  String get hidePassword => 'Masquer le mot de passe';

  @override
  String get loginForgotPassword => 'Mot de passe oublié ?';

  @override
  String get loginButton => 'Se connecter';

  @override
  String get loginWithGoogle => 'Continuer avec Google';

  @override
  String get loginNoAccount => 'Pas encore de compte ?';

  @override
  String get loginCreateAccount => 'Créer un compte';

  @override
  String get registerTitle => 'Créer un compte';

  @override
  String get registerSubtitle =>
      'Quelques informations et votre prochaine soirée est à portée de main.';

  @override
  String get fullNameLabel => 'Nom complet';

  @override
  String get phoneLabel => 'Téléphone';

  @override
  String get phoneHint => '22 123 456';

  @override
  String get confirmPasswordLabel => 'Confirmation';

  @override
  String get passwordStrengthWeak => 'faible';

  @override
  String get passwordStrengthMedium => 'moyenne';

  @override
  String get passwordStrengthStrong => 'forte';

  @override
  String passwordStrengthLabel(String level) {
    return 'Sécurité du mot de passe : $level';
  }

  @override
  String get registerTerms =>
      'J\'accepte les conditions d\'utilisation et la politique de confidentialité';

  @override
  String get registerButton => 'Créer mon compte';

  @override
  String get registerHaveAccount => 'Déjà inscrit ?';

  @override
  String get registerLogin => 'Se connecter';

  @override
  String registerSuccess(String name) {
    return 'Bienvenue $name ! Un e-mail de vérification vous a été envoyé.';
  }

  @override
  String get forgotTitle => 'Mot de passe oublié';

  @override
  String get forgotSubtitle =>
      'Saisissez votre e-mail : vous recevrez un lien pour choisir un nouveau mot de passe.';

  @override
  String get forgotButton => 'Envoyer le lien';

  @override
  String get forgotSentTitle => 'Vérifiez votre boîte mail';

  @override
  String forgotSentBody(String email) {
    return 'Un lien de réinitialisation a été envoyé à $email.';
  }

  @override
  String get forgotBackToLogin => 'Retour à la connexion';

  @override
  String get navExplore => 'Explorer';

  @override
  String get navTickets => 'Billets';

  @override
  String get navAssistant => 'Assistant';

  @override
  String get navProfile => 'Profil';

  @override
  String get menuOpen => 'Ouvrir le menu';

  @override
  String get drawerFavorites => 'Mes favoris';

  @override
  String get drawerNotifications => 'Notifications';

  @override
  String get drawerPayments => 'Mes paiements';

  @override
  String get drawerSettings => 'Paramètres';

  @override
  String get drawerOrganizer => 'Espace organisateur';

  @override
  String get drawerLogout => 'Se déconnecter';

  @override
  String get drawerDarkMode => 'Mode sombre';

  @override
  String get logoutConfirmTitle => 'Se déconnecter ?';

  @override
  String get logoutConfirmBody =>
      'Vos billets restent enregistrés sur votre compte.';

  @override
  String get themeToggleTooltip => 'Changer de thème';

  @override
  String get languageTooltip => 'Changer de langue';

  @override
  String greetingMorning(String name) {
    return 'Bonjour $name';
  }

  @override
  String greetingAfternoon(String name) {
    return 'Bon après-midi $name';
  }

  @override
  String greetingEvening(String name) {
    return 'Bonsoir $name';
  }

  @override
  String get exploreSubtitle => 'Trouvez votre prochaine sortie.';

  @override
  String get searchHint => 'Concert, ville, artiste…';

  @override
  String get clearSearch => 'Effacer la recherche';

  @override
  String get categoryAll => 'Tout';

  @override
  String get categoryConcert => 'Concerts';

  @override
  String get categoryFestival => 'Festivals';

  @override
  String get categoryTheatre => 'Théâtre';

  @override
  String get categorySport => 'Sport';

  @override
  String get categoryConference => 'Conférences';

  @override
  String get categoryComedy => 'Humour';

  @override
  String get exploreFeatured => 'À l\'affiche';

  @override
  String get exploreForYou => 'Pour vous';

  @override
  String get exploreForYouHint =>
      'Calculé sur votre téléphone d\'après vos favoris et réservations';

  @override
  String get exploreUpcoming => 'Prochains événements';

  @override
  String exploreResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count résultats',
      one: '1 résultat',
      zero: 'Aucun résultat',
    );
    return '$_temp0';
  }

  @override
  String get exploreNoResultsTitle => 'Aucun événement trouvé';

  @override
  String get exploreNoResultsBody =>
      'Essayez un autre mot-clé ou une autre catégorie.';

  @override
  String get exploreClearFilters => 'Effacer les filtres';

  @override
  String get exploreEmptyTitle => 'Aucun événement pour le moment';

  @override
  String get exploreEmptyBody =>
      'Le catalogue est vide. Un organisateur peut importer les événements de démo depuis l\'espace organisateur.';

  @override
  String exploreCachedData(String date) {
    return 'Hors ligne : catalogue enregistré le $date';
  }

  @override
  String priceFrom(String price) {
    return 'Dès $price';
  }

  @override
  String get soldOut => 'Complet';

  @override
  String seatsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count places restantes',
      one: '$count place restante',
      zero: 'Aucune place restante',
    );
    return '$_temp0';
  }

  @override
  String get notificationsTooltip => 'Notifications';

  @override
  String get eventDetailsAbout => 'À propos';

  @override
  String get eventReadMore => 'Lire la suite';

  @override
  String get eventReadLess => 'Réduire';

  @override
  String eventOrganizer(String name) {
    return 'Organisé par $name';
  }

  @override
  String get eventOpenMap => 'Voir l\'itinéraire';

  @override
  String get eventTickets => 'Billets';

  @override
  String get eventBook => 'Réserver';

  @override
  String get eventPast => 'Événement terminé';

  @override
  String get eventArtistTitle => 'L\'artiste';

  @override
  String get eventArtistCta => 'Découvrir l\'artiste';

  @override
  String get eventAddFavorite => 'Ajouter aux favoris';

  @override
  String get eventRemoveFavorite => 'Retirer des favoris';

  @override
  String get favoriteAdded => 'Ajouté à vos favoris.';

  @override
  String get favoriteRemoved => 'Retiré de vos favoris.';

  @override
  String get weatherTitle => 'Météo prévue';

  @override
  String get weatherUnavailable =>
      'Les prévisions s\'affichent 16 jours avant l\'événement.';

  @override
  String get weatherNoLocation => 'Lieu sans coordonnées : météo indisponible.';

  @override
  String get weatherError => 'Météo indisponible pour le moment.';

  @override
  String weatherRain(int percent) {
    return 'Pluie : $percent %';
  }

  @override
  String get weatherClear => 'Ciel dégagé';

  @override
  String get weatherPartlyCloudy => 'Éclaircies';

  @override
  String get weatherCloudy => 'Nuageux';

  @override
  String get weatherFog => 'Brouillard';

  @override
  String get weatherDrizzle => 'Bruine';

  @override
  String get weatherRainLabel => 'Pluie';

  @override
  String get weatherSnow => 'Neige';

  @override
  String get weatherStorm => 'Orage';

  @override
  String get tierStandard => 'Standard';

  @override
  String get tierVip => 'VIP';

  @override
  String tierAvailability(int available, int capacity) {
    return '$available sur $capacity disponibles';
  }

  @override
  String get artistTitle => 'Artiste';

  @override
  String artistFans(String count) {
    return '$count fans';
  }

  @override
  String artistAlbums(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count albums',
      one: '$count album',
      zero: 'aucun album',
    );
    return '$_temp0';
  }

  @override
  String get artistTopTracks => 'Titres populaires';

  @override
  String get artistOpenDeezer => 'Ouvrir dans Deezer';

  @override
  String get artistNotFoundTitle => 'Artiste introuvable';

  @override
  String artistNotFoundBody(String name) {
    return 'Deezer ne trouve pas « $name ».';
  }

  @override
  String get artistPlayPreview => 'Écouter un extrait';

  @override
  String get artistStopPreview => 'Arrêter l\'extrait';

  @override
  String get artistSource => 'Données et extraits : API Deezer';

  @override
  String get artistNoTracks => 'Aucun titre disponible.';

  @override
  String get bookingTitle => 'Réservation';

  @override
  String get bookingStepTickets => 'Billets';

  @override
  String get bookingStepPayment => 'Paiement';

  @override
  String get bookingStepDone => 'Confirmation';

  @override
  String get bookingChooseTier => 'Type de billet';

  @override
  String get bookingQuantity => 'Nombre de billets';

  @override
  String get bookingDecrease => 'Retirer un billet';

  @override
  String get bookingIncrease => 'Ajouter un billet';

  @override
  String get bookingAttendee => 'Titulaire des billets';

  @override
  String get bookingTotal => 'Total';

  @override
  String get bookingContinue => 'Continuer vers le paiement';

  @override
  String get bookingMaxPerOrder => '10 billets maximum par commande.';

  @override
  String get checkoutTitle => 'Paiement';

  @override
  String get checkoutSummary => 'Récapitulatif';

  @override
  String get checkoutMethod => 'Moyen de paiement';

  @override
  String get checkoutStripe => 'Carte bancaire';

  @override
  String checkoutStripeHint(String amount) {
    return 'Stripe en mode test, montant débité : $amount';
  }

  @override
  String get checkoutKonnect => 'Konnect';

  @override
  String get checkoutKonnectHint =>
      'Wallet, carte ou e-DINAR, en dinars (sandbox)';

  @override
  String get checkoutTestModeStripe =>
      'Mode test : carte 4242 4242 4242 4242, une date future et le CVC 123.';

  @override
  String get checkoutTestModeKonnect =>
      'Mode sandbox : aucun débit réel. Suivez les instructions de la page Konnect.';

  @override
  String checkoutPay(String amount) {
    return 'Payer $amount';
  }

  @override
  String get checkoutPreparing => 'Préparation du paiement…';

  @override
  String get checkoutConfirming => 'Vérification du paiement…';

  @override
  String get checkoutCancelled =>
      'Paiement annulé. Aucun montant n\'a été débité.';

  @override
  String get checkoutFailed =>
      'Le paiement a échoué. Aucun billet n\'a été émis.';

  @override
  String get checkoutNotCompleted =>
      'Paiement non finalisé : la réservation n\'a pas été confirmée.';

  @override
  String get checkoutSoldOut =>
      'Il ne reste plus assez de places. Le paiement a été remboursé.';

  @override
  String get checkoutSoldOutNoCharge =>
      'Il ne reste plus assez de places. Aucun montant n\'a été débité.';

  @override
  String get checkoutSoldOutRefundPending =>
      'Il ne reste plus assez de places. Votre remboursement est en cours de traitement.';

  @override
  String get checkoutBookingClosed =>
      'Cette réservation n\'est plus valable. Si un montant a été débité, il a été remboursé.';

  @override
  String get checkoutBookingClosedRefunded =>
      'Cette réservation n\'est plus valable : le paiement a été remboursé.';

  @override
  String get checkoutBookingClosedRefundPending =>
      'Cette réservation n\'est plus valable : votre remboursement est en cours de traitement.';

  @override
  String get checkoutVerificationUnavailable =>
      'Impossible de vérifier le paiement pour le moment. Si vous avez été débité, votre billet sera confirmé automatiquement.';

  @override
  String get checkoutVerifyPayment => 'Vérifier le paiement';

  @override
  String get checkoutPaymentUnverified =>
      'Votre paiement a peut-être abouti, mais il n\'a pas encore pu être vérifié. Ne payez pas une seconde fois : appuyez sur « Vérifier le paiement ». Si vous avez été débité, votre billet sera confirmé automatiquement.';

  @override
  String get checkoutKonnectPending =>
      'Konnect n\'a pas encore confirmé ce paiement. Si vous avez payé, vérifiez-le dans un instant ; sinon, reprenez-le.';

  @override
  String get checkoutResumePayment => 'Reprendre le paiement';

  @override
  String get checkoutPreviousPending =>
      'Un paiement est déjà en cours pour cet événement. Terminez-le ou vérifiez-le avant d\'en lancer un autre.';

  @override
  String get checkoutAlreadyPaid =>
      'Votre paiement précédent avait abouti : voici votre billet. Rien d\'autre n\'a été débité.';

  @override
  String get checkoutEventPast =>
      'Cet événement a déjà commencé : il n\'est plus possible de réserver.';

  @override
  String get checkoutEventUnavailable =>
      'Cet événement ne peut pas être réservé pour le moment.';

  @override
  String get checkoutInvalidOrder =>
      'Commande refusée : vérifiez le type de billet, la quantité et les coordonnées du titulaire.';

  @override
  String get checkoutStripeMissing =>
      'Clé Stripe de test absente : vérifiez STRIPE_PUBLISHABLE_KEY (pk_test_…).';

  @override
  String get checkoutGatewayNotConfigured =>
      'Ce moyen de paiement n\'est pas encore configuré. Choisissez l\'autre : rien n\'a été débité.';

  @override
  String get checkoutSecure =>
      'Vos données bancaires sont saisies chez Stripe ou Konnect, jamais dans Sahra.';

  @override
  String get konnectTitle => 'Paiement Konnect';

  @override
  String get konnectVerify => 'J\'ai payé';

  @override
  String get konnectAbandonTitle => 'Abandonner le paiement ?';

  @override
  String get konnectAbandonBody => 'Votre réservation sera annulée.';

  @override
  String get konnectAbandon => 'Abandonner';

  @override
  String get konnectStay => 'Continuer le paiement';

  @override
  String get konnectLoadError => 'Impossible d\'afficher la page de paiement.';

  @override
  String get konnectRefused =>
      'Paiement refusé. Vous pouvez réessayer, par exemple avec une autre carte.';

  @override
  String get confirmationTitle => 'C\'est réservé !';

  @override
  String get confirmationBody =>
      'Votre billet est prêt. Une notification de confirmation arrive sur votre téléphone.';

  @override
  String get confirmationPending =>
      'Paiement reçu, émission du billet en cours…';

  @override
  String get confirmationViewTickets => 'Voir mes billets';

  @override
  String get confirmationBackHome => 'Retour à l\'accueil';

  @override
  String bookingReference(String ref) {
    return 'Réf. $ref';
  }

  @override
  String get ticketsTitle => 'Mes billets';

  @override
  String get ticketsUpcoming => 'À venir';

  @override
  String get ticketsPast => 'Passés';

  @override
  String get ticketsCancelled => 'Annulés';

  @override
  String get ticketsEmptyUpcomingTitle => 'Aucun billet à venir';

  @override
  String get ticketsEmptyUpcomingBody => 'Votre prochaine sortie vous attend.';

  @override
  String get ticketsEmptyPastTitle => 'Pas encore de souvenirs';

  @override
  String get ticketsEmptyPastBody =>
      'Les événements auxquels vous avez assisté apparaîtront ici.';

  @override
  String get ticketsEmptyCancelledTitle => 'Aucune annulation';

  @override
  String get ticketsEmptyCancelledBody =>
      'Les réservations annulées ou non payées apparaîtront ici.';

  @override
  String get ticketsExplore => 'Explorer les événements';

  @override
  String get ticketsOfflineNote =>
      'Hors ligne : billets enregistrés sur ce téléphone';

  @override
  String ticketCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count billets',
      one: '$count billet',
      zero: 'Aucun billet',
    );
    return '$_temp0';
  }

  @override
  String get ticketDetailsTitle => 'Mon billet';

  @override
  String get ticketShowAtEntrance => 'Présentez ce QR code à l\'entrée';

  @override
  String get ticketQrLabel => 'QR code du billet';

  @override
  String get ticketHolder => 'Titulaire';

  @override
  String get ticketTier => 'Catégorie';

  @override
  String get ticketQuantity => 'Quantité';

  @override
  String ticketPaidWith(String gateway) {
    return 'Payé avec $gateway';
  }

  @override
  String get ticketCancel => 'Annuler la réservation';

  @override
  String get ticketCancelTitle => 'Annuler cette réservation ?';

  @override
  String get ticketCancelBody =>
      'Vos places seront libérées. Les paiements Stripe sont remboursés automatiquement.';

  @override
  String get ticketCancelled => 'Réservation annulée.';

  @override
  String get ticketCancelTooLate =>
      'Annulation impossible moins de 24 h avant l\'événement.';

  @override
  String get ticketCancelUnavailable =>
      'Cette réservation n\'est plus active : elle ne peut pas être annulée.';

  @override
  String get ticketPaymentConfirmed =>
      'Paiement vérifié : votre billet est confirmé.';

  @override
  String get ticketNotFound =>
      'Billet introuvable. Connectez-vous à internet pour le charger.';

  @override
  String get ticketNotOnAccount =>
      'Ce billet n\'existe pas ou appartient à un autre compte.';

  @override
  String get statusPending => 'En attente';

  @override
  String get statusConfirmed => 'Confirmé';

  @override
  String get statusCancelled => 'Annulé';

  @override
  String get statusFailed => 'Paiement échoué';

  @override
  String get statusExpired => 'Expiré';

  @override
  String get assistantTitle => 'Assistant Sahra';

  @override
  String get assistantIntroTitle => 'Que voulez-vous faire ?';

  @override
  String get assistantIntroBody =>
      'Décrivez votre envie, je vous propose des événements du catalogue.';

  @override
  String get assistantSuggestion1 => 'Une sortie ce week-end à Tunis ?';

  @override
  String get assistantSuggestion2 => 'Un concert à moins de 50 DT';

  @override
  String get assistantSuggestion3 => 'Une idée de soirée en famille';

  @override
  String get assistantInputHint => 'Écrivez votre message…';

  @override
  String get assistantSend => 'Envoyer';

  @override
  String get assistantReset => 'Nouvelle conversation';

  @override
  String get assistantThinking => 'L\'assistant réfléchit…';

  @override
  String get assistantOffline =>
      'L\'assistant a besoin d\'une connexion internet.';

  @override
  String get assistantErrorNotEnabled =>
      'L\'assistant n\'est pas configuré sur le serveur : clé Gemini absente ou refusée.';

  @override
  String get assistantErrorQuota =>
      'Limite d\'utilisation atteinte. Réessayez plus tard.';

  @override
  String get assistantError => 'L\'assistant n\'a pas pu répondre.';

  @override
  String get assistantPoweredBy =>
      'Réponses générées par Gemini : vérifiez les détails avant de réserver.';

  @override
  String get profileTitle => 'Profil';

  @override
  String get profileEdit => 'Modifier le profil';

  @override
  String get profileUpcoming => 'À venir';

  @override
  String get profileFavorites => 'Favoris';

  @override
  String get profileSpent => 'Dépensé';

  @override
  String get profileOrganizer => 'Organisateur';

  @override
  String get editProfileTitle => 'Modifier le profil';

  @override
  String get cityLabel => 'Ville';

  @override
  String get profileSaved => 'Profil enregistré.';

  @override
  String get emailReadOnly => 'L\'e-mail ne peut pas être modifié.';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get settingsAppearance => 'Apparence';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get themeSystem => 'Système';

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsTestNotification => 'Envoyer une notification de test';

  @override
  String get settingsTestNotificationHint =>
      'Elle arrive dans 5 secondes : passez l\'app en arrière-plan pour tester.';

  @override
  String get settingsTestNotificationScheduled =>
      'Notification programmée : elle arrive dans 5 secondes.';

  @override
  String get settingsTestNotificationNotDelivered =>
      'La notification n\'a atteint aucun appareil : autorisez les notifications de Sahra, puis reconnectez-vous.';

  @override
  String get settingsTestNotificationTooSoon =>
      'Patientez 30 secondes entre deux notifications de test.';

  @override
  String get settingsAds => 'Publicités';

  @override
  String get settingsTestAd => 'Voir une publicité interstitielle de test';

  @override
  String get settingsTestAdHint =>
      'Annonce de test Google (AdMob), sans réservation ni paiement.';

  @override
  String get settingsTestAdNotReady =>
      'Publicité en cours de chargement, réessayez dans quelques secondes.';

  @override
  String get settingsOfflineData => 'Données hors ligne';

  @override
  String settingsLastSync(String date) {
    return 'Catalogue synchronisé le $date';
  }

  @override
  String get settingsNeverSynced => 'Catalogue jamais synchronisé';

  @override
  String get settingsClearCache => 'Vider le cache du catalogue';

  @override
  String get settingsCacheCleared => 'Cache du catalogue vidé.';

  @override
  String get settingsAbout => 'À propos';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsMarkAllRead => 'Tout marquer comme lu';

  @override
  String get notificationsEmptyTitle => 'Rien de neuf';

  @override
  String get notificationsEmptyBody =>
      'Les confirmations et rappels de vos billets apparaîtront ici.';

  @override
  String get notificationChannelName => 'Réservations';

  @override
  String get notificationChannelDescription =>
      'Confirmations de réservation et rappels de vos événements';

  @override
  String get favoritesTitle => 'Mes favoris';

  @override
  String get favoritesEmptyTitle => 'Aucun favori';

  @override
  String get favoritesEmptyBody =>
      'Touchez le cœur d\'un événement pour le retrouver ici, même hors ligne.';

  @override
  String get transactionsTitle => 'Mes paiements';

  @override
  String get transactionsTotal => 'Total payé';

  @override
  String get transactionsEmptyTitle => 'Aucun paiement';

  @override
  String get transactionsEmptyBody =>
      'Chaque paiement, réussi ou non, est enregistré ici.';

  @override
  String get txSucceeded => 'Réussi';

  @override
  String get txFailed => 'Échoué';

  @override
  String get txPending => 'En cours';

  @override
  String get txRefunded => 'Remboursé';

  @override
  String get txRefundPending => 'Remboursement en cours';

  @override
  String get adminTitle => 'Espace organisateur';

  @override
  String get adminEvents => 'Événements';

  @override
  String get adminBookings => 'Réservations';

  @override
  String get adminNewEvent => 'Nouvel événement';

  @override
  String get adminImportDemo => 'Importer les événements de démo';

  @override
  String get adminImportTitle => 'Importer les événements de démo ?';

  @override
  String get adminImportBody =>
      'Les événements de démo absents du catalogue sont créés.\n\nCeux qui sont déjà passés reçoivent une nouvelle date, à venir : leurs places vendues sont conservées et les billets déjà achetés suivent cette date.\n\nLes événements à venir et ceux que vous avez créés ne changent pas.';

  @override
  String get adminImportConfirm => 'Importer';

  @override
  String adminImportDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count événements de démo créés ou reprogrammés.',
      one: '1 événement de démo créé ou reprogrammé.',
      zero: 'Rien à importer : tous les événements de démo sont à venir.',
    );
    return '$_temp0';
  }

  @override
  String get adminDeleteTitle => 'Supprimer cet événement ?';

  @override
  String get adminDeleteBody => 'Les billets déjà vendus restent valables.';

  @override
  String get adminDeleted => 'Événement supprimé.';

  @override
  String adminSold(int sold, int capacity) {
    return '$sold sur $capacity vendus';
  }

  @override
  String get adminEmptyTitle => 'Aucun événement';

  @override
  String get adminEmptyBody =>
      'Créez un événement ou importez la démo pour remplir le catalogue.';

  @override
  String get adminNoBookings => 'Aucune réservation pour l\'instant.';

  @override
  String get adminForbidden => 'Accès réservé aux organisateurs.';

  @override
  String get eventFormCreateTitle => 'Nouvel événement';

  @override
  String get eventFormEditTitle => 'Modifier l\'événement';

  @override
  String get eventFormTitleLabel => 'Titre';

  @override
  String get eventFormDescriptionLabel => 'Description';

  @override
  String get eventFormTranslationsHint =>
      'Le français est obligatoire, l\'anglais et l\'arabe sont optionnels.';

  @override
  String get eventFormCategory => 'Catégorie';

  @override
  String get eventFormVenue => 'Lieu';

  @override
  String get eventFormDate => 'Date';

  @override
  String get eventFormTime => 'Heure';

  @override
  String get eventFormImageUrl => 'Image (lien https)';

  @override
  String get eventFormArtist => 'Artiste (optionnel)';

  @override
  String get eventFormArtistHint => 'Nom tel qu\'il apparaît sur Deezer';

  @override
  String get eventFormLatitude => 'Latitude';

  @override
  String get eventFormLongitude => 'Longitude';

  @override
  String get eventFormStandardPrice => 'Prix standard (DT)';

  @override
  String get eventFormStandardCapacity => 'Places standard';

  @override
  String get eventFormVipPrice => 'Prix VIP (DT, optionnel)';

  @override
  String get eventFormVipCapacity => 'Places VIP';

  @override
  String get eventFormFeatured => 'Mettre à l\'affiche';

  @override
  String get eventFormOrganizer => 'Organisateur';

  @override
  String get eventFormSaved => 'Événement enregistré.';

  @override
  String get eventFormPricing => 'Billetterie';

  @override
  String get eventFormLocation => 'Lieu et date';

  @override
  String get eventFormMedia => 'Visuel et artiste';

  @override
  String eventFormLanguageError(String language, String error) {
    return 'Onglet ⁨$language⁩ : $error';
  }

  @override
  String get langFr => 'Français';

  @override
  String get langEn => 'English';

  @override
  String get langAr => 'العربية';

  @override
  String get currencySuffix => 'DT';

  @override
  String get listSeparator => ', ';
}
