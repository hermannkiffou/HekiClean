import '../../../../core/network/api_client.dart';

/// Enregistrement des appareils auprès du backend pour les notifications push.
abstract class NotificationDevicesDataSource {
  Future<void> register({required String token, required String platform});

  Future<void> unregister(String token);
}

class NotificationDevicesRemoteDataSource
    implements NotificationDevicesDataSource {
  const NotificationDevicesRemoteDataSource(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<void> register({
    required String token,
    required String platform,
  }) async {
    await _apiClient.postJson(
      '/notifications/devices',
      authenticated: true,
      body: {'token': token, 'platform': platform},
    );
  }

  @override
  Future<void> unregister(String token) async {
    await _apiClient.delete(
      '/notifications/devices',
      authenticated: true,
      body: {'token': token},
    );
  }
}
