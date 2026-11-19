import '../models/auth_models.dart';
import '../models/profile.dart';
import 'api_client.dart';
import 'cognito_auth.dart';

// perfil de cognito
class ProfileService {
  ProfileService({ApiClient? api, CognitoAuth? auth})
      : _api = api ?? ApiClient.instance,
        _auth = auth ?? CognitoAuth.instance;

  final ApiClient _api;
  final CognitoAuth _auth;

  // ver perfil
  Future<MyProfile> get() async {
    final json = await _api.get('/me') as Map<String, dynamic>;
    final profile = MyProfile.fromJson(json);
    _auth.setProfileName(profile.displayName);
    return profile;
  }

  // cambiar nombre
  Future<MyProfile> updateDisplayName(String displayName) async {
    final request = UpdateProfileRequest(displayName: displayName);
    final json =
        await _api.patch('/me', body: request.toJson()) as Map<String, dynamic>;
    final profile = MyProfile.fromJson(json);
    _auth.setProfileName(profile.displayName);
    return profile;
  }
}
