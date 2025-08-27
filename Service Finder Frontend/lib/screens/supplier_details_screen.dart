import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../services/auth_service.dart';
import '../widgets/labeled_text.dart';

class SupplierDetailsScreen extends StatefulWidget {
  final String supplierId;
  final String supplierName;

  const SupplierDetailsScreen({
    super.key,
    required this.supplierId,
    required this.supplierName,
  });

  @override
  State<SupplierDetailsScreen> createState() => _SupplierDetailsScreenState();
}

class _SupplierDetailsScreenState extends State<SupplierDetailsScreen> {
  Map<String, dynamic>? supplierDetails;
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    fetchSupplierDetails();
  }

  Future<void> fetchSupplierDetails() async {
    try {
      final token = await AuthService.getToken();
      final response = await http.post(
        Uri.parse("https://arabul.swhotel.tech/supplierdetails/"),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'SupplierID': widget.supplierId}),
      );

      if (response.statusCode == 200) {
        final cleanedBody = response.body.replaceAll(
          RegExp(r'[\x00-\x1F]'),
          '',
        );
        final data = jsonDecode(cleanedBody);
        setState(() {
          supplierDetails = data;
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = 'Failed to load supplier details';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'An error occurred: $e';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF0F172A)
          : const Color(0xFFE2EAF2),
      appBar: AppBar(
        title: Text(widget.supplierName),
        backgroundColor:
            theme.appBarTheme.backgroundColor ??
            (isDark ? const Color(0xFF1E293B) : Colors.white),
        foregroundColor: isDark ? Colors.white : const Color(0xFF1E293B),
        elevation: 0,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red.withOpacity(0.6),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    errorMessage!,
                    style: TextStyle(color: Colors.red, fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        isLoading = true;
                        errorMessage = null;
                      });
                      fetchSupplierDetails();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Card(
                elevation: 4,
                color: theme.cardColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              theme.primaryColor.withOpacity(0.1),
                              theme.primaryColor.withOpacity(0.05),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              supplierDetails!['SupplierName'] ?? 'No Name',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: 25,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'ID: ${supplierDetails!['SupplierID'] ?? ''}',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.textTheme.bodyMedium?.color
                                    ?.withOpacity(0.7),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Contact Information
                      Text(
                        'Contact Information',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

                      LabeledText(
                        icon: Icons.location_on,
                        label: 'Address',
                        value: supplierDetails!['Address'] ?? 'Not provided',
                        color: const Color(0xFFEF4444),
                      ),

                      LabeledText(
                        icon: Icons.location_city,
                        label: 'City',
                        value: supplierDetails!['City'] ?? 'Not provided',
                        color: const Color(0xFF10B981),
                      ),

                      LabeledText(
                        icon: Icons.public,
                        label: 'Region',
                        value: supplierDetails!['Region'] ?? 'Not provided',
                        color: const Color(0xFF8B5CF6),
                      ),

                      LabeledText(
                        icon: Icons.phone,
                        label: 'Phone Number',
                        value:
                            supplierDetails!['PhoneNumber'] ?? 'Not provided',
                        color: const Color(0xFF3B82F6),
                      ),

                      LabeledText(
                        icon: Icons.person,
                        label: 'Contact Person',
                        value:
                            supplierDetails!['ContactPerson'] ?? 'Not provided',
                        color: const Color(0xFFF59E0B),
                      ),

                      const SizedBox(height: 24),

                      // Business Information
                      Text(
                        'Business Information',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

                      LabeledText(
                        icon: Icons.business,
                        label: 'Sector',
                        value: supplierDetails!['Sector'] ?? 'Not provided',
                        color: const Color(0xFF06B6D4),
                      ),

                      LabeledText(
                        icon: Icons.tag,
                        label: 'NACE Code',
                        value: supplierDetails!['NACE'] ?? 'Not provided',
                        color: const Color(0xFFEC4899),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
