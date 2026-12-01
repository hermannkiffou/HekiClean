import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../error/app_exception.dart';

class ApiClient {
  factory ApiClient({
    required http.Client client,
    required Future<String?> Function() readAccessToken,
    required String baseUrl,
  }) => ApiClient._(
    client,
    readAccessToken,
    baseUrl.replaceFirst(RegExp(r'/+$'), ''),
  );

  ApiClient._(this._client, this._readAccessToken, this._baseUrl);

  final http.Client _client;
  final Future<String?> Function() _readAccessToken;
  final String _baseUrl;

  Future<Object?> getJson(String path, {bool authenticated = false}) async {
    final headers = <String, String>{'Accept': 'application/json'};
    if (authenticated) {
      final token = await _readAccessToken();
      if (token == null || token.isEmpty) {
        throw const AppException(
          'Votre session a expiré. Veuillez vous reconnecter.',
        );
      }
      headers['Authorization'] = 'Bearer $token';
    }

    final response = await _send(
      () => _client.get(Uri.parse('$_baseUrl$path'), headers: headers),
    );
    return _decode(response);
  }

  Future<Map<String, dynamic>> postJson(
    String path, {
    required Map<String, Object?> body,
    bool authenticated = false,
  }) async {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json; charset=utf-8',
    };
    if (authenticated) {
      final token = await _readAccessToken();
      if (token == null || token.isEmpty) {
        throw const AppException(
          'Votre session a expiré. Veuillez vous reconnecter.',
        );
      }
      headers['Authorization'] = 'Bearer $token';
    }

    final response = await _send(
      () => _client.post(
        Uri.parse('$_baseUrl$path'),
        headers: headers,
        body: jsonEncode(body),
      ),
    );
    final decoded = _decode(response);
    if (decoded is Map<String, dynamic>) return decoded;
    throw const AppException('Réponse inattendue du serveur.');
  }

  Future<Map<String, dynamic>> patchJson(
    String path, {
    required Map<String, Object?> body,
    bool authenticated = false,
  }) async {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json; charset=utf-8',
    };
    if (authenticated) {
      final token = await _readAccessToken();
      if (token == null || token.isEmpty) {
        throw const AppException(
          'Votre session a expiré. Veuillez vous reconnecter.',
        );
      }
      headers['Authorization'] = 'Bearer $token';
    }
    final response = await _send(
      () => _client.patch(
        Uri.parse('$_baseUrl$path'),
        headers: headers,
        body: jsonEncode(body),
      ),
    );
    final decoded = _decode(response);
    if (decoded is Map<String, dynamic>) return decoded;
    throw const AppException('Réponse inattendue du serveur.');
  }

  Future<Map<String, dynamic>> putJson(
    String path, {
    required Map<String, Object?> body,
    bool authenticated = false,
  }) async {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json; charset=utf-8',
    };
    if (authenticated) {
      final token = await _readAccessToken();
      if (token == null || token.isEmpty) {
        throw const AppException(
          'Votre session a expiré. Veuillez vous reconnecter.',
        );
      }
      headers['Authorization'] = 'Bearer $token';
    }
    final response = await _send(
      () => _client.put(
        Uri.parse('$_baseUrl$path'),
        headers: headers,
        body: jsonEncode(body),
      ),
    );
    final decoded = _decode(response);
    if (decoded is Map<String, dynamic>) return decoded;
    throw const AppException('Réponse inattendue du serveur.');
  }

  Future<void> post(String path, {bool authenticated = false}) async {
    final headers = <String, String>{'Accept': 'application/json'};
    if (authenticated) {
      final token = await _readAccessToken();
      if (token == null || token.isEmpty) {
        throw const AppException(
          'Votre session a expiré. Veuillez vous reconnecter.',
        );
      }
      headers['Authorization'] = 'Bearer $token';
    }
    final response = await _send(
      () => _client.post(Uri.parse('$_baseUrl$path'), headers: headers),
    );
    _decode(response);
  }

  Future<void> delete(
    String path, {
    Map<String, Object?>? body,
    bool authenticated = false,
  }) async {
    final headers = <String, String>{'Accept': 'application/json'};
    if (body != null) {
      headers['Content-Type'] = 'application/json; charset=utf-8';
    }
    if (authenticated) {
      final token = await _readAccessToken();
      if (token == null || token.isEmpty) {
        throw const AppException(
          'Votre session a expiré. Veuillez vous reconnecter.',
        );
      }
      headers['Authorization'] = 'Bearer $token';
    }
    final response = await _send(
      () => _client.delete(
        Uri.parse('$_baseUrl$path'),
        headers: headers,
        body: body == null ? null : jsonEncode(body),
      ),
    );
    _decode(response);
  }

  Future<http.Response> _send(Future<http.Response> Function() request) async {
    try {
      // Render gratuit endort le service après 15 min d'inactivité et la base
      // Neon se réveille aussi : le premier appel peut dépasser 90 s. On laisse
      // donc 2 min pour éviter les faux timeouts au démarrage.
      final response = await request().timeout(const Duration(seconds: 120));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw AppException(_errorMessage(response));
      }
      return response;
    } on TimeoutException {
      throw const AppException(
        'Le serveur met trop de temps à répondre. '
        'Il sort peut-être de veille : patientez une minute puis réessayez.',
      );
    } on http.ClientException {
      throw const AppException(
        'Impossible de joindre le serveur. Vérifiez votre connexion.',
      );
    }
  }

  Object? _decode(http.Response response) {
    if (response.bodyBytes.isEmpty) return null;
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw const AppException('Réponse invalide du serveur.');
    }
  }

  String _errorMessage(http.Response response) {
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, dynamic> && decoded['message'] is String) {
        return decoded['message'] as String;
      }
    } on FormatException {
      // Les réponses d'erreur de Spring Security peuvent être du texte brut.
    }
    return switch (response.statusCode) {
      401 => 'Votre session n’est plus valide. Veuillez vous reconnecter.',
      409 => 'Un compte existe déjà avec ce numéro de téléphone.',
      _ => 'Une erreur est survenue. Réessayez plus tard.',
    };
  }
}
