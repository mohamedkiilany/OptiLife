class ApiConstants {
  ApiConstants._();
  static const String baseUrl =
      'https://approaches-lights-environment-stream.trycloudflare.com/';
  static const String gradioCallPrefix = '/gradio_api/call';

  static const String generatePlan = 'generate_plan';
  static const String workout = 'workout';
  static const String chat = 'chat';

  static String callEndpoint(String endpoint) => '$gradioCallPrefix/$endpoint';
  static String eventEndpoint(String endpoint, String eventId) =>
      '$gradioCallPrefix/$endpoint/$eventId';
}
