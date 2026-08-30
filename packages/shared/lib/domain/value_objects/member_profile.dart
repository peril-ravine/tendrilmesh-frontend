library trellis_shared.domain.value_objects;

/// Member profile value object
class MemberProfile {
  final String avatar;
  final String bio;
  final Map<String, String> links;

  MemberProfile({
    required this.avatar,
    required this.bio,
    required this.links,
  });

  factory MemberProfile.fromJson(Map<String, dynamic> json) {
    final linksData = json['links'] as Map<String, dynamic>?;
    Map<String, String> linksMap = {};
    if (linksData != null) {
      linksData.forEach((key, value) {
        linksMap[key.toString()] = value.toString();
      });
    }

    return MemberProfile(
      avatar: json['avatar'] as String? ?? '',
      bio: json['bio'] as String? ?? '',
      links: linksMap,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'avatar': avatar,
      'bio': bio,
      'links': links,
    };
  }
}
