import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/seed_data.dart';
import '../models/app_notification.dart';
import '../models/chat_message.dart';
import '../models/listing.dart';
import '../models/user_profile.dart';
import '../models/wanted_post.dart';
import '../services/supabase_service.dart';

class AppState extends ChangeNotifier {
  AppState({SupabaseService? supabase})
    : _supabase = supabase ?? SupabaseService();

  static const _startupTimeout = Duration(seconds: 8);

  final SupabaseService _supabase;
  StreamSubscription<List<Listing>>? _listingSubscription;
  StreamSubscription<dynamic>? _authSubscription;
  final Map<String, StreamSubscription<List<ChatMessage>>> _chatSubscriptions =
      {};
  int _nextListing = 100;
  bool ready = false;
  bool offlineMode = false;
  bool onboardingSeen = false;
  bool get isAuthenticated => _supabase.isAuthenticated;
  bool get hasSupabase => _supabase.isReady;
  String? get currentUserId => _supabase.currentUserId;
  String? get currentUserEmail => _supabase.currentUserEmail;
  ThemeMode themeMode = ThemeMode.light;
  Uint8List? profilePhotoBytes;

  UserProfile profile = const UserProfile(
    fullName: 'James Deng',
    emailOrPhone: 'james@sukjuba.com',
    phone: '+211 912 000 120',
    city: 'Juba',
    bio: 'Buyer and seller around Juba.',
  );

  final List<Listing> listings = [...seedListings];
  final List<WantedPost> wantedPosts = [];
  final List<AppNotification> notifications = [];
  final Set<String> deletedListingIds = {};
  final List<Map<String, dynamic>> localSupportIssues = [];
  final Set<String> savedIds = {'car-1', 'phone-2'};
  final Map<String, List<ChatMessage>> chats = {};

  bool get emailVerified => _supabase.emailVerified;

  Future<void> initialize() async {
    await loadPreferences();
    await hydrateSession().timeout(
      _startupTimeout,
      onTimeout: () => offlineMode = true,
    );
    _authSubscription?.cancel();
    _authSubscription = _supabase.authStateChanges.listen((_) async {
      await hydrateSession().timeout(
        _startupTimeout,
        onTimeout: () => offlineMode = true,
      );
    });
    ready = true;
    notifyListeners();
  }

  Future<void> hydrateSession() async {
    try {
      final remoteProfile = await _supabase.fetchProfile();
      if (remoteProfile != null) {
        profile = remoteProfile;
      }
      final remoteSaved = await _supabase.fetchSavedListingIds();
      if (remoteSaved.isNotEmpty) {
        savedIds
          ..clear()
          ..addAll(remoteSaved);
      }
      await syncNotificationsFromSupabase();
      await syncFromSupabase();
      await loadChatSummaries().timeout(_startupTimeout, onTimeout: () {});
    } catch (_) {
      // Keep the app usable with seed/local content if remote startup fails.
      offlineMode = true;
    }
    notifyListeners();
  }

  void startRealtimeListings() {
    _listingSubscription?.cancel();
    _listingSubscription = _supabase.listingStream().listen((remote) {
      if (remote.isEmpty) return;
      final visibleRemote = remote
          .where((item) => !deletedListingIds.contains(item.id))
          .toList();
      listings
        ..clear()
        ..addAll(visibleRemote);
      notifyListeners();
    });
  }

  List<Listing> savedListings() {
    return listings.where((item) => savedIds.contains(item.id)).toList();
  }

  List<Listing> byCategory(String category, {String query = ''}) {
    final result = listings.where((item) {
      final categoryMatch = category == 'All' || item.category == category;
      return categoryMatch && item.matches(query);
    }).toList();
    result.sort((a, b) => a.title.compareTo(b.title));
    return result;
  }

  List<Listing> myListings() {
    return listings.where((item) {
      if (currentUserId != null && item.sellerId == currentUserId) return true;
      return item.sellerEmail.isNotEmpty &&
          item.sellerEmail == profile.emailOrPhone;
    }).toList();
  }

