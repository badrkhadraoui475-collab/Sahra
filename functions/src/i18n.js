/** Textes des notifications push, dans la langue enregistrée par l'utilisateur. */
const { normalizeLanguage } = require('./helpers');

function tickets(count, language) {
  if (language === 'ar') {
    if (count === 1) return 'تذكرة واحدة';
    if (count === 2) return 'تذكرتان';
    if (count >= 3 && count <= 10) return `${count} تذاكر`;
    return `${count} تذكرة`;
  }
  if (language === 'en') return count === 1 ? '1 ticket' : `${count} tickets`;
  return count === 1 ? '1 billet' : `${count} billets`;
}

/** Date à l'heure de Tunis, sur 24 heures comme dans l'application. */
function formatDate(date, language) {
  if (!date) return '';
  const locale = language === 'ar' ? 'ar-TN' : language;
  return new Intl.DateTimeFormat(locale, {
    dateStyle: 'medium',
    timeStyle: 'short',
    hourCycle: 'h23',
    timeZone: 'Africa/Tunis',
  }).format(date);
}

function formatTime(date, language) {
  if (!date) return '';
  const locale = language === 'ar' ? 'ar-TN' : language;
  return new Intl.DateTimeFormat(locale, {
    timeStyle: 'short',
    hourCycle: 'h23',
    timeZone: 'Africa/Tunis',
  }).format(date);
}

/**
 * Titre ou lieu à insérer dans une phrase. Sans traduction, il peut être dans
 * l'autre écriture : isolé (FSI … PDI), il garde sa ponctuation finale à sa
 * place, et un message arabe qui commence par lui se lit de droite à gauche.
 */
function isolate(text, language) {
  const otherScript = language === 'ar' ? /\p{Script=Latin}/u : /\p{Script=Arabic}/u;
  return otherScript.test(text ?? '') ? `\u2068${text}\u2069` : text;
}

const MESSAGES = {
  booking_confirmed: {
    fr: (p) => ({
      title: 'Réservation confirmée',
      body: `${tickets(p.quantity, 'fr')} pour « ${p.event} » le ${formatDate(p.date, 'fr')}. Votre QR code est prêt.`,
    }),
    en: (p) => ({
      title: 'Booking confirmed',
      body: `${tickets(p.quantity, 'en')} for "${p.event}" on ${formatDate(p.date, 'en')}. Your QR code is ready.`,
    }),
    ar: (p) => ({
      title: 'تم تأكيد الحجز',
      body: `${tickets(p.quantity, 'ar')} لـ«${p.event}» يوم ${formatDate(p.date, 'ar')}. رمز QR جاهز.`,
    }),
  },
  booking_cancelled: {
    fr: (p) => ({
      title: 'Réservation annulée',
      body: `Votre réservation pour « ${p.event} » est annulée.${p.refunded ? ' Le remboursement est en cours.' : ''}`,
    }),
    en: (p) => ({
      title: 'Booking cancelled',
      body: `Your booking for "${p.event}" has been cancelled.${p.refunded ? ' Your refund is on its way.' : ''}`,
    }),
    ar: (p) => ({
      title: 'تم إلغاء الحجز',
      body: `تم إلغاء حجزك لـ«${p.event}».${p.refunded ? ' عملية الاسترجاع جارية.' : ''}`,
    }),
  },
  event_reminder: {
    fr: (p) => ({
      title: "C'est demain !",
      body: `« ${p.event} » commence demain à ${formatTime(p.date, 'fr')} (${p.venue}). Votre billet reste disponible hors ligne.`,
    }),
    en: (p) => ({
      title: "It's tomorrow!",
      body: `"${p.event}" starts tomorrow at ${formatTime(p.date, 'en')} (${p.venue}). Your ticket is available offline.`,
    }),
    ar: (p) => ({
      title: 'الموعد غدًا!',
      body: `«${p.event}» تبدأ غدًا على الساعة ${formatTime(p.date, 'ar')} (${p.venue}). تذكرتك متاحة دون اتصال.`,
    }),
  },
  test: {
    fr: () => ({
      title: 'Notification de test',
      body: 'Tout fonctionne : les notifications Sahra arrivent bien sur ce téléphone.',
    }),
    en: () => ({
      title: 'Test notification',
      body: 'All good: Sahra notifications reach this phone.',
    }),
    ar: () => ({
      title: 'إشعار تجريبي',
      body: 'كل شيء يعمل: إشعارات سهرة تصل إلى هذا الهاتف.',
    }),
  },
};

function message(type, language, params = {}) {
  const templates = MESSAGES[type] || MESSAGES.test;
  const locale = normalizeLanguage(language);
  return templates[locale]({
    ...params,
    event: isolate(params.event, locale),
    venue: isolate(params.venue, locale),
  });
}

module.exports = { message, tickets };
