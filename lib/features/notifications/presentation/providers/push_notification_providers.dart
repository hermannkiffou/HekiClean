import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/datasources/notification_devices_data_source.dart';
import '../../data/push_notification_service.dart';

final notificationDevicesDataSourceProvider =
    Provider<NotificationDevicesDataSource>(
      (ref) =>
          NotificationDevicesRemoteDataSource(ref.watch(apiClientProvider)),
    );

final pushNotificationServiceProvider = Provider<PushNotificationService>((
  ref,
) {
  final service = PushNotificationService(
    ref.watch(notificationDevicesDataSourceProvider),
  );
  ref.onDispose(service.dispose);
  return service;
});
