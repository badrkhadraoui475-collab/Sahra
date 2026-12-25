import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/booking.dart';
import '../models/event.dart';
import '../models/payment_transaction.dart';
import '../models/weather.dart';

/// Libellés traduits des valeurs métier.
extension SahraLabels on AppLocalizations {
  String category(EventCategory category) => switch (category) {
    EventCategory.concert => categoryConcert,
    EventCategory.festival => categoryFestival,
    EventCategory.theatre => categoryTheatre,
    EventCategory.sport => categorySport,
    EventCategory.conference => categoryConference,
    EventCategory.comedy => categoryComedy,
  };

  String tier(String tierId) =>
      tierId == TicketTier.vip ? tierVip : tierStandard;

  String bookingStatus(BookingStatus status) => switch (status) {
    BookingStatus.pending => statusPending,
    BookingStatus.confirmed => statusConfirmed,
    BookingStatus.cancelled => statusCancelled,
    BookingStatus.failed => statusFailed,
    BookingStatus.expired => statusExpired,
  };

  String transactionStatus(TransactionStatus status) => switch (status) {
    TransactionStatus.pending => txPending,
    TransactionStatus.succeeded => txSucceeded,
    TransactionStatus.failed => txFailed,
    TransactionStatus.refunded => txRefunded,
    TransactionStatus.refundPending => txRefundPending,
  };

  String weather(WeatherKind kind) => switch (kind) {
    WeatherKind.clear => weatherClear,
    WeatherKind.partlyCloudy => weatherPartlyCloudy,
    WeatherKind.cloudy => weatherCloudy,
    WeatherKind.fog => weatherFog,
    WeatherKind.drizzle => weatherDrizzle,
    WeatherKind.rain => weatherRainLabel,
    WeatherKind.snow => weatherSnow,
    WeatherKind.storm => weatherStorm,
  };

  String languageName(String code) => switch (code) {
    'en' => langEn,
    'ar' => langAr,
    _ => langFr,
  };
}

IconData categoryIcon(EventCategory category) => switch (category) {
  EventCategory.concert => Icons.music_note_rounded,
  EventCategory.festival => Icons.celebration_rounded,
  EventCategory.theatre => Icons.theater_comedy_rounded,
  EventCategory.sport => Icons.sports_soccer_rounded,
  EventCategory.conference => Icons.mic_external_on_rounded,
  EventCategory.comedy => Icons.sentiment_very_satisfied_rounded,
};

IconData weatherIcon(WeatherKind kind) => switch (kind) {
  WeatherKind.clear => Icons.wb_sunny_rounded,
  WeatherKind.partlyCloudy => Icons.wb_cloudy_outlined,
  WeatherKind.cloudy => Icons.cloud_rounded,
  WeatherKind.fog => Icons.foggy,
  WeatherKind.drizzle => Icons.grain_rounded,
  WeatherKind.rain => Icons.water_drop_rounded,
  WeatherKind.snow => Icons.ac_unit_rounded,
  WeatherKind.storm => Icons.thunderstorm_rounded,
};
