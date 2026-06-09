import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../app/app_colors.dart';
import '../data/seed_data.dart';
import '../models/listing.dart';
import '../state/app_scope.dart';
import '../widgets/app_widgets.dart';
import 'item_details_screen.dart';

class PostItemScreen extends StatefulWidget {
  const PostItemScreen({
    super.key,
    this.initialCategory = 'Electronics',
    this.onPublished,
    this.editingListing,
  });

  final String initialCategory;
  final ValueChanged<Listing>? onPublished;
  final Listing? editingListing;

  @override
  State<PostItemScreen> createState() => _PostItemScreenState();
}

class _PostItemScreenState extends State<PostItemScreen> {
  final title = TextEditingController();
  final price = TextEditingController();
  final location = TextEditingController(text: 'Juba, South Sudan');
  final description = TextEditingController();
  final picker = ImagePicker();
  final detailControllers = <String, TextEditingController>{};
  String category = 'Electronics';
  String currency = 'USD';
  List<String> existingImageUrls = [];
  List<Uint8List> imageBytes = [];
  bool publishing = false;

  @override
  void initState() {
    super.initState();
    final editing = widget.editingListing;
    category =
        editing?.category ??
        (widget.initialCategory == 'All'
            ? 'Electronics'
            : widget.initialCategory);
    if (editing != null) {
      title.text = editing.title;
      price.text = editing.price.replaceAll(RegExp(r'[^0-9.]'), '');
      currency = editing.price.toUpperCase().contains('SSP') ? 'SSP' : 'USD';
      location.text = editing.location;
      description.text = editing.description;
      existingImageUrls = editing.imageUrls.isNotEmpty
          ? [...editing.imageUrls]
          : editing.imageUrl.isEmpty
          ? []
          : [editing.imageUrl];
      imageBytes = [...editing.galleryBytes];
      for (final field in _fieldsFor(category)) {
        final value = editing.details[field.label];
        if (value != null) {
          detailControllers[field.key] = TextEditingController(text: value);
        }
      }
    }
  }

