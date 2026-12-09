import 'package:flutter/material.dart';

import '../../models/place.dart';
import '../constants/app_colors.dart';

/// A tappable, input-looking row that opens a picker (city, date...).
class PickerField extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool isPlaceholder;
  final VoidCallback onTap;

  const PickerField({
    super.key,
    required this.icon,
    required this.text,
    required this.onTap,
    this.isPlaceholder = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 15),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary, size: 21),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  color: isPlaceholder ? AppColors.grey : AppColors.charcoal,
                ),
              ),
            ),
            const Icon(Icons.keyboard_arrow_down, color: AppColors.grey),
          ],
        ),
      ),
    );
  }
}

/// Bottom sheet with a search box. Returns the chosen [Place] (or null).
Future<Place?> showPlacePicker(
  BuildContext context, {
  required String title,
  required List<Place> places,
  String? selectedId,
  Place? extraFirst,
}) {
  return showModalBottomSheet<Place>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (_) => _PlacePickerSheet(
      title: title,
      places: places,
      selectedId: selectedId,
      extraFirst: extraFirst,
    ),
  );
}

class _PlacePickerSheet extends StatefulWidget {
  final String title;
  final List<Place> places;
  final String? selectedId;
  final Place? extraFirst;

  const _PlacePickerSheet({
    required this.title,
    required this.places,
    this.selectedId,
    this.extraFirst,
  });

  @override
  State<_PlacePickerSheet> createState() => _PlacePickerSheetState();
}

class _PlacePickerSheetState extends State<_PlacePickerSheet> {
  String _filter = '';

  @override
  Widget build(BuildContext context) {
    final f = _filter.trim().toLowerCase();
    final shown = widget.places
        .where((p) => f.isEmpty || p.name.toLowerCase().contains(f))
        .toList();
    final items = <Place>[
      if (widget.extraFirst != null && f.isEmpty) widget.extraFirst!,
      ...shown,
    ];

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.72,
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                onChanged: (v) => setState(() => _filter = v),
                decoration: const InputDecoration(
                  hintText: 'Search',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: items.isEmpty
                  ? const Center(child: Text('No matching place'))
                  : ListView.builder(
                      itemCount: items.length,
                      itemBuilder: (context, i) {
                        final p = items[i];
                        final selected = p.id == widget.selectedId;
                        return ListTile(
                          leading: Icon(
                            Icons.place_outlined,
                            color: selected
                                ? AppColors.primary
                                : AppColors.grey,
                          ),
                          title: Text(p.name),
                          subtitle: Text(p.region),
                          trailing: selected
                              ? const Icon(
                                  Icons.check,
                                  color: AppColors.primary,
                                )
                              : null,
                          onTap: () => Navigator.pop(context, p),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
