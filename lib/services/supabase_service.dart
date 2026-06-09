import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/chat_message.dart';
import '../models/listing.dart';
import '../models/user_profile.dart';

class SupabaseNotConfiguredException implements Exception {
  final String message;
  SupabaseNotConfiguredException([
    this.message =
        'Supabase is not configured. Set SUPABASE_URL and SUPABASE_ANON_KEY via --dart-define.',
  ]);

  @override
  String toString() => message;
}

class SupabaseEmailDeliveryException implements Exception {
  @override
  String toString() =>
      'Supabase could not send the email. In Supabase Auth, configure SMTP or turn off email confirmation while testing.';
}

class SupabaseService {
  static const url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://xylcluyfexeyqwwlrjfb.supabase.co',
  );
  static const anonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable_RDsIeguviN76iWWsE_IZgQ_pMRfj27V',
  );

  static bool get isConfigured => url.startsWith('http') && anonKey.isNotEmpty;

  SupabaseClient? get _client {
    if (!isConfigured) return null;
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  bool get emailVerified => _client?.auth.currentUser?.emailConfirmedAt != null;
  bool get isAuthenticated => _client?.auth.currentUser != null;
  bool get isReady => _client != null;
  String? get currentUserId => _client?.auth.currentUser?.id;
  String? get currentUserEmail => _client?.auth.currentUser?.email;
  Stream<AuthState> get authStateChanges =>
      _client?.auth.onAuthStateChange ?? const Stream.empty();

  Future<void> signUp(UserProfile profile, String password) async {
    final client = _client;
    if (client == null) throw SupabaseNotConfiguredException();
    final response = await _authCall(
      () => client.auth.signUp(
        email: profile.emailOrPhone.contains('@') ? profile.emailOrPhone : null,
        phone: profile.emailOrPhone.contains('@') ? null : profile.emailOrPhone,
        password: password,
        emailRedirectTo: _redirectTo,
        data: {
          'full_name': profile.fullName,
          'email_or_phone': profile.emailOrPhone,
          'phone': profile.phone,
          'city': profile.city,
          'bio': profile.bio,
        },
      ),
    );
    if (response.session != null || currentUserId != null) {
      await upsertProfile(profile);
    }
  }

  Future<void> signIn(String emailOrPhone, String password) async {
    final client = _client;
    if (client == null) throw SupabaseNotConfiguredException();
    final AuthResponse response;
    if (emailOrPhone.contains('@')) {
      response = await _authCall(
        () => client.auth.signInWithPassword(
          email: emailOrPhone,
          password: password,
        ),
      );
    } else {
      response = await _authCall(
        () => client.auth.signInWithPassword(
          phone: emailOrPhone,
          password: password,
        ),
      );
    }
    final profile = await fetchProfile();
    if (profile == null && response.user != null) {
      final metadata = response.user!.userMetadata ?? const {};
      await upsertProfile(
        UserProfile(
          fullName: metadata['full_name']?.toString() ?? emailOrPhone,
          emailOrPhone:
              metadata['email_or_phone']?.toString() ?? emailOrPhone.trim(),
          phone: metadata['phone']?.toString() ?? '',
          city: metadata['city']?.toString() ?? 'Juba',
          bio: metadata['bio']?.toString() ?? '',
        ),
      );
    }
  }

  Future<void> signOut() async {
    final client = _client;
    if (client == null) throw SupabaseNotConfiguredException();
    await client.auth.signOut();
  }

  Future<void> sendPasswordReset(String email) async {
    final client = _client;
    if (client == null) throw SupabaseNotConfiguredException();
    await _authCall(
      () => client.auth.resetPasswordForEmail(email, redirectTo: _redirectTo),
    );
  }

  Future<void> updatePassword(String password) async {
    final client = _client;
    if (client == null) throw SupabaseNotConfiguredException();
    await _authCall(
      () => client.auth.updateUser(UserAttributes(password: password)),
    );
  }

  Future<UserProfile?> fetchProfile() async {
    final client = _client;
    final user = client?.auth.currentUser;
    if (client == null || user == null) return null;
    try {
      final row = await client
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();
      if (row == null) return null;
      return UserProfile(
        fullName:
            row['full_name']?.toString() ??
            user.userMetadata?['full_name']?.toString() ??
            user.email ??
            user.phone ??
            'SukJuba User',
        emailOrPhone:
            row['email_or_phone']?.toString() ?? user.email ?? user.phone ?? '',
        phone: row['phone']?.toString() ?? user.phone ?? '',
        city: row['city']?.toString() ?? 'Juba',
        bio: row['bio']?.toString() ?? '',
        trustedSellerStatus: row['trusted_seller_status']?.toString() ?? 'none',
        avatarUrl: row['avatar_url']?.toString() ?? '',
      );
    } catch (_) {
      return null;
    }
  }

  Future<List<Listing>> fetchListings() async {
    final client = _client;
    if (client == null) return const [];
    final rows = await client
        .from('listings')
        .select()
        .order('created_at', ascending: false);
    return rows.map(_listingFromRow).toList();
  }

  Stream<List<Listing>> listingStream() {
    final client = _client;
    if (client == null) return const Stream.empty();
    return client
        .from('listings')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .map((rows) => rows.map(_listingFromRow).toList());
  }

  Future<Listing> createListing(Listing listing) async {
    final client = _client;
    if (client == null) return listing;
    final currency = listing.price.toUpperCase().contains('SSP')
        ? 'SSP'
        : 'USD';
    final uploaded = <String>[];
    for (var index = 0; index < listing.galleryBytes.length; index++) {
      final path =
          '${currentUserId ?? 'guest'}/${DateTime.now().millisecondsSinceEpoch}-$index.jpg';
      final url = await uploadImage(
        bucket: 'listing-images',
        path: path,
        bytes: listing.galleryBytes[index],
      );
      if (url != null) uploaded.add(url);
    }
    final imageUrls = uploaded.isNotEmpty
        ? uploaded
        : listing.imageUrl.isEmpty
        ? <String>[]
        : [listing.imageUrl];

    final insertRow = {
      'seller_id': currentUserId,
      'title': listing.title,
      'description': listing.description,
      'category': listing.category,
      'price': listing.price.replaceAll(RegExp(r'[^0-9.]'), ''),
      'currency': currency,
      'location': listing.location,
      'image_urls': imageUrls,
      'seller_name': listing.sellerName,
      'seller_phone': listing.sellerPhone,
      'seller_email': listing.sellerEmail,
      'seller_city': listing.sellerCity,
      'details': listing.details,
    };
    final row = await _insertListingCompat(client, insertRow);
    return _listingFromRow(row);
  }

  Future<Map<String, dynamic>> _insertListingCompat(
    SupabaseClient client,
    Map<String, dynamic> row,
  ) async {
    final remaining = Map<String, dynamic>.from(row);
    for (var attempts = 0; attempts < 8; attempts++) {
      try {
        return await client
            .from('listings')
            .insert(remaining)
            .select()
            .single();
      } on PostgrestException catch (error) {
        final missing = _missingColumnFrom(error.message);
        if (missing == null || !remaining.containsKey(missing)) rethrow;
        remaining.remove(missing);
      }
    }
    return await client.from('listings').insert(remaining).select().single();
  }

  String? _missingColumnFrom(String message) {
    final match = RegExp(
      r"Could not find the '([^']+)' column",
      caseSensitive: false,
    ).firstMatch(message);
    return match?.group(1);
  }

  Future<void> upsertProfile(
    UserProfile profile, {
    Uint8List? photoBytes,
  }) async {
    final client = _client;
    final userId = currentUserId;
    if (client == null || userId == null) return;
    String? avatarUrl;
    if (photoBytes != null) {
      avatarUrl = await uploadImage(
        bucket: 'profile-images',
        path: '$userId/avatar.jpg',
        bytes: photoBytes,
      );
    }
    final row = {
      'id': userId,
      'full_name': profile.fullName,
      'email_or_phone': profile.emailOrPhone,
      'phone': profile.phone,
      'city': profile.city,
      'bio': profile.bio,
      'updated_at': DateTime.now().toIso8601String(),
    };
    if (avatarUrl != null) row['avatar_url'] = avatarUrl;
    await client.from('profiles').upsert(row);
  }

  Future<void> submitReview({
    required int rating,
    required String title,
    required String body,
    required UserProfile profile,
  }) async {
    final client = _client;
    if (client == null) return;
    await client.from('app_reviews').insert({
      'rating': rating,
      'title': title,
      'body': body,
      'user_id': currentUserId,
      'user_name': profile.fullName,
      'user_email': profile.emailOrPhone,
    });
  }

  Future<void> submitSupportIssue({
    required String topic,
    required String subject,
    required String message,
    required UserProfile profile,
  }) async {
    final client = _client;
    if (client == null) return;
    await client.from('support_issues').insert({
      'topic': topic,
      'subject': subject,
      'message': message,
      'user_id': currentUserId,
      'user_name': profile.fullName,
      'user_email': profile.emailOrPhone,
    });
  }

  Future<void> submitWantedPost({
    required String title,
    required String category,
    required String budget,
    required String location,
    required String description,
    required UserProfile profile,
  }) async {
    final client = _client;
    if (client == null) return;
    await client.from('wanted_posts').insert({
      'title': title,
      'category': category,
      'budget': budget,
      'location': location,
      'description': description,
      'user_id': currentUserId,
      'user_name': profile.fullName,
      'user_email': profile.emailOrPhone,
      'user_phone': profile.phone,
    });
  }

  Future<void> submitTrustedSellerRequest({
    required UserProfile profile,
    required String idType,
    required String idNumber,
    required String businessName,
    required String marketLocation,
    required String reason,
  }) async {
    final client = _client;
    final userId = currentUserId;
    if (client == null || userId == null) return;
    await client.from('trusted_seller_requests').insert({
      'user_id': userId,
      'full_name': profile.fullName,
      'email_or_phone': profile.emailOrPhone,
      'phone': profile.phone,
      'city': profile.city,
      'id_type': idType,
      'id_number': idNumber,
      'business_name': businessName,
      'market_location': marketLocation,
      'reason': reason,
      'status': 'pending',
    });
    await client
        .from('profiles')
        .update({
          'trusted_seller_status': 'pending',
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', userId);
  }

  Future<void> saveChatMessage({
    required String listingId,
    required String body,
    Uint8List? imageBytes,
  }) async {
    final client = _client;
    if (client == null) return;
    String? imageUrl;
    if (imageBytes != null) {
      imageUrl = await uploadImage(
        bucket: 'chat-images',
        path:
            '${currentUserId ?? 'guest'}/$listingId-${DateTime.now().millisecondsSinceEpoch}.jpg',
        bytes: imageBytes,
      );
    }
    await client.from('chat_messages').insert({
      'listing_id': listingId,
      'sender_id': currentUserId,
      'body': body,
      'image_url': imageUrl,
    });
  }

  Future<List<ChatMessage>> fetchChatMessages(String listingId) async {
    final client = _client;
    if (client == null) return const [];
    try {
      final rows = await client
          .from('chat_messages')
          .select()
          .eq('listing_id', listingId)
          .order('created_at', ascending: true);
      return rows.map(_chatMessageFromRow).toList();
    } catch (_) {
      return const [];
    }
  }

  Future<Set<String>> fetchSavedListingIds() async {
    final client = _client;
    final userId = currentUserId;
    if (client == null || userId == null) return {};
    try {
      final rows = await client
          .from('saved_listings')
          .select('listing_id')
          .eq('user_id', userId);
      return rows.map((row) => row['listing_id'].toString()).toSet();
    } catch (_) {
      return {};
    }
  }

  Future<void> setSavedListing(String listingId, bool saved) async {
    final client = _client;
    final userId = currentUserId;
    if (client == null || userId == null) return;
    if (saved) {
      await client.from('saved_listings').upsert({
        'user_id': userId,
        'listing_id': listingId,
      });
    } else {
      await client
          .from('saved_listings')
          .delete()
          .eq('user_id', userId)
          .eq('listing_id', listingId);
    }
  }

  Stream<List<ChatMessage>> chatMessageStream(String listingId) {
    final client = _client;
    if (client == null) return const Stream.empty();
    return client
        .from('chat_messages')
        .stream(primaryKey: ['id'])
        .eq('listing_id', listingId)
        .order('created_at', ascending: true)
        .map((rows) => rows.map(_chatMessageFromRow).toList());
  }

  Future<String?> uploadImage({
    required String bucket,
    required String path,
    required Uint8List bytes,
  }) async {
    final client = _client;
    if (client == null) return null;
    try {
      await client.storage
          .from(bucket)
          .uploadBinary(
            path,
            bytes,
            fileOptions: const FileOptions(upsert: true),
          );
      return client.storage.from(bucket).getPublicUrl(path);
    } catch (_) {
      return null;
    }
  }

  Listing _listingFromRow(Map<String, dynamic> row) {
    final images = row['image_urls'];
    final imageUrls = images is List
        ? images.map((image) => image.toString()).toList()
        : <String>[];
    final details = row['details'];
    return Listing(
      id: row['id'].toString(),
      title: row['title']?.toString() ?? 'Untitled item',
      category: row['category']?.toString() ?? 'More',
      price: _formatPrice(row['price'], row['currency']),
      location: row['location']?.toString() ?? 'Juba, South Sudan',
      imageUrl: imageUrls.isNotEmpty
          ? imageUrls.first
          : 'https://images.unsplash.com/photo-1556742049-0cfed4f6a45d?auto=format&fit=crop&w=800&q=80',
      imageUrls: imageUrls,
      sellerName: row['seller_name']?.toString() ?? 'Seller',
      sellerPhone: row['seller_phone']?.toString() ?? '',
      sellerEmail: row['seller_email']?.toString() ?? '',
      sellerCity: row['seller_city']?.toString() ?? 'Juba',
      time: 'Online',
      description: row['description']?.toString() ?? '',
      sellerId: row['seller_id']?.toString(),
      details: details is Map
          ? details.map(
              (key, value) => MapEntry(key.toString(), value.toString()),
            )
          : const {},
    );
  }

  ChatMessage _chatMessageFromRow(Map<String, dynamic> row) {
    final createdAt = DateTime.tryParse(row['created_at']?.toString() ?? '');
    return ChatMessage(
      id: row['id']?.toString(),
      body: row['body']?.toString() ?? '',
      mine: row['sender_id']?.toString() == currentUserId,
      imageUrl: row['image_url']?.toString(),
      createdAt: createdAt,
    );
  }

  String _formatPrice(Object? price, Object? currency) {
    final value = price?.toString() ?? '';
    final code = currency?.toString().toUpperCase() ?? 'USD';
    if (value.isEmpty) return code == 'SSP' ? 'SSP 0' : '\$0';
    if (code == 'SSP') return '$value SSP';
    return value.startsWith(r'$') ? value : '\$$value';
  }

  String get _redirectTo {
    final origin = Uri.base.origin;
    if (origin.startsWith('http')) return origin;
    return 'sukjuba://auth-callback';
  }

  Future<T> _authCall<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (error) {
      final text = error.toString().toLowerCase();
      if (text.contains('error sending confirmation email') ||
          text.contains('error sending recovery email') ||
          text.contains('unexpected_failure')) {
        throw SupabaseEmailDeliveryException();
      }
      rethrow;
    }
  }

  Future<Listing> updateListing(Listing listing) async {
    final client = _client;
    if (client == null) return listing;
    
    final updateRow = {
      'title': listing.title,
      'description': listing.description,
      'category': listing.category,
      'price': listing.price.replaceAll(RegExp(r'[^0-9.]'), ''),
      'location': listing.location,
      'updated_at': DateTime.now().toIso8601String(),
    };
    
    await client
        .from('listings')
        .update(updateRow)
        .eq('id', listing.id);
    
    return listing;
  }

  Future<void> setListingPromoted(String listingId, bool promoted) async {
    final client = _client;
    if (client == null) return;
    
    await client
        .from('listings')
        .update({
          'promoted': promoted,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', listingId);
  }

  Future<void> deleteListing(String listingId) async {
    final client = _client;
    if (client == null) return;
    
    await client
        .from('listings')
        .delete()
        .eq('id', listingId);
  }

  Future<List<Map<String, dynamic>>> fetchProfilesForAdmin() async {
    final client = _client;
    if (client == null) return [];
    
    try {
      final rows = await client
          .from('profiles')
          .select()
          .order('created_at', ascending: false)
          .limit(50);
      return rows.cast<Map<String, dynamic>>();
    } catch (_) {
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> fetchTrustedRequestsForAdmin() async {
    final client = _client;
    if (client == null) return [];
    
    try {
      final rows = await client
          .from('trusted_seller_requests')
          .select()
          .eq('status', 'pending')
          .order('created_at', ascending: false);
      return rows.cast<Map<String, dynamic>>();
    } catch (_) {
      return [];
    }
  }

  Future<void> reviewTrustedRequest({
    required String requestId,
    required String userId,
    required String status,
  }) async {
    final client = _client;
    if (client == null) return;
    
    await client
        .from('trusted_seller_requests')
        .update({
          'status': status,
          'reviewed_at': DateTime.now().toIso8601String(),
        })
        .eq('id', requestId);
    
    if (status == 'approved') {
      await client
          .from('profiles')
          .update({
            'trusted_seller_status': 'verified',
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', userId);
    }
  }

  Future<Set<String>> fetchChatListingIds() async {
    final client = _client;
    final userId = currentUserId;
    if (client == null || userId == null) return {};
    
    try {
      final rows = await client
          .from('chat_messages')
          .select('listing_id')
          .eq('sender_id', userId);
      return rows.map((row) => row['listing_id'].toString()).toSet();
    } catch (_) {
      return {};
    }
  }

  Future<void> signInWithGoogle() async {}
}
