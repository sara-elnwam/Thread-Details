import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:el/add_client_page.dart';
import 'package:el/theme_notifier.dart';
import 'package:provider/provider.dart';

class ClientDetailsPage extends StatefulWidget {
  final Map<String, dynamic> clientData;
  const ClientDetailsPage({super.key, required this.clientData});

  @override
  State<ClientDetailsPage> createState() => _ClientDetailsPageState();
}

class _ClientDetailsPageState extends State<ClientDetailsPage> {
  static const Color primaryColor = Color(0xFF56337C);
  static const Color secondaryColor = Color(0xFFFCF9FF);

  // تحديث البيانات بعد العودة من صفحة التعديل
  void _updateClientData(Map<String, dynamic> updatedData) {
    setState(() {
      // يمكنك تحديث البيانات هنا إذا لزم الأمر، لكن Navigator.pop يقوم بذلك
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تفاصيل العميل', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: primaryColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // قسم تفاصيل العميل
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle('تفاصيل العميل'),
                    ListTile(
                      leading: const Icon(Icons.person, color: primaryColor),
                      title: const Text('الاسم'),
                      subtitle: Text(widget.clientData['name'] ?? 'لا يوجد اسم'),
                    ),
                    ListTile(
                      leading: const Icon(Icons.phone, color: primaryColor),
                      title: const Text('رقم الموبايل'),
                      subtitle: Text(widget.clientData['phone'] ?? 'غير متوفر'),
                    ),
                    ListTile(
                      leading: const Icon(Icons.location_on, color: primaryColor),
                      title: const Text('العنوان'),
                      subtitle: Text(widget.clientData['address'] ?? 'غير متوفر'),
                    ),
                    ListTile(
                      leading: const Icon(Icons.handyman, color: primaryColor),
                      title: const Text('نوع الخدمة'),
                      subtitle: Text(widget.clientData['service_type'] ?? 'غير متوفر'),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // قسم الطلبات
            _buildSectionTitle('الطلبات السابقة'),
            if (widget.clientData['visits'] != null && widget.clientData['visits'].isNotEmpty)
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: widget.clientData['visits'].length,
                itemBuilder: (context, index) {
                  final visitData = widget.clientData['visits'][index];
                  final isFullyPaid = (visitData['is_paid_in_full'] == true);

                  return Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    margin: const EdgeInsets.symmetric(vertical: 8.0),
                    child: ExpansionTile(
                      title: Text('طلب بتاريخ: ${DateFormat('yyyy-MM-dd').format(visitData['order_date'].toDate())}'),
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildSubSectionTitle('تفاصيل المبلغ'),
                              _buildDetailRow('نوع القطعة', visitData['pieces_count'] ?? 'غير محدد'),
                              _buildDetailRow('الحساب الكلي', (visitData['total_cost'] as num?)?.toStringAsFixed(2) ?? '0.00'),
                              _buildDetailRow('المبلغ المدفوع', (visitData['amount_paid'] as num?)?.toStringAsFixed(2) ?? '0.00'),
                              _buildDetailRow(
                                'المبلغ المتبقي',
                                (visitData['remaining_amount'] as num?)?.toStringAsFixed(2) ?? '0.00',
                                isFullyPaid ? Colors.green : Colors.red,
                              ),
                              const SizedBox(height: 16),
                              _buildSubSectionTitle('المقاسات'),
                              ..._buildMeasurementRows(visitData['measurements']),
                              const SizedBox(height: 16),
                              if (visitData['image_urls'] != null && visitData['image_urls'].isNotEmpty)
                                _buildImageGallery(context, List<String>.from(visitData['image_urls'])),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              )
            else
              const Center(child: Text('لا توجد طلبات سابقة لهذا العميل.')),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // قم بإنشاء نسخة من البيانات لتمريرها إلى صفحة التعديل
          final Map<String, dynamic> dataToEdit = Map<String, dynamic>.from(widget.clientData);
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => AddClientPage(clientData: dataToEdit),
            ),
          ).then((_) => _fetchClientData()); // تحديث البيانات عند العودة
        },
        icon: const Icon(Icons.edit, color: Colors.white),
        label: const Text('تعديل البيانات', style: TextStyle(color: Colors.white)),
        backgroundColor: primaryColor,
      ),
    );
  }

  // دالة لجلب بيانات العميل مرة أخرى
  Future<void> _fetchClientData() async {
    try {
      final doc = await FirebaseFirestore.instance.collection('clients').doc(widget.clientData['id']).get();
      if (doc.exists) {
        final updatedData = doc.data()!;
        updatedData['id'] = doc.id;
        setState(() {
          // تحديث بيانات الصفحة بعد التعديل
          widget.clientData.addAll(updatedData);
          if (updatedData['visits'] != null) {
            widget.clientData['visits'] = updatedData['visits'];
          }
        });
      }
    } catch (e) {
      print('Error fetching client data: $e');
    }
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: primaryColor,
        ),
      ),
    );
  }

  Widget _buildSubSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: primaryColor,
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, [Color? valueColor]) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label:',
            style: const TextStyle(fontWeight: FontWeight.bold),
            textDirection: TextDirection.rtl,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              textDirection: TextDirection.rtl,
              style: TextStyle(color: valueColor ?? Colors.black),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildMeasurementRows(Map<String, dynamic>? measurements) {
    if (measurements == null || measurements.isEmpty) {
      return [const Text('لا توجد مقاسات مسجلة.')];
    }
    return measurements.entries.map((entry) {
      if (entry.value != null && entry.value.toString().isNotEmpty) {
        return _buildDetailRow(entry.key, entry.value.toString());
      }
      return const SizedBox.shrink();
    }).where((widget) => widget is! SizedBox).toList();
  }

  Widget _buildImageGallery(BuildContext context, List<String> imageUrls) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSubSectionTitle('الصور المرفقة'),
        const SizedBox(height: 8),
        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: imageUrls.length,
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () => _showFullImage(context, imageUrls[index]),
                child: Container(
                  width: 100,
                  margin: const EdgeInsets.only(right: 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    image: DecorationImage(
                      image: NetworkImage(imageUrls[index]),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _showFullImage(BuildContext context, String imageUrl) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.black,
            iconTheme: const IconThemeData(color: Colors.white),
          ),
          backgroundColor: Colors.black,
          body: Center(
            child: InteractiveViewer(
              panEnabled: true,
              boundaryMargin: const EdgeInsets.all(20),
              minScale: 0.5,
              maxScale: 4.0,
              child: Image.network(imageUrl),
            ),
          ),
        ),
      ),
    );
  }
}