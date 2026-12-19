import 'package:flutter/material.dart';
import 'package:travo_flutter/widgets/location_search_sheet.dart';

class SearchSection extends StatelessWidget {
  const SearchSection({super.key});

  void _openLocationSearch(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const LocationSearchSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _openLocationSearch(context),
      child: Container(
        height: 52, // Increased height
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
        ), // Proper internal padding
        decoration: BoxDecoration(
          color: const Color(0xFFF9FAFB), // Soft background color
          borderRadius: BorderRadius.circular(16), // Smooth rounded corners
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment:
              CrossAxisAlignment.center, // Vertically center alignment
          children: [
            const Icon(
              Icons.search,
              color: Color(0xFF1F2937), // Darker gray/black for contrast
              size: 24,
            ),
            const SizedBox(width: 12), // Clear spacing between icon and text
            Expanded(
              child: Text(
                "Where to?",
                style: TextStyle(
                  color: Colors.grey.shade600, // Medium gray, not too light
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.access_time, size: 16, color: Color(0xFF4B5563)),
                  SizedBox(width: 4),
                  Text(
                    "Now",
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF4B5563),
                    ),
                  ),
                  Icon(
                    Icons.keyboard_arrow_down,
                    size: 16,
                    color: Color(0xFF4B5563),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
