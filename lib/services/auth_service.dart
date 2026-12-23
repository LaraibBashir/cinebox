import 'package:get/get.dart';

import '../models/user_model.dart';
import 'api_service.dart';

// Auth + Profile API calls
class AuthService {
  final ApiService api = Get.find<ApiService>();

  // POST /auth/login -> data: { token, user }
  Future<UserModel> login(String email, String password) async {
    final response = await api.post('/auth/login', {
      'email': email,
      'password': password,
    });
    api.saveToken(response['data']['token']);
    return UserModel.fromJson(response['data']['user']);
  }

  // POST /auth/register -> 201, data: { token, user }
  Future<UserModel> register(String name, String email, String password) async {
    final response = await api.post('/auth/register', {
      'name': name,
      'email': email,
      'password': password,
    });
    api.saveToken(response['data']['token']);
    return UserModel.fromJson(response['data']['user']);
  }

  // GET /auth/me -> the logged-in user (used on the splash screen)
  Future<UserModel> getMe() async {
    final response = await api.get('/auth/me');
    final data = response['data'];
    // The docs only say "returns the logged-in user", so we accept
    // both shapes: data = user  OR  data = { user: {...} }
    return UserModel.fromJson(data['user'] ?? data);
  }

  // GET /profile -> id, name, email, createdAt, stats
  Future<UserModel> getProfile() async {
    final response = await api.get('/profile');
    return UserModel.fromJson(response['data']);
  }

  // PUT /profile  body: { "name": "Ali K" }
  Future<UserModel> updateProfile(String name) async {
    final response = await api.put('/profile', {'name': name});
    return UserModel.fromJson(response['data']);
  }

  bool hasToken() {
    final token = api.getToken();
    return token != null && token.isNotEmpty;
  }

  void logout() => api.removeToken();
}
