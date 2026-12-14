import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/user_model.dart';
import '../../../core/services/app_state_provider.dart';

class AuthNotifier extends Notifier<UserModel?> {
  @override
  UserModel? build() => null;

  void loginAsRole(UserRole role) {
    final users = ref.read(usersProvider);
    final selected = users.firstWhere(
      (u) => u.role == role,
      orElse: () => users.first,
    );
    state = selected;
    ref.read(activityLogProvider.notifier).addLog(
          LogLevel.info,
          'AUTH',
          'Quick login sebagai ${selected.role.name} (${selected.email})',
        );
  }

  String? loginWithCredentials(String email, String password) {
    final users = ref.read(usersProvider);
    final matched = users.where(
      (u) => u.email.toLowerCase() == email.trim().toLowerCase(),
    );
    if (matched.isEmpty) {
      return 'Email tidak terdaftar.';
    }
    final user = matched.first;
    if (user.password != password) {
      return 'Password salah.';
    }
    state = user;
    ref.read(activityLogProvider.notifier).addLog(
          LogLevel.info,
          'AUTH',
          'Login berhasil: ${user.email} (${user.role.name})',
        );
    return null;
  }

  String? register({
    required String name,
    required String email,
    required String phone,
    required String address,
    required String password,
  }) {
    final users = ref.read(usersProvider);
    final exists = users.any(
      (u) => u.email.toLowerCase() == email.trim().toLowerCase(),
    );
    if (exists) {
      return 'Email sudah digunakan.';
    }
    final newUser = UserModel(
      id: 'user-${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      email: email.trim(),
      role: UserRole.user,
      phone: phone.trim(),
      address: address.trim(),
      password: password,
      latitude: -7.9553,
      longitude: 112.6145,
    );
    ref.read(usersProvider.notifier).addUser(newUser);
    state = newUser;
    ref.read(activityLogProvider.notifier).addLog(
          LogLevel.action,
          'REGISTER',
          'Akun baru terdaftar: ${newUser.email}',
        );
    return null;
  }

  void logout() {
    final current = state;
    if (current != null) {
      ref.read(activityLogProvider.notifier).addLog(
            LogLevel.info,
            'AUTH',
            'Logout: ${current.email}',
          );
    }
    state = null;
  }
}

final authProvider = NotifierProvider<AuthNotifier, UserModel?>(
  AuthNotifier.new,
);
