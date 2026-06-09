import 'package:flutter/material.dart';

import '../app/app_colors.dart';
import '../data/seed_data.dart';
import '../state/app_scope.dart';
import '../widgets/app_widgets.dart';
import 'item_details_screen.dart';

const _southSudanStates = [
  'All South Sudan',
  'Central Equatoria',
  'Eastern Equatoria',
  'Western Equatoria',
  'Jonglei',
  'Unity',
  'Upper Nile',
  'Lakes',
  'Warrap',
  'Western Bahr el Ghazal',
  'Northern Bahr el Ghazal',
];

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key, required this.initialCategory});

  final String initialCategory;

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  late String category = widget.initialCategory;
  final search = TextEditingController();
  String sortMode = 'Newest';
  String selectedState = 'All South Sudan';
  bool hasImageOnly = false;

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    var items = state.byCategory(category, query: search.text);
    if (hasImageOnly) {
      items = items
          .where((i) => i.imageUrl.isNotEmpty || i.galleryBytes.isNotEmpty)
          .toList();
    }
    if (selectedState != 'All South Sudan') {
      final stateName = selectedState.toLowerCase();
      items = items
          .where((i) => i.location.toLowerCase().contains(stateName))
          .toList();
    }
    double parsePrice(String price) {
      final match = RegExp(r'([0-9,.]+)').firstMatch(price.replaceAll(',', ''));
      if (match == null) return 0;
      return double.tryParse(match.group(1) ?? '') ?? 0;
    }

    if (sortMode == 'Promoted') {
      items.sort((a, b) => (b.promoted ? 1 : 0).compareTo(a.promoted ? 1 : 0));
    } else if (sortMode == 'Price high') {
      items.sort((a, b) => parsePrice(b.price).compareTo(parsePrice(a.price)));
    } else if (sortMode == 'Price low') {
      items.sort((a, b) => parsePrice(a.price).compareTo(parsePrice(b.price)));
    }

    return Scaffold(
      appBar: AppBar(title: Text(category)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
            child: SearchBox(
              controller: search,
              onChanged: (_) => setState(() {}),
            ),
          ),
          SizedBox(
            height: 46,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              scrollDirection: Axis.horizontal,
              itemCount: categories.length + 1,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final label = index == 0 ? 'All' : categories[index - 1].label;
                return FilterChip(
                  selected: label == category,
                  label: Text(label),
                  onSelected: (_) => setState(() => category = label),
                );
              },
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? const EmptyState(message: 'No listings match your filters.')
                : ListView.separated(
                    padding: EdgeInsets.fromLTRB(
                      18,
                      18,
                      18,
                      MediaQuery.of(context).padding.bottom + 18,
                    ),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 14),
                    itemBuilder: (context, index) => ListingRow(
                      listing: items[index],
                      saved: state.isSaved(items[index].id),
                      onSave: () => state.toggleSaved(items[index].id),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              ItemDetailsScreen(listing: items[index]),
                        ),
                      ),
                    ),
                  ),
          ),
          SafeArea(
            top: false,
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: AppColors.line)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextButton.icon(
                      onPressed: _showSortAndFilter,
                      icon: const Icon(Icons.tune_rounded),
                      label: Text(
                        sortMode == 'Newest' &&
                                selectedState == 'All South Sudan' &&
                                !hasImageOnly
                            ? 'Sort & Filter'
                            : 'Filters on',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showSortAndFilter() {
    var draftSort = sortMode;
    var draftState = selectedState;
    var draftImageOnly = hasImageOnly;
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
          child: ListView(
            shrinkWrap: true,
            children: [
              Text(
                'Sort and filter',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: draftSort,
                decoration: fieldDecoration('Sort by'),
                items: const [
                  DropdownMenuItem(value: 'Newest', child: Text('Newest')),
                  DropdownMenuItem(
                    value: 'Promoted',
                    child: Text('Promoted first'),
                  ),
                  DropdownMenuItem(
                    value: 'Price high',
                    child: Text('Price high to low'),
                  ),
                  DropdownMenuItem(
                    value: 'Price low',
                    child: Text('Price low to high'),
                  ),
                ],
                onChanged: (value) =>
                    setSheetState(() => draftSort = value ?? draftSort),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: draftState,
                decoration: fieldDecoration('State'),
                items: _southSudanStates
                    .map(
                      (value) =>
                          DropdownMenuItem(value: value, child: Text(value)),
                    )
                    .toList(),
                onChanged: (value) =>
                    setSheetState(() => draftState = value ?? draftState),
              ),
              const SizedBox(height: 6),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Listings with photos only'),
                value: draftImageOnly,
                onChanged: (value) =>
                    setSheetState(() => draftImageOnly = value ?? false),
              ),
              const SizedBox(height: 12),
              PrimaryButton(
                label: 'Apply',
                icon: Icons.check_rounded,
                onPressed: () {
                  setState(() {
                    sortMode = draftSort;
                    selectedState = draftState;
                    hasImageOnly = draftImageOnly;
                  });
                  Navigator.pop(sheetContext);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
