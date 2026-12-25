/**
 * Erreur métier renvoyée au client sous la forme `{ error, message, ...data }`.
 * `data` : ce dont l'application a besoin pour réagir (réservation d'un
 * paiement déjà en cours…), jamais la réponse brute d'une passerelle.
 */
class ApiError extends Error {
  constructor(status, code, message, data) {
    super(message || code);
    this.status = status;
    this.code = code;
    this.data = data;
  }
}

module.exports = { ApiError };
