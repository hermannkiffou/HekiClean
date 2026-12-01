import '../../../../core/error/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/address.dart';
import '../../domain/entities/payment_method.dart';
import '../../domain/entities/time_slot.dart';

abstract class CheckoutDataSource {
  Future<List<Address>> fetchAddresses();

  Future<Address> createAddress({
    required String label,
    required String details,
  });

  Future<List<TimeSlot>> fetchTimeSlots();

  Future<List<PaymentMethod>> fetchPaymentMethods();
}

class CheckoutRemoteDataSource implements CheckoutDataSource {
  const CheckoutRemoteDataSource(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<List<Address>> fetchAddresses() async {
    final response = await _apiClient.getJson(
      '/addresses',
      authenticated: true,
    );
    if (response is! List) {
      throw const AppException(
        'Réponse inattendue du serveur pour les adresses.',
      );
    }
    return response
        .map((entry) {
          final json = _asJson(entry);
          return Address(
            id: _string(json['id'], 'id'),
            label: _string(json['label'], 'label'),
            details: _string(json['details'], 'details'),
            isDefault: json['isDefault'] == true,
          );
        })
        .toList(growable: false);
  }

  @override
  Future<Address> createAddress({
    required String label,
    required String details,
  }) async {
    final response = await _apiClient.postJson(
      '/addresses',
      authenticated: true,
      body: {'label': label, 'details': details},
    );
    return Address(
      id: _string(response['id'], 'id'),
      label: _string(response['label'], 'label'),
      details: _string(response['details'], 'details'),
      isDefault: response['isDefault'] == true,
    );
  }

  @override
  Future<List<TimeSlot>> fetchTimeSlots() async => const [
    TimeSlot('08h - 10h'),
    TimeSlot('10h - 12h'),
    TimeSlot('14h - 16h'),
    TimeSlot('16h - 18h'),
  ];

  @override
  Future<List<PaymentMethod>> fetchPaymentMethods() async => const [
    PaymentMethod(
      id: 'om',
      label: 'Orange Money',
      kind: PaymentKind.mobileMoney,
    ),
    PaymentMethod(
      id: 'momo',
      label: 'MTN Mobile Money',
      kind: PaymentKind.mobileMoney,
    ),
    PaymentMethod(id: 'wave', label: 'Wave', kind: PaymentKind.mobileMoney),
    PaymentMethod(
      id: 'cash-pickup',
      label: 'Espèces au ramassage',
      kind: PaymentKind.cash,
    ),
    PaymentMethod(
      id: 'cash',
      label: 'Espèces à la livraison',
      kind: PaymentKind.cash,
    ),
  ];

  Map<String, dynamic> _asJson(Object? value) {
    if (value is Map<String, dynamic>) return value;
    throw const AppException('Réponse d’adresse invalide.');
  }

  String _string(Object? value, String field) {
    if (value is String && value.isNotEmpty) return value;
    throw AppException('Champ "$field" invalide dans la réponse.');
  }
}
