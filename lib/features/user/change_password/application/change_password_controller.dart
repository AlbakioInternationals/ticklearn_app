import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ticklearn_app/core/auth/auth_provider.dart';
import 'package:ticklearn_app/features/user/change_password/data/change_password_remote_data_source.dart';
import 'package:ticklearn_app/features/user/change_password/data/change_password_repository.dart';

// State
class ChangePasswordState {
  final bool isLoading;
  final String? error;
  final String? successMessage;

  ChangePasswordState({
    this.isLoading = false,
    this.error,
    this.successMessage,
  });

  ChangePasswordState copyWith({
    bool? isLoading,
    String? error,
    String? successMessage,
  }) {
    return ChangePasswordState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      successMessage: successMessage,
    );
  }
}

// Controller
class ChangePasswordController extends StateNotifier<ChangePasswordState> {
  ChangePasswordController(this._repository) : super(ChangePasswordState());

  final ChangePasswordRepository _repository;

  Future<bool> changePassword({
    required String email,
    required String oldPassword,
    required String newPassword,
  }) async {
    state = state.copyWith(isLoading: true, error: null, successMessage: null);

    try {
      final result = await _repository.changePassword(
        email: email,
        oldPassword: oldPassword,
        newPassword: newPassword,
      );

      state = state.copyWith(
        isLoading: false,
        successMessage: result['message'] as String? ?? 'Password changed successfully',
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to change password: ${e.toString()}',
      );
      return false;
    }
  }

  void clearMessages() {
    state = state.copyWith(error: null, successMessage: null);
  }
}

// Providers
final changePasswordRemoteDataSourceProvider = Provider<ChangePasswordRemoteDataSource>((ref) {
  final dio = ref.read(dioProvider);
  return ChangePasswordRemoteDataSource(dio);
});

final changePasswordRepositoryProvider = Provider<ChangePasswordRepository>((ref) {
  final remote = ref.read(changePasswordRemoteDataSourceProvider);
  return ChangePasswordRepository(remoteDataSource: remote);
});

final changePasswordControllerProvider =
    StateNotifierProvider<ChangePasswordController, ChangePasswordState>((ref) {
  final repository = ref.read(changePasswordRepositoryProvider);
  return ChangePasswordController(repository);
});