  @override
  void dispose() {
    title.dispose();
    price.dispose();
    location.dispose();
    description.dispose();
    for (final controller in detailControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final fields = _fieldsFor(category);

    final editing = widget.editingListing != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(editing ? 'Edit Listing' : 'Post an Item'),
        centerTitle: false,
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          18,
          8,
          18,
          MediaQuery.of(context).padding.bottom + 24,
        ),
        children: [
          _PostHeader(category: category, sellerCity: state.profile.city),
          const SizedBox(height: 18),
          _SectionTitle(
            icon: Icons.photo_library_outlined,
            title: 'Photos',
            subtitle:
                '${existingImageUrls.length + imageBytes.length} selected',
          ),
          const SizedBox(height: 10),
          _PhotoStrip(
            existingImageUrls: existingImageUrls,
            imageBytes: imageBytes,
            onAdd: _pickImages,
            onRemoveExisting: (index) =>
                setState(() => existingImageUrls.removeAt(index)),
            onRemove: (index) => setState(() => imageBytes.removeAt(index)),
          ),
          const SizedBox(height: 18),
          _SectionTitle(
            icon: Icons.sell_outlined,
            title: 'Listing Details',
            subtitle: 'Changes with your category',
          ),
          const SizedBox(height: 10),
          AppTextField(
            label: _titleLabel(category),
            hint: _titleHint(category),
            controller: title,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: category,
            items: categories
                .map(
                  (item) => DropdownMenuItem(
                    value: item.label,
                    child: Text(item.label),
                  ),
                )
                .toList(),
            onChanged: (value) => setState(() => category = value ?? category),
            decoration: fieldDecoration('Category'),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: AppTextField(
                  label: category == 'Jobs' ? 'Salary' : 'Price',
                  hint: category == 'Jobs' ? 'e.g. 900' : 'e.g. 5000',
                  controller: price,
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: currency,
                  items: const [
                    DropdownMenuItem(value: 'USD', child: Text('USD')),
                    DropdownMenuItem(value: 'SSP', child: Text('SSP')),
                  ],
                  onChanged: (value) =>
                      setState(() => currency = value ?? currency),
                  decoration: fieldDecoration('Currency'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AppTextField(
            label: 'Location',
            controller: location,
            suffix: Icons.location_on_outlined,
          ),
          if (fields.isNotEmpty) ...[
            const SizedBox(height: 16),
            _SectionTitle(
              icon: Icons.tune_rounded,
              title: _categoryInfoTitle(category),
              subtitle: 'Buyers see this on the listing',
            ),
            const SizedBox(height: 10),
            for (final field in fields) ...[
              AppTextField(
                label: field.label,
                hint: field.hint,
                controller: _detailController(field.key),
                keyboardType: field.keyboardType,
              ),
              const SizedBox(height: 12),
            ],
          ],
          AppTextField(
            label: 'Description',
            hint: _descriptionHint(category),
            controller: description,
            maxLines: 5,
          ),
          const SizedBox(height: 18),
          _SellerInfoPreview(
            name: state.profile.fullName,
            phone: state.profile.phone,
            city: state.profile.city,
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: publishing
                ? (editing ? 'Saving...' : 'Publishing...')
                : (editing ? 'Save Listing' : 'Publish Item'),
            icon: Icons.upload_rounded,
            onPressed: publishing ? () {} : _publish,
          ),
        ],
      ),
    );
  }

  TextEditingController _detailController(String key) {
    return detailControllers.putIfAbsent(key, TextEditingController.new);
  }

  Future<void> _pickImages() async {
    final images = await picker.pickMultiImage(
      imageQuality: 55,
      maxWidth: 1400,
      maxHeight: 1400,
    );
    if (images.isEmpty) return;
    final bytes = await Future.wait(images.map((image) => image.readAsBytes()));
    if (!mounted) return;
    setState(() => imageBytes = [...imageBytes, ...bytes]);
  }

  Future<void> _publish() async {
    if (title.text.trim().isEmpty ||
        price.text.trim().isEmpty ||
        description.text.trim().isEmpty) {
      showMessage(
        context,
        'Add a title, price, and description before publishing.',
      );
      return;
    }
    setState(() => publishing = true);
    final formattedPrice = currency == 'SSP'
        ? '${price.text.trim()} SSP'
        : price.text.trim().startsWith(r'$')
        ? price.text.trim()
        : '\$${price.text.trim()}';
    final details = <String, String>{};
    for (final field in _fieldsFor(category)) {
      final value = _detailController(field.key).text.trim();
      if (value.isNotEmpty) details[field.label] = value;
    }

    late final Listing listing;
    try {
      final state = AppScope.of(context);
      final editing = widget.editingListing;
      if (editing == null) {
        listing = await state.addListing(
          title: title.text.trim(),
          category: category,
          price: formattedPrice,
          location: location.text.trim().isEmpty
              ? 'Juba, South Sudan'
              : location.text.trim(),
          description: description.text.trim(),
          imageBytes: imageBytes,
          details: details,
        );
      } else {
        listing = await state.updateListing(
          editing.copyWith(
            title: title.text.trim(),
            category: category,
            price: formattedPrice,
            location: location.text.trim().isEmpty
                ? 'Juba, South Sudan'
                : location.text.trim(),
            description: description.text.trim(),
            sellerName: state.profile.fullName,
            sellerPhone: state.profile.phone,
            sellerEmail: state.profile.emailOrPhone,
            sellerCity: state.profile.city,
            imageUrl: existingImageUrls.isNotEmpty
                ? existingImageUrls.first
                : editing.imageUrl,
            imageUrls: existingImageUrls,
            galleryBytes: imageBytes,
            localImageBytes: imageBytes.isNotEmpty
                ? imageBytes.first
                : editing.localImageBytes,
            details: details,
          ),
        );
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => publishing = false);
      showMessage(context, _publishErrorMessage(error));
      return;
    }
    title.clear();
    price.clear();
    description.clear();
    for (final controller in detailControllers.values) {
      controller.clear();
    }
    imageBytes.clear();
    if (!mounted) return;
    setState(() => publishing = false);
    widget.onPublished?.call(listing);
    showMessage(
      context,
      widget.editingListing == null
          ? 'Published. Opening your listing.'
          : 'Listing updated.',
    );
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ItemDetailsScreen(listing: listing)),
    );
  }

  String _publishErrorMessage(Object error) {
    final text = error.toString();
    if (text.contains('listing-images')) {
      return 'Create the listing-images storage bucket in Supabase.';
    }
    if (text.contains('foreign key') || text.contains('profiles')) {
      return 'Profile setup failed. Run the latest Supabase schema, then try again.';
    }
    if (text.contains('row-level security') || text.contains('violates')) {
      return 'Supabase permission blocked publishing. Check RLS policies.';
    }
    if (text.length > 130) return '${text.substring(0, 130)}...';
    return text.isEmpty ? 'Publishing failed. Check Supabase.' : text;
  }
}

class _PostHeader extends StatelessWidget {
  const _PostHeader({required this.category, required this.sellerCity});

