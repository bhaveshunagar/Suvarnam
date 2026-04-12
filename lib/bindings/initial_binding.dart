import 'package:get/get.dart';
import '../data/services/supabase_service.dart';
import '../presentation/controllers/auth_controller.dart';
import '../presentation/controllers/nav_controller.dart';
import '../presentation/controllers/post_controller.dart';
import '../presentation/controllers/like_controller.dart';
import '../presentation/controllers/comment_controller.dart';
import '../presentation/controllers/suvarnam_info_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(SupabaseService(), permanent: true);
    Get.put(AuthController(), permanent: true);
    Get.put(NavigationController(), permanent: true);
    Get.lazyPut(() => PostController(), fenix: true);
    Get.lazyPut(() => LikeController(), fenix: true);
    Get.lazyPut(() => CommentController(), fenix: true);
    Get.lazyPut(() => SuvarnamInfoController(), fenix: true);
  }
}

