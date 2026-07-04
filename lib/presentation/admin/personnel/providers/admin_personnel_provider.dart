import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../data/models/user_model.dart';
import '../../../shared/providers/repository_providers.dart';
import '../../../../config/env.dart';

final adminPersonnelProvider = FutureProvider<List<UserModel>>((ref) async {
  final repo = ref.watch(userRepositoryProvider);
  return repo.getAllUsers();
});

class PersonnelActionNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  Future<void> toggleUserActiveStatus(UserModel user, bool isActive) async {
    state = true;
    try {
      final repo = ref.read(userRepositoryProvider);
      final updatedUser = user.copyWith(isActive: isActive);
      await repo.saveUser(updatedUser);
      // Refrescar lista
      ref.invalidate(adminPersonnelProvider);
    } catch (e) {
      print(e);
    } finally {
      state = false;
    }
  }

  // Solo funciona si se le entrega acceso a un usuario solicitante
  Future<void> grantAppAccess(UserModel user) async {
    state = true;
    try {
      final dio = Dio();
      final token = await FirebaseAuth.instance.currentUser?.getIdToken();

      // Si la function fue creada con onCall, espera recibir la data dentro de un nodo "data"
      await dio.post(
        Env.enableUserAccessUrl,
        options: Options(
          headers: {
            if (token != null) 'Authorization': 'Bearer $token',
          },
        ),
        data: {
          'data': {'uid': user.uid},
        },
      );

      // La base de datos y el custom claim ya fueron actualizados de forma atómica en el Cloud Function
      ref.invalidate(adminPersonnelProvider);
    } catch (e) {
      if (e is DioException) {
        print('DioException response: ${e.response?.data}');
      } else {
        print(e);
      }
      throw Exception('Error al conceder acceso: $e');
    } finally {
      state = false;
    }
  }
}

final personnelActionProvider = NotifierProvider<PersonnelActionNotifier, bool>(
  () {
    return PersonnelActionNotifier();
  },
);
