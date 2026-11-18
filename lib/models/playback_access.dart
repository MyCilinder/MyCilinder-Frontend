class PlaybackCookies {
  final String policy;
  final String signature;
  final String keyPairId;

  const PlaybackCookies({
    required this.policy,
    required this.signature,
    required this.keyPairId,
  });

  factory PlaybackCookies.fromJson(Map<String, dynamic> json) {
    return PlaybackCookies(
      policy: json['CloudFront-Policy'] as String? ?? '',
      signature: json['CloudFront-Signature'] as String? ?? '',
      keyPairId: json['CloudFront-Key-Pair-Id'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'CloudFront-Policy': policy,
    'CloudFront-Signature': signature,
    'CloudFront-Key-Pair-Id': keyPairId,
  };

  /// Formatted cookie header for VideoPlayerController network request
  String toCookieHeader() {
    return 'CloudFront-Policy=$policy; CloudFront-Signature=$signature; CloudFront-Key-Pair-Id=$keyPairId';
  }
}

class PlaybackAccess {
  final String masterPlaylistUrl;
  final DateTime expiresAt;
  final PlaybackCookies cookies;

  const PlaybackAccess({
    required this.masterPlaylistUrl,
    required this.expiresAt,
    required this.cookies,
  });

  factory PlaybackAccess.fromJson(Map<String, dynamic> json) {
    return PlaybackAccess(
      masterPlaylistUrl: json['masterPlaylistUrl'] as String? ?? '',
      expiresAt: json['expiresAt'] != null
          ? (DateTime.tryParse(json['expiresAt'] as String) ??
              DateTime.now().add(const Duration(hours: 2)))
          : DateTime.now().add(const Duration(hours: 2)),
      cookies: json['cookies'] is Map<String, dynamic>
          ? PlaybackCookies.fromJson(json['cookies'] as Map<String, dynamic>)
          : const PlaybackCookies(policy: '', signature: '', keyPairId: ''),
    );
  }

  /// Whether current time is past or within 30 seconds of expiration
  bool get isExpired =>
      DateTime.now().isAfter(expiresAt.subtract(const Duration(seconds: 30)));
}

