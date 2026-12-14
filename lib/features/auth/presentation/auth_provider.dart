import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/user_model.dart';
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

  void logout() {
    state = null;
  }
}

final authProvider = NotifierProvider<AuthNotifier, UserModel?>(
  AuthNotifier.new,
);
