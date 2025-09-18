import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';

class AddClientPage extends StatefulWidget {
  final Map<String, dynamic>? clientData;
  const AddClientPage({super.key, this.clientData});

  @override
  State<AddClientPage> createState() => _AddClientPageState();
}

class _AddClientPageState extends State<AddClientPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  String _serviceType = 'تفصيل';

  List<Map<String, dynamic>> _visits = [];

  // تم تحديث الألوان لتكون الألوان الأرجوانية الجديدة
  static const Color primaryColor = Color(0xFF56337C);
  static const Color secondaryColor = Color(0xFFFCF9FF);

  // قائمة بجميع المقاسات المطلوبة
  static const List<String> _measurementLabels = [
    'محيط الصدر',
    'محيط الخصر',
    'محيط أكبر حجم',
    'عرض الكتف',
    'طول الظهر',
    'طول الذراع',
    'محيط الذراع العلوي',
    'محيط الرسغ',
    'محيط الفخذ',
    'طول البنطلون',
    'محيط الركبة',
    'محيط الكاحل',
    'الطول الكلي',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.clientData != null) {
      _nameController.text = widget.clientData!['name']?.toString() ?? '';
      _phoneController.text = widget.clientData!['phone']?.toString() ?? '';
      _addressController.text = widget.clientData!['address']?.toString() ?? '';
      _serviceType = widget.clientData!['service_type']?.toString() ?? 'تفصيل';

      if (widget.clientData!['visits'] != null && widget.clientData!['visits'] is List) {
        _visits = (widget.clientData!['visits'] as List)
            .map((visit) {
          final Map<String, dynamic> convertedVisit =
          Map<String, dynamic>.from(visit);
          return {
            ...convertedVisit,
            'order_date': (convertedVisit['order_date'] is Timestamp)
                ? (convertedVisit['order_date'] as Timestamp).toDate()
                : convertedVisit['order_date'],
            'delivery_date': (convertedVisit['delivery_date'] is Timestamp)
                ? (convertedVisit['delivery_date'] as Timestamp).toDate()
                : convertedVisit['delivery_date'],
            'measurements': (convertedVisit['measurements'] is Map)
                ? Map<String, dynamic>.from(convertedVisit['measurements'])
                : _getInitialMeasurements(),
            'image_urls': (convertedVisit['image_urls'] is List)
                ? List<String>.from(convertedVisit['image_urls'])
                : convertedVisit['image_urls'],
          };
        }).toList();
      } else {
        _visits.add({
          'order_date': (widget.clientData!['order_date'] is Timestamp) ? (widget.clientData!['order_date'] as Timestamp).toDate() : DateTime.now(),
          'delivery_date': (widget.clientData!['delivery_date'] is Timestamp) ? (widget.clientData!['delivery_date'] as Timestamp).toDate() : DateTime.now(),
          'pieces_count': widget.clientData!['pieces_count'] ?? '',
          'total_cost': widget.clientData!['total_cost'] ?? 0.0,
          'amount_paid': widget.clientData!['amount_paid'] ?? 0.0,
          'remaining_amount': widget.clientData!['remaining_amount'] ?? 0.0,
          'is_paid_in_full': widget.clientData!['is_paid_in_full'] ?? false,
          'measurements': widget.clientData!['measurements'] ?? _getInitialMeasurements(),
          'image_urls': (widget.clientData!['image_urls'] as List?) ?? [],
        });
      }
    } else {
      _addNewVisit();
    }
  }

  Map<String, dynamic> _getInitialMeasurements() {
    return {
      for (var label in _measurementLabels) label: ''
    };
  }

  void _addNewVisit() {
    setState(() {
      _visits.add({
        'order_date': DateTime.now(),
        'delivery_date': DateTime.now(),
        'pieces_count': '',
        'total_cost': 0.0,
        'amount_paid': 0.0,
        'remaining_amount': 0.0,
        'is_paid_in_full': false,
        'measurements': _getInitialMeasurements(),
        'image_urls': [],
      });
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.clientData != null ? 'تعديل عميل' : 'إضافة عميل جديد', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: primaryColor,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildMainTextField(
                controller: _nameController, labelText: 'اسم العميل'),
            _buildMainTextField(
                controller: _phoneController,
                labelText: 'رقم الموبايل',
                keyboardType: TextInputType.phone),
            _buildMainTextField(
                controller: _addressController, labelText: 'العنوان'),
            const SizedBox(height: 24),
            _buildSectionTitle('نوع الخدمة'),
            _buildContainerWithShadow(
              child: DropdownButtonFormField<String>(
                value: _serviceType,
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16.0),
                  filled: true,
                  fillColor: secondaryColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                items: <String>['تفصيل', 'تظبيط']
                    .map<DropdownMenuItem<String>>((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _serviceType = newValue!;
                  });
                },
              ),
            ),
            const SizedBox(height: 32),
            _buildSectionTitle('الزيارات والطلبات'),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _visits.length,
              itemBuilder: (context, index) {
                return _buildVisitCard(index, _visits[index]);
              },
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _addNewVisit,
              icon: const Icon(Icons.add),
              label: const Text('إضافة طلب جديد'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () async {
                if (_nameController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('الرجاء إدخال اسم العميل.')),
                  );
                  return;
                }
                Map<String, dynamic> clientData = {
                  'name': _nameController.text,
                  'phone': _phoneController.text,
                  'address': _addressController.text,
                  'service_type': _serviceType,
                  'visits': _visits.map((v) => {
                    ...v,
                    'order_date': (v['order_date'] is DateTime) ? v['order_date'] : (v['order_date'] as Timestamp).toDate(),
                    'delivery_date': (v['delivery_date'] is DateTime) ? v['delivery_date'] : (v['delivery_date'] as Timestamp).toDate(),
                  }).toList(),
                };
                if (widget.clientData != null) {
                  try {
                    await FirebaseFirestore.instance.collection('clients').doc(widget.clientData!['id']).update(clientData);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('تم تحديث بيانات العميل بنجاح!')),
                    );
                    Navigator.of(context).pop();
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('حدث خطأ أثناء التحديث: $e')),
                    );
                  }
                } else {
                  try {
                    await FirebaseFirestore.instance.collection('clients').add(clientData);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('تم حفظ بيانات العميل بنجاح!')),
                    );
                    Navigator.of(context).pop();
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('حدث خطأ أثناء الحفظ: $e')),
                    );
                  }
                }
              },
              icon: Icon(widget.clientData != null ? Icons.edit : Icons.save),
              label: Text(widget.clientData != null ? 'تعديل البيانات' : 'حفظ البيانات'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVisitCard(int index, Map<String, dynamic> visitData) {
    bool isFullyPaid = (visitData['is_paid_in_full'] == true);

    return _buildContainerWithShadow(
      child: ExpansionTile(
        title: Text('طلب بتاريخ: ${DateFormat('yyyy-MM-dd').format(visitData['order_date'])}'),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSubSectionTitle('تفاصيل المبلغ', Icons.monetization_on),
                _buildVisitTextField(
                  labelText: 'نوع القطعة',
                  initialValue: visitData['pieces_count']?.toString(),
                  onChanged: (value) {
                    setState(() {
                      visitData['pieces_count'] = value;
                    });
                  },
                ),
                Row(
                  children: [
                    Expanded(
                      child: _buildVisitTextField(
                        labelText: 'الحساب الكلي',
                        initialValue: visitData['total_cost']?.toString(),
                        onChanged: (value) {
                          setState(() {
                            visitData['total_cost'] = double.tryParse(value) ?? 0.0;
                            visitData['remaining_amount'] = (visitData['total_cost'] ?? 0.0) - (visitData['amount_paid'] ?? 0.0);
                            visitData['is_paid_in_full'] = (visitData['remaining_amount'] <= 0);
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildVisitTextField(
                        labelText: 'المبلغ المدفوع',
                        initialValue: visitData['amount_paid']?.toString(),
                        onChanged: (value) {
                          setState(() {
                            visitData['amount_paid'] = double.tryParse(value) ?? 0.0;
                            visitData['remaining_amount'] = (visitData['total_cost'] ?? 0.0) - (visitData['amount_paid'] ?? 0.0);
                            visitData['is_paid_in_full'] = (visitData['remaining_amount'] <= 0);
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildVisitTextField(
                        labelText: 'المبلغ المتبقي',
                        initialValue: visitData['remaining_amount']?.toStringAsFixed(2),
                        enabled: false,
                        textColor: isFullyPaid ? Colors.grey[400] : Colors.black,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    const Text('دفع كامل', style: TextStyle(fontWeight: FontWeight.bold)),
                    Checkbox(
                      value: isFullyPaid,
                      onChanged: (newValue) {
                        setState(() {
                          visitData['is_paid_in_full'] = newValue;
                          if (newValue == true) {
                            visitData['amount_paid'] = visitData['total_cost'] ?? 0.0;
                            visitData['remaining_amount'] = 0.0;
                          } else {
                            visitData['amount_paid'] = 0.0;
                            visitData['remaining_amount'] = visitData['total_cost'] ?? 0.0;
                          }
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildMeasurementsExpansionTile(visitData),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () => _pickImage(index),
                  icon: const Icon(Icons.add_photo_alternate, color: Colors.white),
                  label: const Text('إضافة صور للطلب', style: TextStyle(color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMeasurementsExpansionTile(Map<String, dynamic> visitData) {
    return _buildContainerWithShadow(
      child: ExpansionTile(
        title: Row(
          children: const [
            Icon(Icons.straighten, color: primaryColor),
            SizedBox(width: 8),
            Text(
              'المقاسات',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: primaryColor),
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Column(
              children: _measurementLabels.map((label) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: _buildVisitTextField(
                    labelText: label,
                    initialValue: visitData['measurements'][label]?.toString() ?? '',
                    onChanged: (value) => setState(() {
                      visitData['measurements'][label] = value;
                    }),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContainerWithShadow({required Widget child}) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      decoration: BoxDecoration(
        color: secondaryColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 2,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildMainTextField({
    required TextEditingController controller,
    required String labelText,
    TextInputType keyboardType = TextInputType.text,
    bool enabled = true,
  }) {
    return _buildContainerWithShadow(
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: labelText,
          labelStyle: const TextStyle(color: primaryColor),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: secondaryColor,
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: primaryColor, width: 2),
          ),
        ),
        keyboardType: keyboardType,
        enabled: enabled,
      ),
    );
  }

  Widget _buildVisitTextField({
    required String labelText,
    TextInputType keyboardType = TextInputType.text,
    bool enabled = true,
    String? initialValue,
    void Function(String)? onChanged,
    Color? textColor,
  }) {
    final controller = TextEditingController(text: initialValue);
    controller.selection = TextSelection.fromPosition(TextPosition(offset: controller.text.length));

    return TextField(
      controller: controller,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: labelText,
        labelStyle: const TextStyle(color: primaryColor),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        filled: true,
        fillColor: secondaryColor,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primaryColor, width: 2),
        ),
      ),
      keyboardType: keyboardType,
      enabled: enabled,
      style: TextStyle(color: textColor),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: primaryColor),
      ),
    );
  }

  Widget _buildSubSectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Icon(icon, color: primaryColor),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: primaryColor),
          ),
        ],
      ),
    );
  }

  Future<void> _selectDeliveryDate(BuildContext context, Map<String, dynamic> visitData) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: visitData['delivery_date'],
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        visitData['delivery_date'] = picked;
      });
    }
  }

  Future<void> _pickImage(int visitIndex) async {
    if (widget.clientData == null || widget.clientData!['id'] == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء حفظ العميل أولاً قبل إضافة الصور.')),
      );
      return;
    }

    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      try {
        final storageRef = FirebaseStorage.instance.ref();
        final fileName = 'client_images/${DateTime.now().millisecondsSinceEpoch}_${image.name}';
        final imageRef = storageRef.child(fileName);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('جاري رفع الصورة...')),
        );

        // استخدام UploadTask للتحقق من اكتمال الرفع بنجاح
        final uploadTask = imageRef.putFile(File(image.path));
        final snapshot = await uploadTask.whenComplete(() {});

        if (snapshot.state == TaskState.success) {
          final imageUrl = await snapshot.ref.getDownloadURL();

          setState(() {
            _visits[visitIndex]['image_urls'].add(imageUrl);
          });

          // تحديث بيانات العميل في Firestore
          await FirebaseFirestore.instance.collection('clients').doc(widget.clientData!['id']).update({
            'visits': _visits.map((v) => {
              ...v,
              'order_date': (v['order_date'] is DateTime) ? v['order_date'] : (v['order_date'] as Timestamp).toDate(),
              'delivery_date': (v['delivery_date'] is DateTime) ? v['delivery_date'] : (v['delivery_date'] as Timestamp).toDate(),
            }).toList(),
          });

          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('تم رفع الصورة وحفظها بنجاح!')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('فشل رفع الصورة. الرجاء التحقق من اتصال الإنترنت.')),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('حدث خطأ أثناء رفع الصورة: $e')),
        );
      }
    }
  }
}