  int get activeChatCount =>
      chats.values.where((messages) => messages.isNotEmpty).length;
  int get notificationCount =>
      notifications.where((notification) => !notification.read).length;

  void applyLocalAuth({
    required String fullName,
    required String emailOrPhone,
    required String phone,
    required String city,
  }) {
    final fallback = emailOrPhone.contains('@')
        ? emailOrPhone.split('@').first
        : emailOrPhone;
    profile = profile.copyWith(
      fullName: fullName.trim().isEmpty ? fallback : fullName.trim(),
      emailOrPhone: emailOrPhone.trim(),
      phone: phone.trim().isEmpty ? profile.phone : phone.trim(),
      city: city.trim().isEmpty ? 'Juba' : city.trim(),
    );
    notifyListeners();
  }

  Future<void> signUp({
    required String fullName,
    required String emailOrPhone,
    required String phone,
    required String city,
    required String password,
  }) async {
    applyLocalAuth(
      fullName: fullName,
      emailOrPhone: emailOrPhone,
      phone: phone,
      city: city,
    );
    await _supabase.signUp(profile, password);
  }

  Future<void> signIn({
    required String emailOrPhone,
    required String password,
  }) async {
    applyLocalAuth(
      fullName: '',
      emailOrPhone: emailOrPhone,
      phone: profile.phone,
      city: profile.city,
    );
    await _supabase.signIn(emailOrPhone, password);
    try {
      final remoteProfile = await _supabase.fetchProfile();
      if (remoteProfile != null) profile = remoteProfile;
      await syncFromSupabase();
      await loadChatSummaries();
    } catch (_) {
      offlineMode = true;
    }
  }

  Future<void> signInWithGoogle() async {
    await _supabase.signInWithGoogle();
    // After OAuth flow the auth state listener will trigger hydrateSession.
  }

  Future<void> signOut() async {
    await _supabase.signOut();
    for (final subscription in _chatSubscriptions.values) {
      await subscription.cancel();
    }
    _chatSubscriptions.clear();
    chats.clear();
    notifyListeners();
  }

  Future<void> sendPasswordReset(String email) {
    return _supabase.sendPasswordReset(email.trim());
  }

  Future<void> updatePassword(String password) {
    return _supabase.updatePassword(password);
  }

  Future<void> updateProfile(UserProfile value, {Uint8List? photoBytes}) async {
    profile = value;
    if (photoBytes != null) {
      profilePhotoBytes = photoBytes;
    }
    notifyListeners();
    await _supabase.upsertProfile(value, photoBytes: photoBytes);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode = mode;
    final prefs = await SharedPreferences.getInstance();
    final value = mode == ThemeMode.dark
        ? 'dark'
        : mode == ThemeMode.system
        ? 'system'
        : 'light';
    await prefs.setString('themeMode', value);
    notifyListeners();
  }

