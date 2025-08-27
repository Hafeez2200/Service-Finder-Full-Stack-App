import 'package:cat_image_app/widgets/labeled_text.dart';
import 'package:cat_image_app/screens/supplier_details_screen.dart';
import 'package:flutter/material.dart';

class ResultsScreen extends StatelessWidget {
  final List<dynamic> results;

  const ResultsScreen({super.key, required this.results});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFE2EAF2),
      appBar: AppBar(
        title: const Text("Search Results"),
        backgroundColor: theme.appBarTheme.backgroundColor ?? (isDark ? const Color(0xFF1E293B) : Colors.white),
        foregroundColor: isDark ? Colors.white : const Color(0xFF1E293B),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView.builder(
          itemCount: results.length,
          itemBuilder: (context, index) {
            final item = results[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 20),
              elevation: 2,
              color: theme.cardColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SupplierDetailsScreen(
                        supplierId: item['SupplierID']?.toString() ?? '',
                        supplierName: item['SupplierName'] ?? 'Unknown Supplier',
                      ),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item['SupplierName'] ?? 'No Name',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_ios,
                            size: 16,
                            color: theme.textTheme.bodyMedium?.color?.withOpacity(0.5),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      LabeledText(
                        icon: Icons.location_on,
                        label: 'Address',
                        value: item['Address'] ?? '',
                        color: const Color(0xFFEF4444),
                      ),
                      LabeledText(
                        icon: Icons.location_city,
                        label: 'City',
                        value: item['City'] ?? '',
                        color: const Color(0xFF10B981),
                      ),
                      LabeledText(
                        icon: Icons.public,
                        label: 'Region',
                        value: item['Region'] ?? '',
                        color: const Color(0xFF8B5CF6),
                      ),
                      LabeledText(
                        icon: Icons.phone,
                        label: 'Phone',
                        value: item['PhoneNumber'] ?? '',
                        color: const Color(0xFF3B82F6),
                      ),
                      LabeledText(
                        icon: Icons.person,
                        label: 'Contact Person',
                        value: item['ContactPerson'] ?? '',
                        color: const Color(0xFFF59E0B),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: theme.primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Tap to view details',
                          style: TextStyle(
                            color: theme.primaryColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}