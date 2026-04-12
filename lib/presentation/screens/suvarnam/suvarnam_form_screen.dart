import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../data/models/suvarnam_info_model.dart';
import '../../../data/models/center_model.dart';
import '../../controllers/suvarnam_info_controller.dart';
import '../../../core/constants/app_colors.dart';

class SuvarnamFormScreen extends StatefulWidget {
  final SuvarnamInfoModel? record;

  const SuvarnamFormScreen({super.key, this.record});

  @override
  State<SuvarnamFormScreen> createState() => _SuvarnamFormScreenState();
}

class _SuvarnamFormScreenState extends State<SuvarnamFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _controller = Get.find<SuvarnamInfoController>();

  late TextEditingController _fullNameMainCtrl;
  late TextEditingController _nativePlaceCtrl;
  late TextEditingController _numberCtrl;
  late TextEditingController _fullNameCtrl;
  late TextEditingController _motherNameCtrl;
  late TextEditingController _whatsappCtrl;
  late TextEditingController _weightCtrl;
  late TextEditingController _heightCtrl;

  DateTime? _selectedDob;
  bool _isSubmitting = false;
  String? _selectedCenterId;

  @override
  void initState() {
    super.initState();
    _fullNameMainCtrl = TextEditingController(text: widget.record?.fullNameMain ?? '');
    _nativePlaceCtrl = TextEditingController(text: widget.record?.nativePlace ?? '');
    _numberCtrl = TextEditingController(text: widget.record?.number ?? '');
    _fullNameCtrl = TextEditingController(text: widget.record?.fullName ?? '');
    _motherNameCtrl = TextEditingController(text: widget.record?.motherName ?? '');
    _whatsappCtrl = TextEditingController(text: widget.record?.whatsappNumber ?? '');
    _weightCtrl = TextEditingController(text: widget.record?.weight.toString() ?? '');
    _heightCtrl = TextEditingController(text: widget.record?.height.toString() ?? '');
    _selectedDob = widget.record?.dob;
    _selectedCenterId = widget.record?.centerId;
  }

  void _onCenterSelected(CenterModel? center) {
    if (center != null) {
      setState(() {
        _selectedCenterId = center.id;
        _fullNameMainCtrl.text = center.helperName;
        _nativePlaceCtrl.text = center.address;
        _numberCtrl.text = center.centerNumber;
      });
    }
  }

  @override
  void dispose() {
    _fullNameMainCtrl.dispose();
    _nativePlaceCtrl.dispose();
    _numberCtrl.dispose();
    _fullNameCtrl.dispose();
    _motherNameCtrl.dispose();
    _whatsappCtrl.dispose();
    _weightCtrl.dispose();
    _heightCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDob ?? now,
      firstDate: DateTime(1900),
      lastDate: now, // Validation: No future dates allowed
    );
    if (picked != null) {
      setState(() => _selectedDob = picked);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDob == null) {
      Get.snackbar('Validation', 'Please select a Date of Birth');
      return;
    }

    setState(() => _isSubmitting = true);

    final currentUser = Supabase.instance.client.auth.currentUser;

    final info = SuvarnamInfoModel(
      id: widget.record?.id ?? '', // empty if new
      centerId: _selectedCenterId, 
      userId: currentUser!.id,
      fullNameMain: _fullNameMainCtrl.text.trim(),
      nativePlace: _nativePlaceCtrl.text.trim(),
      number: _numberCtrl.text.trim(),
      fullName: _fullNameCtrl.text.trim(),
      motherName: _motherNameCtrl.text.trim(),
      whatsappNumber: _whatsappCtrl.text.trim(),
      dob: _selectedDob!,
      weight: double.parse(_weightCtrl.text.trim()),
      height: double.parse(_heightCtrl.text.trim()),
      createdAt: widget.record?.createdAt ?? DateTime.now(),
    );

    String? errorMessage;
    if (widget.record == null) {
      errorMessage = await _controller.addRecord(info);
    } else {
      errorMessage = await _controller.updateRecord(info);
    }

    if (mounted) {
      setState(() => _isSubmitting = false);

      if (errorMessage == null) {
        // Success
        Get.back();
        ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(
            content: Text(widget.record == null ? 'Record saved successfully!' : 'Record updated successfully!'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        // Error
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $errorMessage'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.record == null ? 'Add Suvarnam Info' : 'Edit Suvarnam Info'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Selection Dropdown for Centers
                Obx(() {
                  if (_controller.centers.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Text('Loading Centers...', style: TextStyle(color: AppColors.textSecondary)),
                    );
                  }
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: DropdownButtonFormField<CenterModel>(
                      value: _controller.centers.firstWhereOrNull((c) => c.id == _selectedCenterId),
                      decoration: const InputDecoration(
                        labelText: 'Select Center',
                        border: OutlineInputBorder(),
                      ),
                      items: _controller.centers.map((center) {
                        return DropdownMenuItem(
                          value: center,
                          child: Text(center.name),
                        );
                      }).toList(),
                      onChanged: _onCenterSelected,
                      validator: (val) => val == null ? 'Please select a Center' : null,
                    ),
                  );
                }),
                
                _buildField(
                  controller: _fullNameMainCtrl,
                  label: 'Helper Name (કેન્દ્ર ચાલનારનું નામ)',
                ),
                _buildField(
                  controller: _nativePlaceCtrl,
                  label: 'Center Address (કેન્દ્ર નું સરનામું)',
                ),
                _buildField(
                  controller: _numberCtrl,
                  label: 'Center Number (સંખ્યા)',
                  keyboardType: TextInputType.text,
                ),
                _buildField(
                  controller: _fullNameCtrl,
                  label: 'Full Name (પૂરું નામ)',
                ),
                _buildField(
                  controller: _motherNameCtrl,
                  label: 'Mother’s Name (માતાનું નામ)',
                ),
                _buildField(
                  controller: _whatsappCtrl,
                  label: 'WhatsApp Number (વોટ્સએપ નંબર)',
                  keyboardType: TextInputType.phone,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) return 'Required';
                    final num = val.trim();
                    if (!RegExp(r'^\d+$').hasMatch(num)) {
                      return 'Must contain only digits';
                    }
                    if (num.length != 10) {
                      return 'Must be exactly 10 digits';
                    }
                    return null;
                  },
                ),
                
                // DOB Picker
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: InkWell(
                    onTap: _pickDate,
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Date of Birth (જન્મ તારીખ)',
                        border: OutlineInputBorder(),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _selectedDob == null
                                ? 'Select Date'
                                : DateFormat('dd/MM/yyyy').format(_selectedDob!),
                          ),
                          const Icon(Icons.calendar_today),
                        ],
                      ),
                    ),
                  ),
                ),

                Row(
                  children: [
                    Expanded(
                      child: _buildField(
                        controller: _weightCtrl,
                        label: 'Weight (વજન)',
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) return 'Required';
                          final weight = double.tryParse(val.trim());
                          if (weight == null) return 'Must be a number';
                          if (weight <= 0 || weight > 500) return 'Invalid weight';
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildField(
                        controller: _heightCtrl,
                        label: 'Height (ઊંચાઈ)',
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) return 'Required';
                          final height = double.tryParse(val.trim());
                          if (height == null) return 'Must be a number';
                          if (height <= 0 || height > 300) return 'Invalid height';
                          return null;
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),
                
                ElevatedButton(
                  onPressed: _isSubmitting ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: AppColors.primary,
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white))
                      : Text(widget.record == null ? 'Save Record' : 'Update Record',
                          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: validator ??
            (val) {
              if (val == null || val.trim().isEmpty) {
                return 'This field is required';
              }
              return null;
            },
      ),
    );
  }
}
