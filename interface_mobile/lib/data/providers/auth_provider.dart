import '../models/user_model.dart';
import '../models/role_model.dart';

class AuthProvider {
  Future<UserModel> login(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1));

    if (email == 'goyi@mediasoft.com' && password == '1234') {
      return UserModel(
        id: 1,
        nom: 'GOYITOR',
        email: email,
        statut: true,
        organisationId: 1,
        role: RoleModel(
          id: 1,
          libelle: 'service_exploitation',  
        ),

      );
    } else if (email == 'pito@mediasoft.com' && password == '1234') {
      return UserModel(
        id: 2,
        nom: 'PITO',
        email: email,
        statut: true,
        organisationId: 1,
        role: RoleModel(
          id: 2,
          libelle: 'developpeur',  
        ),
      );
    } else {
      throw Exception('Identifiants incorrects');
    }
  }
}