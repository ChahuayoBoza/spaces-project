/// Error de dominio para fallos de API (parseable desde [DioException] o body JSON).
class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.fieldErrors,
  });

  final String message;
  final int? statusCode;
  final Map<String, List<String>>? fieldErrors;

  @override
  String toString() => 'ApiException($statusCode): $message';
}
