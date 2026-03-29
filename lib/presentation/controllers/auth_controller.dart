import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/constants/app_constants.dart';
import '../../data/services/supabase_service.dart';

class AuthController extends GetxController {
  final SupabaseService _authService = Get.find<SupabaseService>();
  
  final Rxn<User> user = Rxn<User>();
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    user.value = _authService.currentUser;
    
    // Listen to auth changes (token refresh, sign out from another tab, etc)
    _authService.client.auth.onAuthStateChange.listen((data) {
      final User? userProfile = data.session?.user;
      user.value = userProfile;
      
      // Auto-redirect on auth state changes ONLY if we are past the splash screen
      if (Get.currentRoute != AppConstants.splash) {
        _handleAuthRedirect(userProfile);
      }
    });
  }

  void _handleAuthRedirect(User? user) {
    if (user != null) {
      Get.offAllNamed(AppConstants.main);
    } else {
      Get.offAllNamed(AppConstants.login);
    }
  }

  /// Called by SplashScreen after the animation completes.
  void handleInitialNavigation() {
    _handleAuthRedirect(user.value);
  }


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
    await _authService.logout();
    Get.offAllNamed(AppConstants.login);
  }
}
