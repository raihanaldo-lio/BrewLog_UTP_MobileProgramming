import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/constants.dart';
import '../models/coffee.dart';

enum ApiErrorType { network, timeout, server, parse, empty }

class ApiException implements Exception {
  const ApiException(this.type, this.message, {this.statusCode});

  final ApiErrorType type;
  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

/// Talks to the public coffee API. Contains NO UI and NO fallback data;
/// failures are reported as [ApiException] so callers can decide what to do.
///
/// NOTE: no `dart:io` here - it is not available on Flutter Web.
class CoffeeApiService {
  CoffeeApiService({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = baseUrl ?? ApiConfig.baseUrl;

  final http.Client _client;
  final String _baseUrl;

  Future<List<Coffee>> fetchCategory(CoffeeCategory category) async {
    final uri = Uri.parse('$_baseUrl/${category.apiPath}');

    final http.Response response;
    try {
      response = await _client
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(ApiConfig.timeout);
    } on TimeoutException {
      throw ApiException(
        ApiErrorType.timeout,
        'The coffee API took too long to respond (${category.label}).',
      );
    } on http.ClientException {
      // On Flutter Web this is also what a CORS block looks like.
      throw ApiException(
        ApiErrorType.network,
        'Could not reach the coffee API (${category.label}). '
        'Check your connection - or the browser blocked the request (CORS).',
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        ApiErrorType.server,
        'The coffee API answered with HTTP ${response.statusCode} (${category.label}).',
        statusCode: response.statusCode,
      );
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw ApiException(
        ApiErrorType.parse,
        'The coffee API returned data that is not valid JSON (${category.label}).',
      );
    }

    if (decoded is! List) {
      throw ApiException(
        ApiErrorType.parse,
        'Unexpected response shape from the coffee API (${category.label}).',
      );
    }

    return _parseList(decoded, category);
  }

  /// Parses a list of API items; malformed items are skipped.
  List<Coffee> _parseList(List<dynamic> decoded, CoffeeCategory category) {
    final seen = <String>{};
    final coffees = <Coffee>[];
    for (final item in decoded) {
      if (item is! Map) continue;
      try {
        final coffee = Coffee.fromApi(
          Map<String, dynamic>.from(item),
          category,
        );
        if (seen.add(coffee.id)) coffees.add(coffee);
      } on FormatException {
        // Skip malformed items instead of failing the whole list.
        continue;
      }
    }
    return coffees;
  }

  /// Reads the whole BREWLOG dataset (a single JSON object
  /// with `hot` and `iced` lists). Throws [ApiException] on any failure.
  Future<Map<CoffeeCategory, List<Coffee>>> fetchDataset() async {
    final uri = Uri.parse(ApiConfig.datasetUrl);

    final http.Response response;
    try {
      response = await _client.get(uri).timeout(ApiConfig.timeout);
    } on TimeoutException {
      throw const ApiException(
        ApiErrorType.timeout,
        'The BREWLOG dataset took too long to respond.',
      );
    } on http.ClientException {
      throw const ApiException(
        ApiErrorType.network,
        'Could not reach the BREWLOG dataset (offline, blocked, or CORS).',
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        ApiErrorType.server,
        'The BREWLOG dataset answered with HTTP ${response.statusCode}.',
        statusCode: response.statusCode,
      );
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw const ApiException(
        ApiErrorType.parse,
        'The BREWLOG dataset is not valid JSON.',
      );
    }
    if (decoded is! Map) {
      throw const ApiException(
        ApiErrorType.parse,
        'The BREWLOG dataset has an unexpected shape.',
      );
    }

    final result = <CoffeeCategory, List<Coffee>>{};
    for (final category in CoffeeCategory.values) {
      final list = decoded[category.apiPath];
      result[category] = list is List ? _parseList(list, category) : <Coffee>[];
    }
    return result;
  }

  void dispose() => _client.close();
}
