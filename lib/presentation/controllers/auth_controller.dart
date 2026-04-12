import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/constants/app_constants.dart';
import '../../data/services/supabase_service.dart';
import '../../data/models/user_model.dart';

class AuthController extends GetxController {
  final SupabaseService _authService = Get.find<SupabaseService>();

  final Rxn<User> user = Rxn<User>();
  final Rxn<UserModel> userProfile = Rxn<UserModel>(); // Full profile with role
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    user.value = _authService.currentUser;
    if (user.value != null) _fetchUserProfile(user.value!.id);

    // Listen to auth changes (token refresh, sign out from another tab, etc)
    _authService.client.auth.onAuthStateChange.listen((data) {
      final User? authUser = data.session?.user;
      user.value = authUser;
      if (authUser != null) _fetchUserProfile(authUser.id);

      // Auto-redirect on auth state changes ONLY if we are past the splash screen
      if (Get.currentRoute != AppConstants.splash) {
        _handleAuthRedirect(authUser);
      }
    });
  }

  void _handleAuthRedirect(User? authUser) {
    if (authUser != null) {
      Get.offAllNamed(AppConstants.main);
    } else {
      Get.offAllNamed(AppConstants.login);
    }
  }

  /// Called by SplashScreen after the animation completes.
  void handleInitialNavigation() {
    _handleAuthRedirect(user.value);
  }

  /// Fetches the full user profile (including role, center_id) from the DB.
  Future<void> _fetchUserProfile(String userId) async {
    try {
      final response = await _authService.client
          .from('users')
          .select()
          .eq('id', userId)
          .single();
      userProfile.value = UserModel.fromJson(response);
    } catch (_) {}
  }

  /// Role-check getters — usable anywhere via Get.find<AuthController>()
  bool get isAdmin => userProfile.value?.isAdmin ?? false;
  bool get isSuperAdmin => userProfile.value?.isSuperAdmin ?? false;
  bool get isRegularUser => userProfile.value?.isRegularUser ?? true;

  Future<void> signUp(String email, String password, {String? name}) async {
    try {
      isLoading.value = true;
      final response = await _authService.signUp(email, password, name: name);

      // Redirect to main screen since email verification is disabled
      if (response.session != null) {
        Get.offAllNamed(AppConstants.main);
      } else {
        Get.snackbar('Success', 'Check your email for confirmation');
      }
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> login(String email, String password) async {
    try {
      isLoading.value = true;
      await _authService.login(email, password);
      // Explicitly redirect to Main Screen after successful login
      Get.offAllNamed(AppConstants.main);
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> resetPassword(String email) async {
    try {
      isLoading.value = true;
      await _authService.client.auth.resetPasswordForEmail(email);
      Get.snackbar(
        'Email Sent',
        'Check your inbox for a password reset link',
        snackPosition: SnackPosition.BOTTOM,
      );
      Get.back();
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    userProfile.value = null;
    await _authService.logout();
    Get.offAllNamed(AppConstants.login);
  }
}
