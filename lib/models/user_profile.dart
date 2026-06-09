class UserProfile {
  const UserProfile({
    required this.fullName,
    required this.emailOrPhone,
    required this.phone,
    required this.city,
    required this.bio,
    this.trustedSellerStatus = 'none',
    this.avatarUrl = '',
  });

  final String fullName;
  final String emailOrPhone;
  final String phone;
  final String city;
  final String bio;
  final String trustedSellerStatus;
  final String avatarUrl;

  bool get isTrustedSeller => trustedSellerStatus == 'approved';
  bool get hasPendingTrustedRequest => trustedSellerStatus == 'pending';

  UserProfile copyWith({
    String? fullName,
    String? emailOrPhone,
    String? phone,
    String? city,
    String? bio,
    String? trustedSellerStatus,
    String? avatarUrl,
  }) {
    return UserProfile(
      fullName: fullName ?? this.fullName,
      emailOrPhone: emailOrPhone ?? this.emailOrPhone,
      phone: phone ?? this.phone,
      city: city ?? this.city,
      bio: bio ?? this.bio,
      trustedSellerStatus: trustedSellerStatus ?? this.trustedSellerStatus,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }
}
