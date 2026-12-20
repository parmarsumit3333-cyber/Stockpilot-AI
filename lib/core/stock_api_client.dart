import 'package:dio/dio.dart';

class StockCardDto {
  const StockCardDto({
    required this.title,
    required this.signal,
    required this.summary,
    required this.timestampUtc,
    required this.isDemo,
  });

  final String title;
  final String signal;
  final String summary;
  final String timestampUtc;
  final bool isDemo;

  factory StockCardDto.fromJson(Map<String, dynamic> json) => StockCardDto(
        title: (json['title'] ?? 'Unknown').toString(),
        signal: (json['signal'] ?? 'WAIT').toString(),
        summary: (json['summary'] ?? '').toString(),
        timestampUtc: (json['timestampUtc'] ?? '').toString(),
        isDemo: json['isDemo'] == true,
      );
}

class StockApiClient {
  StockApiClient({
    required String baseUrl,
    String? bearerToken,
  }) : _dio = Dio(
          BaseOptions(
            baseUrl: baseUrl.endsWith('/') ? baseUrl : '$baseUrl/',
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 20),
            headers: const {'Accept': 'application/json'},
          ),
        ) {
    if (bearerToken != null && bearerToken.isNotEmpty) {
      _dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            options.headers['Authorization'] = 'Bearer $bearerToken';
            handler.next(options);
          },
        ),
      );
    }
  }

  final Dio _dio;

  Future<bool> isHealthy() async {
    try {
      final res = await _dio.get('health');
      return res.statusCode == 200;
    } on DioException {
      return false;
    }
  }

  Future<List<StockCardDto>> fetchFeed(String tab) async {
    final res = await _dio.get(
      'api/v1/feed',
      queryParameters: {'tab': tab},
    );
    final data = res.data;
    if (data is! Map) {
      return const [];
    }
    final rawItems = data['items'];
    if (rawItems is! List) {
      return const [];
    }
    return rawItems
        .where((e) => e is Map)
        .map((e) => StockCardDto.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }
}
