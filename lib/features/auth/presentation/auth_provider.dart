import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/user_model.dart';
import '../../../core/network/api_client.dart';
import '../../../core/services/mock_data_service.dart';

class AuthNotifier extends Notifier<UserModel?> {
  @override
  UserModel? build() => null;

  void loginAsRole(UserRole role) {
    final users = ref.read(mockUsersProvider);
    state = users.firstWhere(
      (u) => u.role == role,
      orElse: () => users.first,
    );
  }

  Future<String?> loginWithCredentials(String email, String password) async {
    try {
      final response = await ApiClient.dio.post(
        '/users/login',
        data: {'email': email, 'password': password},
      );
      state = UserModel.fromJson(response.data as Map<String, dynamic>);
      return null;
    } catch (_) {
      return 'Email atau password salah (atau server API belum aktif).';
    }
  }

  Future<String?> registerUser({
    required String name,
    required String email,
    required String password,
    required UserRole role,
    String? phone,
    String? address,
    String? storeName,
  }) async {
    try {
      final response = await ApiClient.dio.post(
        '/users/register',
        data: {
          'name': name,
          'email': email,
          'password': password,
          'role': role.name,
          'phone': phone,
          'address': address,
          'store_name': storeName,
        },
      );
      state = UserModel.fromJson(response.data as Map<String, dynamic>);
      return null;
    } catch (e) {
      return 'Gagal menyimpan ke database MySQL: $e';
    }
  }

  void updateProfile({
    required String name,
    String? phone,
    String? address,
  }) {
    final current = state;
    if (current == null) return;
    state = current.copyWith(
      name: name,
      phone: phone,
      address: address,
    );
  }

  void logout() {
    state = null;
  }
}

final authProvider = NotifierProvider<AuthNotifier, UserModel?>(
  AuthNotifier.new,
);
