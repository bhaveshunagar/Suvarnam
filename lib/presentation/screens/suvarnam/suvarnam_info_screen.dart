import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../controllers/suvarnam_info_controller.dart';
import '../../../data/models/suvarnam_info_model.dart';
import 'suvarnam_form_screen.dart';

class SuvarnamInfoScreen extends GetView<SuvarnamInfoController> {
  const SuvarnamInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Suvarnam Info'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => controller.fetchRecords(),
          )
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.records.isEmpty) {
          return const Center(child: Text('No records found.'));
        }

        return ListView.builder(
          itemCount: controller.records.length,
          padding: const EdgeInsets.all(8),
          itemBuilder: (context, index) {
            final record = controller.records[index];
            return _buildRecordCard(record);
          },
        );
      }),
      floatingActionButton: Obx(() {
        if (controller.isAdmin) {
          return FloatingActionButton(
            onPressed: () => Get.to(() => const SuvarnamFormScreen()),
            child: const Icon(Icons.add),
          );
        }
        return const SizedBox.shrink();
      }),
    );
  }

  Widget _buildRecordCard(SuvarnamInfoModel record) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    record.fullNameMain,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
                if (controller.isAdmin)
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue, size: 20),
                        onPressed: () => Get.to(() => SuvarnamFormScreen(record: record)),
                        constraints: const BoxConstraints(),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                        onPressed: () => _showDeleteDialog(record),
                        constraints: const BoxConstraints(),
                        padding: EdgeInsets.zero,
                      ),
                    ],
                  )
              ],
            ),
            const SizedBox(height: 8),
            _infoRow('Native Place:', record.nativePlace),
            _infoRow('Number:', record.number),
            _infoRow('Full Name:', record.fullName),
            _infoRow('Mother:', record.motherName),
            _infoRow('WhatsApp:', record.whatsappNumber),
            _infoRow('DOB:', DateFormat('dd/MM/yyyy').format(record.dob)),
            _infoRow('Weight (kg):', record.weight.toString()),
            _infoRow('Height (cm):', record.height.toString()),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(SuvarnamInfoModel record) {
    Get.defaultDialog(
      title: 'Delete Record',
      middleText: 'Are you sure you want to delete this record?',
      textConfirm: 'Delete',
      textCancel: 'Cancel',
      confirmTextColor: Colors.white,
      buttonColor: Colors.red,
      onConfirm: () {
        controller.deleteRecord(record.id);
        Get.back();
      },
    );
  }
}