  Future<void> loadPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getString('themeMode');
      onboardingSeen = prefs.getBool('onboardingSeen') ?? false;
      deletedListingIds
        ..clear()
        ..addAll(prefs.getStringList('deletedListingIds') ?? const []);
      listings.removeWhere((item) => deletedListingIds.contains(item.id));
      final storedNotifications =
          prefs.getStringList('notifications') ?? const [];
      notifications
        ..clear()
        ..addAll(
          storedNotifications
              .map((value) {
                try {
                  final decoded = jsonDecode(value);
                  if (decoded is Map<String, dynamic>) {
                    return AppNotification.fromJson(decoded);
                  }
                } catch (_) {}
                return null;
              })
              .whereType<AppNotification>()
              .where((item) => item.id.isNotEmpty),
        );
      if (stored != null) {
        themeMode = stored == 'dark'
            ? ThemeMode.dark
            : stored == 'system'
            ? ThemeMode.system
            : ThemeMode.light;
        notifyListeners();
      }
    } catch (_) {
      // ignore and keep defaults
    }
  }

  Future<void> completeOnboarding() async {
    onboardingSeen = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboardingSeen', true);
    notifyListeners();
  }

  void toggleSaved(String id) {
    final saved = savedIds.add(id);
    if (!saved) savedIds.remove(id);
    notifyListeners();
    _supabase.setSavedListing(id, saved);
  }

  bool isSaved(String id) => savedIds.contains(id);

  Future<Listing> addListing({
    required String title,
    required String category,
    required String price,
    required String location,
    required String description,
    List<Uint8List> imageBytes = const [],
    Map<String, String> details = const {},
  }) async {
    final mainImage = imageBytes.isNotEmpty ? imageBytes.first : null;
    final listing = Listing(
      id: 'local-${_nextListing++}',
      title: title,
      category: category,
      price: price,
      location: location,
      imageUrl:
          'https://images.unsplash.com/photo-1556742049-0cfed4f6a45d?auto=format&fit=crop&w=800&q=80',
      sellerName: profile.fullName,
      sellerPhone: profile.phone,
      sellerEmail: profile.emailOrPhone,
      sellerCity: profile.city,
      time: 'Just now',
      description: description,
      sellerId: currentUserId,
      localImageBytes: mainImage,
      galleryBytes: imageBytes,
      details: details,
    );
    if (!hasSupabase) {
      listings.insert(0, listing);
      notifyListeners();
      return listing;
    }
    await _supabase.upsertProfile(profile);
    final remote = await _supabase.createListing(listing);
    listings.removeWhere(
      (item) => item.id == remote.id || item.id == listing.id,
    );
    listings.insert(0, remote);
    notifyListeners();
    return remote;
  }

  Future<Listing> updateListing(Listing listing) async {
    final index = listings.indexWhere((item) => item.id == listing.id);
    if (index != -1) {
      listings[index] = listing;
      notifyListeners();
    }
    if (!hasSupabase) return listing;
    final remote = await _supabase.updateListing(listing);
    final remoteIndex = listings.indexWhere((item) => item.id == remote.id);
    if (remoteIndex != -1) {
      listings[remoteIndex] = remote;
    }
    notifyListeners();
    return remote;
  }

  Future<void> promoteListing(String id) async {
    final index = listings.indexWhere((item) => item.id == id);
    if (index == -1) return;
    listings[index] = listings[index].copyWith(promoted: true);
    notifyListeners();
    if (!hasSupabase) return;
    await _supabase.setListingPromoted(id, true);
  }

  Future<void> deleteListing(String id) async {
    deletedListingIds.add(id);
    listings.removeWhere((item) => item.id == id);
    savedIds.remove(id);
    chats.remove(id);
    notifyListeners();
    await _saveDeletedListingIds();
    if (!hasSupabase || id.startsWith('local-')) return;
    try {
      await _supabase.deleteListing(id);
    } catch (_) {
      offlineMode = true;
      notifyListeners();
    }
  }

  Future<void> submitReview({
    required int rating,
    required String title,
    required String body,
  }) {
    return _supabase.submitReview(
      rating: rating,
      title: title,
      body: body,
      profile: profile,
    );
  }

  Future<void> submitSupportIssue({
    required String topic,
    required String subject,
    required String message,
  }) async {
    final issue = {
      'id': 'local-support-${DateTime.now().millisecondsSinceEpoch}',
      'topic': topic,
      'subject': subject,
      'message': message,
      'user_name': profile.fullName,
      'user_email': profile.emailOrPhone,
      'created_at': DateTime.now().toIso8601String(),
    };
    localSupportIssues.insert(0, issue);
    _addNotification(
      title: 'Support issue sent',
      body: subject,
      type: 'support',
      targetId: issue['id']?.toString(),
    );
    notifyListeners();
    return _supabase.submitSupportIssue(
      topic: topic,
      subject: subject,
      message: message,
      profile: profile,
    );
  }

  Future<void> submitWantedPost({
    required String title,
    required String category,
    required String budget,
    required String location,
    required String description,
  }) async {
    final post = WantedPost(
      id: 'local-wanted-${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      category: category,
      budget: budget,
      location: location,
      description: description,
      userName: profile.fullName,
      userEmail: profile.emailOrPhone,
      userPhone: profile.phone,
      createdAt: DateTime.now(),
    );
    wantedPosts.insert(0, post);
    _addNotification(
      title: 'Wanted post',
      body: '$title in $location',
      type: 'wanted',
      targetId: post.id,
    );
    notifyListeners();
    return _supabase.submitWantedPost(
      title: title,
      category: category,
      budget: budget,
      location: location,
      description: description,
      profile: profile,
    );
  }

  List<WantedPost> searchWantedPosts(String query) {
    return wantedPosts.where((post) => post.matches(query)).toList();
  }

  Future<void> createAdminNotification({
    required String title,
    required String body,
  }) async {
    if (!hasSupabase) {
      _addNotification(title: title, body: body, type: 'admin');
      notifyListeners();
      return;
    }
    try {
      final notification = await _supabase.createAdminNotification(
        title: title,
        body: body,
      );
      _upsertNotification(notification);
    } catch (_) {
      _addNotification(title: title, body: body, type: 'admin');
    }
    notifyListeners();
  }

  void markNotificationRead(String id) {
    final index = notifications.indexWhere((item) => item.id == id);
    if (index == -1) return;
    notifications[index] = notifications[index].copyWith(read: true);
    notifyListeners();
    _saveNotifications();
  }

  void _addNotification({
    required String title,
    required String body,
    required String type,
    String? targetId,
  }) {
    notifications.insert(
      0,
      AppNotification(
        id: 'notification-${DateTime.now().microsecondsSinceEpoch}',
        title: title,
        body: body,
        type: type,
        targetId: targetId,
        createdAt: DateTime.now(),
      ),
    );
    if (notifications.length > 100) {
      notifications.removeRange(100, notifications.length);
    }
    _saveNotifications();
  }

  void _upsertNotification(AppNotification notification) {
    final index = notifications.indexWhere(
      (item) => item.id == notification.id,
    );
    if (index == -1) {
      notifications.insert(0, notification);
    } else {
      notifications[index] = notification.copyWith(
        read: notifications[index].read,
      );
    }
    notifications.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    if (notifications.length > 100) {
      notifications.removeRange(100, notifications.length);
    }
    _saveNotifications();
  }

  Future<void> syncNotificationsFromSupabase() async {
    final remote = await _supabase.fetchAppNotifications().timeout(
      _startupTimeout,
      onTimeout: () => const <AppNotification>[],
    );
    if (remote.isEmpty) return;
    final readIds = {
      for (final notification in notifications)
        if (notification.read) notification.id,
    };
    for (final notification in remote) {
      _upsertNotification(
        notification.copyWith(read: readIds.contains(notification.id)),
      );
    }
    notifyListeners();
  }

  Future<void> submitTrustedSellerRequest({
    required String idType,
    required String idNumber,
    required String businessName,
    required String marketLocation,
    required String reason,
  }) async {
    await _supabase.submitTrustedSellerRequest(
      profile: profile,
      idType: idType,
      idNumber: idNumber,
      businessName: businessName,
      marketLocation: marketLocation,
      reason: reason,
    );
    profile = profile.copyWith(trustedSellerStatus: 'pending');
    notifyListeners();
  }

  bool get canOpenAdminPanel {
    const adminEmail = 'sukjuba.support@gmail.com';
    return profile.emailOrPhone.toLowerCase().trim() == adminEmail ||
        currentUserEmail?.toLowerCase().trim() == adminEmail;
  }

  Future<List<Map<String, dynamic>>> fetchAdminProfiles() {
    return _supabase.fetchProfilesForAdmin();
  }

  Future<List<Map<String, dynamic>>> fetchAdminTrustedRequests() {
    return _supabase.fetchTrustedRequestsForAdmin();
  }

  Future<List<Map<String, dynamic>>> fetchAdminSupportIssues() async {
    final remote = await _supabase.fetchSupportIssuesForAdmin();
    return [...localSupportIssues, ...remote];
  }

  Future<List<Map<String, dynamic>>> fetchAdminWantedPosts() async {
    final remote = await _supabase.fetchWantedPostsForAdmin();
    final local = wantedPosts
        .map(
          (post) => {
            'id': post.id,
            'title': post.title,
            'category': post.category,
            'budget': post.budget,
            'location': post.location,
            'description': post.description,
            'user_name': post.userName,
            'user_email': post.userEmail,
            'created_at': post.createdAt.toIso8601String(),
          },
        )
        .toList();
    return [...local, ...remote];
  }

  Future<void> reviewTrustedRequest({
    required String requestId,
    required String userId,
    required String status,
  }) {
    return _supabase.reviewTrustedRequest(
      requestId: requestId,
      userId: userId,
      status: status,
    );
  }

  List<ChatMessage> messagesFor(String listingId) {
    if (!chats.containsKey(listingId)) {
      loadMessages(listingId);
      watchMessages(listingId);
    }
    return chats.putIfAbsent(listingId, () => <ChatMessage>[]);
  }

  Future<void> loadMessages(String listingId) async {
    final remote = await _supabase.fetchChatMessages(listingId);
    if (remote.isEmpty) return;
    chats[listingId] = remote;
    notifyListeners();
  }

  Future<void> loadChatSummaries() async {
    final ids = await _supabase.fetchChatListingIds();
    final sellerListingIds = myListings().map((listing) => listing.id);
    final allIds = {...ids, ...sellerListingIds};
    for (final id in allIds) {
      final remote = await _supabase.fetchChatMessages(id);
      if (remote.isNotEmpty) chats[id] = remote;
    }
    if (allIds.isNotEmpty) notifyListeners();
  }

  void watchMessages(String listingId) {
    if (_chatSubscriptions.containsKey(listingId)) return;
    _chatSubscriptions[listingId] = _supabase
        .chatMessageStream(listingId)
        .listen((remote) {
          chats[listingId] = remote;
          notifyListeners();
        });
  }

  Future<void> sendMessage(String listingId, String body) async {
    final clean = body.trim();
    if (clean.isEmpty) return;
    messagesFor(listingId).add(ChatMessage(body: clean, mine: true));
    Listing? listing;
    for (final item in listings) {
      if (item.id == listingId) {
        listing = item;
        break;
      }
    }
    _addNotification(
      title: 'Message sent',
      body: listing == null ? clean : '${listing.title}: $clean',
      type: 'chat',
      targetId: listingId,
    );
    notifyListeners();
    await _supabase.saveChatMessage(listingId: listingId, body: clean);
    await loadMessages(listingId);
  }

  Future<void> sendImageMessage(String listingId, Uint8List bytes) async {
    messagesFor(
      listingId,
    ).add(ChatMessage(body: 'Image attachment', mine: true, imageBytes: bytes));
    _addNotification(
      title: 'Image message sent',
      body: 'Image attachment',
      type: 'chat',
      targetId: listingId,
    );
    notifyListeners();
    await _supabase.saveChatMessage(
      listingId: listingId,
      body: 'Image attachment',
      imageBytes: bytes,
    );
    await loadMessages(listingId);
  }

  Future<void> syncFromSupabase() async {
    final remote = await _supabase.fetchListings().timeout(
      _startupTimeout,
      onTimeout: () {
        offlineMode = true;
        return const <Listing>[];
      },
    );
    offlineMode = false;
    if (remote.isEmpty) return;
    final visibleRemote = remote
        .where((item) => !deletedListingIds.contains(item.id))
        .toList();
    listings
      ..clear()
      ..addAll(visibleRemote);
    // Do not subscribe to chat message streams for every listing here.
    // Subscriptions will be created on demand when a user opens a chat.
    notifyListeners();
  }

  Future<void> _saveDeletedListingIds() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        'deletedListingIds',
        deletedListingIds.toList(),
      );
    } catch (_) {}
  }

  Future<void> _saveNotifications() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        'notifications',
        notifications.map((item) => jsonEncode(item.toJson())).toList(),
      );
    } catch (_) {}
  }

  @override
  void dispose() {
    _listingSubscription?.cancel();
    _authSubscription?.cancel();
    for (final subscription in _chatSubscriptions.values) {
      subscription.cancel();
    }
    super.dispose();
  }
}
