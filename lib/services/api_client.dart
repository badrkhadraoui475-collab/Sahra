import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

import '../core/config/app_config.dart';

enum ApiErrorType {
  network,
  timeout,
  unauthorized,
  forbidden,
  notFound,
  conflict,
  badRequest,
  server,
  cancelled,
  unknown,
}

/// Erreur renvoyée par notre API REST (Cloud Functions).
///
/// Le serveur répond `{"error": "code", "message": "…"}` ; [serverCode]
/// permet d'afficher un message précis (ex. `sold_out`).
class ApiException implements Exception {
  const ApiException(
    this.type, {
    this.statusCode,
    this.serverCode,
    this.message,
    this.data = const {},
  });

  final ApiErrorType type;
  final int? statusCode;
  final String? serverCode;
  final String? message;

  /// Corps de la réponse : certaines erreurs y ajoutent de quoi réagir (la
  /// réservation d'un paiement déjà en cours, pour `/bookings/checkout`).
  final Map<String, dynamic> data;

  factory ApiException.fromDio(DioException error) {
    final status = error.response?.statusCode;
    final body = error.response?.data;
    final data = body is Map<String, dynamic>
        ? body
        : const <String, dynamic>{};
    // Une réponse qui ne vient pas de notre API (proxy, infrastructure de
    // Google) peut avoir un `error` qui n'est pas un texte.
    final code = data['error'];
    final message = data['message'];
    final type = switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => ApiErrorType.timeout,
      DioExceptionType.connectionError => ApiErrorType.network,
      DioExceptionType.cancel => ApiErrorType.cancelled,
      DioExceptionType.badResponse => _fromStatus(status),
      _ =>
        error.error is SocketException
            ? ApiErrorType.network
            : ApiErrorType.unknown,
    };
    return ApiException(
      type,
      statusCode: status,
      serverCode: code is String ? code : null,
      message: message is String ? message : null,
      data: data,
    );
  }

  static ApiErrorType _fromStatus(int? status) {
    if (status == null) return ApiErrorType.unknown;
    if (status == 400 || status == 422) return ApiErrorType.badRequest;
    if (status == 401) return ApiErrorType.unauthorized;
    if (status == 403) return ApiErrorType.forbidden;
    if (status == 404) return ApiErrorType.notFound;
    if (status == 409) return ApiErrorType.conflict;
    if (status >= 500) return ApiErrorType.server;
    return ApiErrorType.unknown;
  }

  @override
  String toString() =>
      'ApiException($type, status: $statusCode, code: $serverCode, $message)';
}

/// Client HTTP (dio) de notre API REST.
///
/// Un intercepteur ajoute le jeton Firebase (`Authorization: Bearer …`)
/// vérifié côté serveur, et la langue pour les messages traduits.
class ApiClient {
  ApiClient({FirebaseAuth? auth, Dio? dio})
    : _auth = auth ?? FirebaseAuth.instance,
      dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: AppConfig.apiBaseUrl,
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 45),
              contentType: Headers.jsonContentType,
              responseType: ResponseType.json,
            ),
          ) {
    this.dio.interceptors.add(
      QueuedInterceptorsWrapper(
        onRequest: (options, handler) async {
          final user = _auth.currentUser;
          if (user != null) {
            final token = await user.getIdToken();
            options.headers['Authorization'] = 'Bearer $token';
          }
          options.headers['Accept-Language'] = (Intl.defaultLocale ?? 'fr')
              .split('_')
              .first;
          handler.next(options);
        },
      ),
    );
  }

  final FirebaseAuth _auth;
  final Dio dio;

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? query,
  }) =>
      _send(() => dio.get<Map<String, dynamic>>(path, queryParameters: query));

  Future<Map<String, dynamic>> post(
    String path, [
    Map<String, dynamic>? body,
  ]) =>
      _send(() => dio.post<Map<String, dynamic>>(path, data: body ?? const {}));

  /// `POST` dont la réponse arrive morceau par morceau (Server-Sent Events) :
  /// émet l'objet JSON de chaque ligne `data: {…}`. Se désabonner coupe la
  /// connexion.
  Stream<Map<String, dynamic>> postStream(
    String path,
    Map<String, dynamic> body,
  ) async* {
    final cancelToken = CancelToken();
    try {
      final response = await dio.post<ResponseBody>(
        path,
        data: body,
        options: Options(responseType: ResponseType.stream),
        cancelToken: cancelToken,
      );
      final lines = response.data!.stream
          .cast<List<int>>()
          .transform(utf8.decoder)
          .transform(const LineSplitter());
      await for (final line in lines) {
        if (!line.startsWith('data:')) continue;
        yield jsonDecode(line.substring('data:'.length))
            as Map<String, dynamic>;
      }
    } on DioException catch (error) {
      throw ApiException.fromDio(await _withJsonBody(error));
    } on IOException {
      // Connexion coupée au milieu de la réponse.
      throw const ApiException(ApiErrorType.network);
    } finally {
      cancelToken.cancel();
    }
  }

  /// Pour une réponse en flux, le corps d'une erreur arrive lui aussi en flux :
  /// il est relu en JSON pour garder le code du serveur.
  static Future<DioException> _withJsonBody(DioException error) async {
    final response = error.response;
    final body = response?.data;
    if (response == null || body is! ResponseBody) return error;
    Object? data;
    try {
      data = jsonDecode(await utf8.decodeStream(body.stream));
    } catch (_) {
      // Pas du JSON (page d'erreur de l'infrastructure) : le statut suffit.
    }
    return error.copyWith(
      response: Response<Object?>(
        requestOptions: response.requestOptions,
        statusCode: response.statusCode,
        data: data,
      ),
    );
  }

  Future<Map<String, dynamic>> _send(
    Future<Response<Map<String, dynamic>>> Function() request,
  ) async {
    try {
      final response = await request();
      return response.data ?? const {};
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}
