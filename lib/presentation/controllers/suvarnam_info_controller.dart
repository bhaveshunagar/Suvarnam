import 'package:get/get.dart';
import '../../data/models/suvarnam_info_model.dart';
import '../../data/models/center_model.dart';
import '../../data/services/supabase_service.dart';
import 'auth_controller.dart';

class SuvarnamInfoController extends GetxController {
  final SupabaseService _db = Get.find<SupabaseService>();
  final AuthController _auth = Get.find<AuthController>();

  final RxList<SuvarnamInfoModel> records = <SuvarnamInfoModel>[].obs;
  final RxList<CenterModel> centers = <CenterModel>[].obs;
  final RxBool isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    fetchRecords();
    fetchCenters();
  }

  bool get isAdmin => _auth.isAdmin;

  Future<void> fetchRecords() async {
    try {
      isLoading.value = true;
      final data = await _db.fetchSuvarnamInfo();
      records.assignAll(data);
    } catch (e) {
      Get.snackbar('Error', 'Failed to load Suvarnam Info: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchCenters() async {
    try {
      final data = await _db.fetchCenters();
      centers.assignAll(data);
    } catch (e) {
      print('Failed to fetch centers: $e');
    }
  }

  Future<String?> addRecord(SuvarnamInfoModel info) async {
    try {
      final newRecord = await _db.addSuvarnamInfo(info);
      records.insert(0, newRecord);
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> updateRecord(SuvarnamInfoModel info) async {
    try {
      final updated = await _db.updateSuvarnamInfo(info);
      final index = records.indexWhere((r) => r.id == info.id);
      if (index != -1) {
        records[index] = updated;
      }
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> deleteRecord(String id) async {
    try {
      await _db.deleteSuvarnamInfo(id);
      records.removeWhere((r) => r.id == id);
      return null;
    } catch (e) {
      return e.toString();
    }
  }
}
