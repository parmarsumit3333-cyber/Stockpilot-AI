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
        title: json['title'] as String? ?? 'Unknown',
        signal: json['signal'] as String? ?? 'WAIT',
        summary: json['summary'] as String? ?? '',
        timestampUtc: json['timestampUtc'] as String? ?? '',
        isDemo: json['isDemo'] as bool? ?? true,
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
            headers: {'Accept': 'application/json'},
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
    final rawItems = data is Map<String, dynamic>
        ? (data['items'] as List<dynamic>? ?? const [])
        : const <dynamic>[];

    return rawItems
        .whereType>()
        .map(StockCardDto.fromJson)
        .toList();
  }
}
