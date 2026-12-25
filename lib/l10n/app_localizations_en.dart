// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Sahra';

  @override
  String get appTagline => 'Your nights out, your tickets';

  @override
  String get commonRetry => 'Try again';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonSave => 'Save';

  @override
  String get commonClose => 'Close';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonContinue => 'Continue';

  @override
  String get commonSeeAll => 'See all';

  @override
  String get commonUndo => 'Undo';

  @override
  String get commonLoading => 'Loading…';

  @override
  String get commonOr => 'or';

  @override
  String get commonBack => 'Back';

  @override
  String get offlineBanner => 'Offline: tickets and favourites available';

  @override
  String get errorGeneric => 'Something went wrong. Try again in a moment.';

  @override
  String get errorNetwork =>
      'Can\'t connect. Check your network and try again.';

  @override
  String get errorTimeout =>
      'The server is taking too long to answer. Try again.';

  @override
  String get errorServer => 'The server ran into a problem. Try again later.';

  @override
  String get errorUnauthorized => 'Your session has expired. Sign in again.';

  @override
  String get errorNotFound => 'Item not found.';

  @override
  String get errorLoadEvents => 'Couldn\'t load events.';

  @override
  String get errorPaymentService =>
      'Payment service unreachable. Check that the Cloud Functions are deployed.';

  @override
  String get errorNotificationService =>
      'Notification service unreachable. Check that the Cloud Functions are deployed.';

  @override
  String get errorForbidden => 'This action isn\'t allowed for this account.';

  @override
  String get authErrorInvalidCredentials => 'Wrong email or password.';

  @override
  String get authErrorUserDisabled => 'This account has been disabled.';

  @override
  String get authErrorTooManyRequests =>
      'Too many attempts. Try again in a few minutes.';

  @override
  String get authErrorEmailInUse =>
      'An account already exists with this email.';

  @override
  String get authErrorWeakPassword => 'Password is too weak.';

  @override
  String get authErrorOperationNotAllowed =>
      'This sign-in method isn\'t enabled in the Firebase console.';

  @override
  String get authErrorAccountExists =>
      'This email is already linked to another sign-in method.';

  @override
  String get authErrorGoogleCancelled => 'Google sign-in cancelled.';

  @override
  String get authErrorGoogleConfig =>
      'Google Sign-In isn\'t configured: add the SHA-1 fingerprint and enable Google in Firebase.';

  @override
  String get validationRequired => 'This field is required.';

  @override
  String get validationEmailRequired => 'Enter your email address.';

  @override
  String get validationEmailInvalid =>
      'Invalid email address (e.g. name@example.com).';

  @override
  String get validationPasswordRequired => 'Enter your password.';

  @override
  String validationPasswordLength(int min) {
    return 'At least $min characters.';
  }

  @override
  String get validationPasswordUppercase =>
      'Add at least one uppercase letter.';

  @override
  String get validationPasswordDigit => 'Add at least one digit.';

  @override
  String get validationPasswordMismatch => 'Passwords don\'t match.';

  @override
  String get validationNameShort => 'Name must be at least 3 characters long.';

  @override
  String get validationNameInvalid => 'Name can\'t contain digits.';

  @override
  String get validationPhoneInvalid =>
      'Invalid Tunisian number: 8 digits, e.g. 22 123 456.';

  @override
  String get validationTermsRequired => 'Accept the terms to continue.';

  @override
  String get validationTierRequired => 'Choose a ticket type.';

  @override
  String validationQuantityRange(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: 'Choose between 1 and $max tickets.',
      one: 'You can only choose 1 ticket.',
    );
    return '$_temp0';
  }

  @override
  String get validationPriceInvalid =>
      'Price between 1 and 10000, at most 2 decimals (e.g. 35.5).';

  @override
  String get validationIntInvalid =>
      'Whole number between 1 and 100000, no separators (e.g. 1500).';

  @override
  String validationCapacityBelowSold(int sold) {
    String _temp0 = intl.Intl.pluralLogic(
      sold,
      locale: localeName,
      other: 'Capacity can\'t be lower than the $sold tickets already sold.',
      one: 'Capacity can\'t be lower than the 1 ticket already sold.',
    );
    return '$_temp0';
  }

  @override
  String get validationUrlInvalid =>
      'Invalid link: it must start with https://';

  @override
  String get validationDateRequired => 'Choose a date.';

  @override
  String get validationDateFuture => 'The date must be in the future.';

  @override
  String validationMaxLength(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max characters maximum.',
      one: '1 character maximum.',
    );
    return '$_temp0';
  }

  @override
  String get validationLatitude => 'Latitude between -90 and 90.';

  @override
  String get validationLongitude => 'Longitude between -180 and 180.';

  @override
  String get validationVipCapacity => 'Enter the number of VIP seats.';

  @override
  String get validationCityRequired => 'Choose a city.';

  @override
  String get validationCategoryRequired => 'Choose a category.';

  @override
  String get onboardingTitle1 => 'All your nights out in one place';

  @override
  String get onboardingBody1 =>
      'Concerts, festivals, theatre, matches: see what\'s happening near you.';

  @override
  String get onboardingTitle2 => 'Book in seconds';

  @override
  String get onboardingBody2 =>
      'Pay by card or with Konnect and get your confirmation right away.';

  @override
  String get onboardingTitle3 => 'Your tickets, even without signal';

  @override
  String get onboardingBody3 =>
      'Your QR code stays available offline, all the way to the entrance.';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingStart => 'Get started';

  @override
  String get loginTitle => 'Welcome back';

  @override
  String get loginSubtitle => 'Sign in to find your tickets.';

  @override
  String get emailLabel => 'Email';

  @override
  String get emailHint => 'name@example.com';

  @override
  String get passwordLabel => 'Password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get loginForgotPassword => 'Forgot password?';

  @override
  String get loginButton => 'Sign in';

  @override
  String get loginWithGoogle => 'Continue with Google';

  @override
  String get loginNoAccount => 'No account yet?';

  @override
  String get loginCreateAccount => 'Create an account';

  @override
  String get registerTitle => 'Create an account';

  @override
  String get registerSubtitle =>
      'A few details and your next night out is within reach.';

  @override
  String get fullNameLabel => 'Full name';

  @override
  String get phoneLabel => 'Phone';

  @override
  String get phoneHint => '22 123 456';

  @override
  String get confirmPasswordLabel => 'Confirm password';

  @override
  String get passwordStrengthWeak => 'weak';

  @override
  String get passwordStrengthMedium => 'medium';

  @override
  String get passwordStrengthStrong => 'strong';

  @override
  String passwordStrengthLabel(String level) {
    return 'Password strength: $level';
  }

  @override
  String get registerTerms =>
      'I accept the terms of use and the privacy policy';

  @override
  String get registerButton => 'Create my account';

  @override
  String get registerHaveAccount => 'Already registered?';

  @override
  String get registerLogin => 'Sign in';

  @override
  String registerSuccess(String name) {
    return 'Welcome $name! We\'ve sent you a verification email.';
  }

  @override
  String get forgotTitle => 'Forgot password';

  @override
  String get forgotSubtitle =>
      'Enter your email and you\'ll get a link to choose a new password.';

  @override
  String get forgotButton => 'Send the link';

  @override
  String get forgotSentTitle => 'Check your inbox';

  @override
  String forgotSentBody(String email) {
    return 'A reset link has been sent to $email.';
  }

  @override
  String get forgotBackToLogin => 'Back to sign in';

  @override
  String get navExplore => 'Explore';

  @override
  String get navTickets => 'Tickets';

  @override
  String get navAssistant => 'Assistant';

  @override
  String get navProfile => 'Profile';

  @override
  String get menuOpen => 'Open menu';

  @override
  String get drawerFavorites => 'My favourites';

  @override
  String get drawerNotifications => 'Notifications';

  @override
  String get drawerPayments => 'My payments';

  @override
  String get drawerSettings => 'Settings';

  @override
  String get drawerOrganizer => 'Organizer area';

  @override
  String get drawerLogout => 'Sign out';

  @override
  String get drawerDarkMode => 'Dark mode';

  @override
  String get logoutConfirmTitle => 'Sign out?';

  @override
  String get logoutConfirmBody => 'Your tickets stay saved on your account.';

  @override
  String get themeToggleTooltip => 'Change theme';

  @override
  String get languageTooltip => 'Change language';

  @override
  String greetingMorning(String name) {
    return 'Good morning $name';
  }

  @override
  String greetingAfternoon(String name) {
    return 'Good afternoon $name';
  }

  @override
  String greetingEvening(String name) {
    return 'Good evening $name';
  }

  @override
  String get exploreSubtitle => 'Find your next night out.';

  @override
  String get searchHint => 'Concert, city, artist…';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get categoryAll => 'All';

  @override
  String get categoryConcert => 'Concerts';

  @override
  String get categoryFestival => 'Festivals';

  @override
  String get categoryTheatre => 'Theatre';

  @override
  String get categorySport => 'Sport';

  @override
  String get categoryConference => 'Talks';

  @override
  String get categoryComedy => 'Comedy';

  @override
  String get exploreFeatured => 'Featured';

  @override
  String get exploreForYou => 'For you';

  @override
  String get exploreForYouHint =>
      'Worked out on your phone from your favourites and bookings';

  @override
  String get exploreUpcoming => 'Upcoming events';

  @override
  String exploreResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count results',
      one: '1 result',
      zero: 'No results',
    );
    return '$_temp0';
  }

  @override
  String get exploreNoResultsTitle => 'No events found';

  @override
  String get exploreNoResultsBody => 'Try another keyword or category.';

  @override
  String get exploreClearFilters => 'Clear filters';

  @override
  String get exploreEmptyTitle => 'No events yet';

  @override
  String get exploreEmptyBody =>
      'The catalogue is empty. An organizer can import the demo events from the organizer area.';

  @override
  String exploreCachedData(String date) {
    return 'Offline: catalogue saved on $date';
  }

  @override
  String priceFrom(String price) {
    return 'From $price';
  }

  @override
  String get soldOut => 'Sold out';

  @override
  String seatsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seats left',
      one: '1 seat left',
      zero: 'No seats left',
    );
    return '$_temp0';
  }

  @override
  String get notificationsTooltip => 'Notifications';

  @override
  String get eventDetailsAbout => 'About';

  @override
  String get eventReadMore => 'Read more';

  @override
  String get eventReadLess => 'Show less';

  @override
  String eventOrganizer(String name) {
    return 'Organized by $name';
  }

  @override
  String get eventOpenMap => 'Get directions';

  @override
  String get eventTickets => 'Tickets';

  @override
  String get eventBook => 'Book';

  @override
  String get eventPast => 'Event over';

  @override
  String get eventArtistTitle => 'The artist';

  @override
  String get eventArtistCta => 'Discover the artist';

  @override
  String get eventAddFavorite => 'Add to favourites';

  @override
  String get eventRemoveFavorite => 'Remove from favourites';

  @override
  String get favoriteAdded => 'Added to your favourites.';

  @override
  String get favoriteRemoved => 'Removed from your favourites.';

  @override
  String get weatherTitle => 'Weather forecast';

  @override
  String get weatherUnavailable =>
      'The forecast shows up 16 days before the event.';

  @override
  String get weatherNoLocation =>
      'Venue has no coordinates: weather unavailable.';

  @override
  String get weatherError => 'Weather unavailable right now.';

  @override
  String weatherRain(int percent) {
    return 'Rain: $percent%';
  }

  @override
  String get weatherClear => 'Clear sky';

  @override
  String get weatherPartlyCloudy => 'Sunny spells';

  @override
  String get weatherCloudy => 'Cloudy';

  @override
  String get weatherFog => 'Fog';

  @override
  String get weatherDrizzle => 'Drizzle';

  @override
  String get weatherRainLabel => 'Rain';

  @override
  String get weatherSnow => 'Snow';

  @override
  String get weatherStorm => 'Thunderstorm';

  @override
  String get tierStandard => 'Standard';

  @override
  String get tierVip => 'VIP';

  @override
  String tierAvailability(int available, int capacity) {
    return '$available of $capacity available';
  }

  @override
  String get artistTitle => 'Artist';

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
      one: '1 album',
      zero: 'no albums',
    );
    return '$_temp0';
  }

  @override
  String get artistTopTracks => 'Top tracks';

  @override
  String get artistOpenDeezer => 'Open in Deezer';

  @override
  String get artistNotFoundTitle => 'Artist not found';

  @override
  String artistNotFoundBody(String name) {
    return 'Deezer can\'t find \"$name\".';
  }

  @override
  String get artistPlayPreview => 'Play a preview';

  @override
  String get artistStopPreview => 'Stop the preview';

  @override
  String get artistSource => 'Data and previews: Deezer API';

  @override
  String get artistNoTracks => 'No tracks available.';

  @override
  String get bookingTitle => 'Booking';

  @override
  String get bookingStepTickets => 'Tickets';

  @override
  String get bookingStepPayment => 'Payment';

  @override
  String get bookingStepDone => 'Confirmation';

  @override
  String get bookingChooseTier => 'Ticket type';

  @override
  String get bookingQuantity => 'Number of tickets';

  @override
  String get bookingDecrease => 'Remove a ticket';

  @override
  String get bookingIncrease => 'Add a ticket';

  @override
  String get bookingAttendee => 'Ticket holder';

  @override
  String get bookingTotal => 'Total';

  @override
  String get bookingContinue => 'Continue to payment';

  @override
  String get bookingMaxPerOrder => '10 tickets maximum per order.';

  @override
  String get checkoutTitle => 'Payment';

  @override
  String get checkoutSummary => 'Summary';

  @override
  String get checkoutMethod => 'Payment method';

  @override
  String get checkoutStripe => 'Bank card';

  @override
  String checkoutStripeHint(String amount) {
    return 'Stripe in test mode, amount charged: $amount';
  }

  @override
  String get checkoutKonnect => 'Konnect';

  @override
  String get checkoutKonnectHint =>
      'Wallet, card or e-DINAR, in dinars (sandbox)';

  @override
  String get checkoutTestModeStripe =>
      'Test mode: card 4242 4242 4242 4242, any future date and CVC 123.';

  @override
  String get checkoutTestModeKonnect =>
      'Sandbox mode: nothing is really charged. Follow the steps on the Konnect page.';

  @override
  String checkoutPay(String amount) {
    return 'Pay $amount';
  }

  @override
  String get checkoutPreparing => 'Preparing payment…';

  @override
  String get checkoutConfirming => 'Checking payment…';

  @override
  String get checkoutCancelled => 'Payment cancelled. Nothing was charged.';

  @override
  String get checkoutFailed => 'Payment failed. No ticket was issued.';

  @override
  String get checkoutNotCompleted =>
      'Payment not completed: the booking wasn\'t confirmed.';

  @override
  String get checkoutSoldOut =>
      'Not enough seats left. The payment has been refunded.';

  @override
  String get checkoutSoldOutNoCharge =>
      'Not enough seats left. Nothing was charged.';

  @override
  String get checkoutSoldOutRefundPending =>
      'Not enough seats left. Your refund is being processed.';

  @override
  String get checkoutBookingClosed =>
      'This booking is no longer valid. If you were charged, the amount has been refunded.';

  @override
  String get checkoutBookingClosedRefunded =>
      'This booking is no longer valid: your payment has been refunded.';

  @override
  String get checkoutBookingClosedRefundPending =>
      'This booking is no longer valid: your refund is being processed.';

  @override
  String get checkoutVerificationUnavailable =>
      'The payment can\'t be checked right now. If you were charged, your ticket will be confirmed automatically.';

  @override
  String get checkoutVerifyPayment => 'Check payment';

  @override
  String get checkoutPaymentUnverified =>
      'Your payment may have gone through but couldn\'t be checked yet. Don\'t pay again: tap \"Check payment\". If you were charged, your ticket will be confirmed automatically.';

  @override
  String get checkoutKonnectPending =>
      'Konnect hasn\'t confirmed this payment yet. If you\'ve paid, check it again in a moment; otherwise, resume it.';

  @override
  String get checkoutResumePayment => 'Resume payment';

  @override
  String get checkoutPreviousPending =>
      'A payment is already in progress for this event. Finish it or check it before starting another one.';

  @override
  String get checkoutAlreadyPaid =>
      'Your previous payment had gone through: here\'s your ticket. Nothing else was charged.';

  @override
  String get checkoutEventPast =>
      'This event has already started, so it can no longer be booked.';

  @override
  String get checkoutEventUnavailable =>
      'This event can\'t be booked right now.';

  @override
  String get checkoutInvalidOrder =>
      'Order rejected: check the ticket type, the quantity and the ticket holder\'s details.';

  @override
  String get checkoutStripeMissing =>
      'Stripe test key missing: check STRIPE_PUBLISHABLE_KEY (pk_test_…).';

  @override
  String get checkoutGatewayNotConfigured =>
      'This payment method isn\'t set up yet. Choose the other one: nothing was charged.';

  @override
  String get checkoutSecure =>
      'Your card details are entered at Stripe or Konnect, never in Sahra.';

  @override
  String get konnectTitle => 'Konnect payment';

  @override
  String get konnectVerify => 'I\'ve paid';

  @override
  String get konnectAbandonTitle => 'Abandon payment?';

  @override
  String get konnectAbandonBody => 'Your booking will be cancelled.';

  @override
  String get konnectAbandon => 'Abandon';

  @override
  String get konnectStay => 'Keep paying';

  @override
  String get konnectLoadError => 'Couldn\'t show the payment page.';

  @override
  String get konnectRefused =>
      'Payment declined. You can try again, with another card for example.';

  @override
  String get confirmationTitle => 'You\'re booked!';

  @override
  String get confirmationBody =>
      'Your ticket is ready. A confirmation notification is on its way to your phone.';

  @override
  String get confirmationPending => 'Payment received, issuing your ticket…';

  @override
  String get confirmationViewTickets => 'See my tickets';

  @override
  String get confirmationBackHome => 'Back to home';

  @override
  String bookingReference(String ref) {
    return 'Ref. $ref';
  }

  @override
  String get ticketsTitle => 'My tickets';

  @override
  String get ticketsUpcoming => 'Upcoming';

  @override
  String get ticketsPast => 'Past';

  @override
  String get ticketsCancelled => 'Cancelled';

  @override
  String get ticketsEmptyUpcomingTitle => 'No upcoming tickets';

  @override
  String get ticketsEmptyUpcomingBody => 'Your next night out is waiting.';

  @override
  String get ticketsEmptyPastTitle => 'No memories yet';

  @override
  String get ticketsEmptyPastBody =>
      'Events you\'ve attended will show up here.';

  @override
  String get ticketsEmptyCancelledTitle => 'No cancellations';

  @override
  String get ticketsEmptyCancelledBody =>
      'Cancelled or unpaid bookings will show up here.';

  @override
  String get ticketsExplore => 'Explore events';

  @override
  String get ticketsOfflineNote => 'Offline: tickets saved on this phone';

  @override
  String ticketCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tickets',
      one: '1 ticket',
      zero: 'No tickets',
    );
    return '$_temp0';
  }

  @override
  String get ticketDetailsTitle => 'My ticket';

  @override
  String get ticketShowAtEntrance => 'Show this QR code at the entrance';

  @override
  String get ticketQrLabel => 'Ticket QR code';

  @override
  String get ticketHolder => 'Holder';

  @override
  String get ticketTier => 'Category';

  @override
  String get ticketQuantity => 'Quantity';

  @override
  String ticketPaidWith(String gateway) {
    return 'Paid with $gateway';
  }

  @override
  String get ticketCancel => 'Cancel booking';

  @override
  String get ticketCancelTitle => 'Cancel this booking?';

  @override
  String get ticketCancelBody =>
      'Your seats will be released. Stripe payments are refunded automatically.';

  @override
  String get ticketCancelled => 'Booking cancelled.';

  @override
  String get ticketCancelTooLate =>
      'Bookings can\'t be cancelled less than 24 hours before the event.';

  @override
  String get ticketCancelUnavailable =>
      'This booking is no longer active, so it can\'t be cancelled.';

  @override
  String get ticketPaymentConfirmed =>
      'Payment verified: your ticket is confirmed.';

  @override
  String get ticketNotFound =>
      'Ticket not found. Connect to the internet to load it.';

  @override
  String get ticketNotOnAccount =>
      'This ticket doesn\'t exist or belongs to another account.';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusConfirmed => 'Confirmed';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get statusFailed => 'Payment failed';

  @override
  String get statusExpired => 'Expired';

  @override
  String get assistantTitle => 'Sahra assistant';

  @override
  String get assistantIntroTitle => 'What do you feel like doing?';

  @override
  String get assistantIntroBody =>
      'Describe what you\'re after and I\'ll suggest events from the catalogue.';

  @override
  String get assistantSuggestion1 => 'Something to do in Tunis this weekend?';

  @override
  String get assistantSuggestion2 => 'A concert under 50 DT';

  @override
  String get assistantSuggestion3 => 'An idea for a family evening';

  @override
  String get assistantInputHint => 'Write your message…';

  @override
  String get assistantSend => 'Send';

  @override
  String get assistantReset => 'New conversation';

  @override
  String get assistantThinking => 'The assistant is thinking…';

  @override
  String get assistantOffline => 'The assistant needs an internet connection.';

  @override
  String get assistantErrorNotEnabled =>
      'The assistant isn\'t set up on the server: Gemini key missing or rejected.';

  @override
  String get assistantErrorQuota => 'Usage limit reached. Try again later.';

  @override
  String get assistantError => 'The assistant couldn\'t answer.';

  @override
  String get assistantPoweredBy =>
      'Answers generated by Gemini: check the details before booking.';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileEdit => 'Edit profile';

  @override
  String get profileUpcoming => 'Upcoming';

  @override
  String get profileFavorites => 'Favourites';

  @override
  String get profileSpent => 'Spent';

  @override
  String get profileOrganizer => 'Organizer';

  @override
  String get editProfileTitle => 'Edit profile';

  @override
  String get cityLabel => 'City';

  @override
  String get profileSaved => 'Profile saved.';

  @override
  String get emailReadOnly => 'Email can\'t be changed.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsTestNotification => 'Send a test notification';

  @override
  String get settingsTestNotificationHint =>
      'It arrives in 5 seconds: put the app in the background to test.';

  @override
  String get settingsTestNotificationScheduled =>
      'Notification scheduled: it arrives in 5 seconds.';

  @override
  String get settingsTestNotificationNotDelivered =>
      'The notification didn\'t reach any device: allow notifications for Sahra, then sign in again.';

  @override
  String get settingsTestNotificationTooSoon =>
      'Please wait 30 seconds between two test notifications.';

  @override
  String get settingsAds => 'Ads';

  @override
  String get settingsTestAd => 'Show a test interstitial ad';

  @override
  String get settingsTestAdHint =>
      'Google (AdMob) test ad, no booking or payment needed.';

  @override
  String get settingsTestAdNotReady =>
      'The ad is still loading. Try again in a few seconds.';

  @override
  String get settingsOfflineData => 'Offline data';

  @override
  String settingsLastSync(String date) {
    return 'Catalogue synced on $date';
  }

  @override
  String get settingsNeverSynced => 'Catalogue never synced';

  @override
  String get settingsClearCache => 'Clear the catalogue cache';

  @override
  String get settingsCacheCleared => 'Catalogue cache cleared.';

  @override
  String get settingsAbout => 'About';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsMarkAllRead => 'Mark all as read';

  @override
  String get notificationsEmptyTitle => 'Nothing new';

  @override
  String get notificationsEmptyBody =>
      'Confirmations and reminders for your tickets will show up here.';

  @override
  String get notificationChannelName => 'Bookings';

  @override
  String get notificationChannelDescription =>
      'Booking confirmations and reminders for your events';

  @override
  String get favoritesTitle => 'My favourites';

  @override
  String get favoritesEmptyTitle => 'No favourites';

  @override
  String get favoritesEmptyBody =>
      'Tap the heart on an event to keep it here, even offline.';

  @override
  String get transactionsTitle => 'My payments';

  @override
  String get transactionsTotal => 'Total paid';

  @override
  String get transactionsEmptyTitle => 'No payments';

  @override
  String get transactionsEmptyBody =>
      'Every payment, successful or not, is recorded here.';

  @override
  String get txSucceeded => 'Succeeded';

  @override
  String get txFailed => 'Failed';

  @override
  String get txPending => 'In progress';

  @override
  String get txRefunded => 'Refunded';

  @override
  String get txRefundPending => 'Refund in progress';

  @override
  String get adminTitle => 'Organizer area';

  @override
  String get adminEvents => 'Events';

  @override
  String get adminBookings => 'Bookings';

  @override
  String get adminNewEvent => 'New event';

  @override
  String get adminImportDemo => 'Import the demo events';

  @override
  String get adminImportTitle => 'Import the demo events?';

  @override
  String get adminImportBody =>
      'Demo events missing from the catalogue are created.\n\nThose already past get a new, upcoming date: their sold seats are kept and tickets already bought follow that date.\n\nUpcoming events and the ones you created are not changed.';

  @override
  String get adminImportConfirm => 'Import';

  @override
  String adminImportDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count demo events created or rescheduled.',
      one: '1 demo event created or rescheduled.',
      zero: 'Nothing to import: all demo events are upcoming.',
    );
    return '$_temp0';
  }

  @override
  String get adminDeleteTitle => 'Delete this event?';

  @override
  String get adminDeleteBody => 'Tickets already sold stay valid.';

  @override
  String get adminDeleted => 'Event deleted.';

  @override
  String adminSold(int sold, int capacity) {
    return '$sold of $capacity sold';
  }

  @override
  String get adminEmptyTitle => 'No events';

  @override
  String get adminEmptyBody =>
      'Create an event or import the demo to fill the catalogue.';

  @override
  String get adminNoBookings => 'No bookings yet.';

  @override
  String get adminForbidden => 'Organizers only.';

  @override
  String get eventFormCreateTitle => 'New event';

  @override
  String get eventFormEditTitle => 'Edit event';

  @override
  String get eventFormTitleLabel => 'Title';

  @override
  String get eventFormDescriptionLabel => 'Description';

  @override
  String get eventFormTranslationsHint =>
      'French is required, English and Arabic are optional.';

  @override
  String get eventFormCategory => 'Category';

  @override
  String get eventFormVenue => 'Venue';

  @override
  String get eventFormDate => 'Date';

  @override
  String get eventFormTime => 'Time';

  @override
  String get eventFormImageUrl => 'Image (https link)';

  @override
  String get eventFormArtist => 'Artist (optional)';

  @override
  String get eventFormArtistHint => 'Name as it appears on Deezer';

  @override
  String get eventFormLatitude => 'Latitude';

  @override
  String get eventFormLongitude => 'Longitude';

  @override
  String get eventFormStandardPrice => 'Standard price (DT)';

  @override
  String get eventFormStandardCapacity => 'Standard seats';

  @override
  String get eventFormVipPrice => 'VIP price (DT, optional)';

  @override
  String get eventFormVipCapacity => 'VIP seats';

  @override
  String get eventFormFeatured => 'Feature this event';

  @override
  String get eventFormOrganizer => 'Organizer';

  @override
  String get eventFormSaved => 'Event saved.';

  @override
  String get eventFormPricing => 'Ticketing';

  @override
  String get eventFormLocation => 'Venue and date';

  @override
  String get eventFormMedia => 'Image and artist';

  @override
  String eventFormLanguageError(String language, String error) {
    return '$language tab: $error';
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