  final String category;
  final String sellerCity;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          colors: [AppColors.primaryDark, AppColors.primary],
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .14),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.add_business_rounded,
              color: Colors.white,
              size: 30,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Create $category Listing',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Shown near buyers in $sellerCity with your profile contact info.',
                  style: const TextStyle(color: Colors.white70, height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PhotoStrip extends StatelessWidget {
  const _PhotoStrip({
    required this.existingImageUrls,
    required this.imageBytes,
    required this.onAdd,
    required this.onRemoveExisting,
    required this.onRemove,
  });

  final List<String> existingImageUrls;
  final List<Uint8List> imageBytes;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemoveExisting;
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 118,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: existingImageUrls.length + imageBytes.length + 1,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          if (index == existingImageUrls.length + imageBytes.length) {
            return InkWell(
              onTap: onAdd,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                width: 118,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: .08),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.line),
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_a_photo_rounded,
                      size: 30,
                      color: AppColors.primary,
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Add photos',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
            );
          }
          if (index < existingImageUrls.length) {
            return _PhotoPreview(
              child: RemoteOrMemoryImage(url: existingImageUrls[index]),
              onRemove: () => onRemoveExisting(index),
            );
          }
          final imageIndex = index - existingImageUrls.length;
          return _PhotoPreview(
            child: Image.memory(imageBytes[imageIndex], fit: BoxFit.cover),
            onRemove: () => onRemove(imageIndex),
          );
        },
      ),
    );
  }
}

class _PhotoPreview extends StatelessWidget {
  const _PhotoPreview({required this.child, required this.onRemove});

  final Widget child;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(width: 118, height: 118, child: child),
        ),
        Positioned(
          top: 8,
          right: 8,
          child: InkWell(
            onTap: onRemove,
            child: const CircleAvatar(
              radius: 14,
              backgroundColor: Colors.white,
              child: Icon(Icons.close, size: 16, color: AppColors.primary),
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w900),
          ),
        ),
        Text(subtitle, style: const TextStyle(color: AppColors.muted)),
      ],
    );
  }
}

class _SellerInfoPreview extends StatelessWidget {
  const _SellerInfoPreview({
    required this.name,
    required this.phone,
    required this.city,
  });

  final String name;
  final String phone;
  final String city;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: AppColors.primary,
            child: Icon(Icons.person, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.w900)),
                Text(
                  '$city - $phone',
                  style: const TextStyle(color: AppColors.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryField {
  const _CategoryField(this.key, this.label, this.hint, {this.keyboardType});

  final String key;
  final String label;
  final String hint;
  final TextInputType? keyboardType;
}

List<_CategoryField> _fieldsFor(String category) {
  switch (category) {
    case 'Home':
    case 'Property':
      return const [
        _CategoryField('type', 'Type', 'Apartment, house, shop, land'),
        _CategoryField(
          'rooms',
          'Rooms',
          'e.g. 3',
          keyboardType: TextInputType.number,
        ),
        _CategoryField(
          'baths',
          'Baths',
          'e.g. 2',
          keyboardType: TextInputType.number,
        ),
        _CategoryField('amenities', 'Amenities', 'Water, power, parking'),
      ];
    case 'Jobs':
      return const [
        _CategoryField('company', 'Company', 'e.g. Nile Logistics'),
        _CategoryField(
          'job_type',
          'Job Type',
          'Full-time, part-time, contract',
        ),
        _CategoryField(
          'salary_period',
          'Salary Period',
          'Monthly, weekly, daily',
        ),
        _CategoryField(
          'requirements',
          'Requirements',
          'Skills or experience needed',
        ),
      ];
    case 'Services':
      return const [
        _CategoryField(
          'service_type',
          'Service Type',
          'Cleaning, repair, delivery',
        ),
        _CategoryField(
          'availability',
          'Availability',
          'Weekdays, weekends, 24/7',
        ),
        _CategoryField('experience', 'Experience', 'e.g. 4 years'),
        _CategoryField('service_area', 'Service Area', 'Juba, Munuki, Gudele'),
      ];
    default:
      return const [];
  }
}

String _titleLabel(String category) {
  if (category == 'Jobs') return 'Job Title';
  if (category == 'Services') return 'Service Title';
  if (category == 'Home' || category == 'Property') return 'Property Title';
  return 'Title';
}

String _titleHint(String category) {
  if (category == 'Jobs') return 'e.g. Sales assistant';
  if (category == 'Services') return 'e.g. Phone repair service';
  if (category == 'Home' || category == 'Property') {
    return 'e.g. 2 bedroom apartment';
  }
  return 'e.g. Toyota Camry 2015';
}

String _descriptionHint(String category) {
  if (category == 'Jobs') {
    return 'Describe the role, benefits, and how to apply.';
  }
  if (category == 'Services') {
    return 'Describe what you offer and how buyers can book.';
  }
  if (category == 'Home' || category == 'Property') {
    return 'Describe the rooms, location, utilities, and lease terms.';
  }
  return 'Describe your item clearly.';
}

String _categoryInfoTitle(String category) {
  if (category == 'Jobs') return 'Job Information';
  if (category == 'Services') return 'Service Information';
  return 'Home Information';
}
