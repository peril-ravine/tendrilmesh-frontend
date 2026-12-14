/// Plain-Dart models mirroring the node JSON APIs. Kept dependency-free
/// so they can move into a shared package later (the WASM frontend has
/// its own DOM-bound equivalents).
library tendrilmesh_shared.node.models;

class Member {
  final int id;
  final String name;
  final String role;

  const Member({required this.id, required this.name, required this.role});

  factory Member.fromJson(Map<String, dynamic> json) => Member(
        id: (json['id'] as num?)?.toInt() ?? 0,
        name: '${json['name'] ?? ''}',
        role: '${json['role'] ?? 'user'}',
      );
}

/// One member of a group/support conversation, as returned in the
/// conversation list payload (`members`).
class ConversationMember {
  final int userId;
  final String name;
  final String? avatarUrl;
  final bool isOnline;

  const ConversationMember({
    required this.userId,
    required this.name,
    this.avatarUrl,
    this.isOnline = false,
  });

  factory ConversationMember.fromJson(Map<String, dynamic> json) =>
      ConversationMember(
        userId: (json['user_id'] as num?)?.toInt() ?? 0,
        name: '${json['name'] ?? ''}',
        avatarUrl: json['avatar_url'] as String?,
        isOnline: json['is_online'] == true,
      );
}

class Conversation {
  final int id;
  final String? subject;
  final String type;
  final String? peerName;
  final int? peerId;

  /// Direct-chat peer avatar path (/wasm/user-assets/…) or null.
  final String? peerAvatar;
  final String? lastMessage;
  final String? lastMessageAt;
  final int unreadCount;

  /// Group/support member roster from the list payload (empty for
  /// direct threads, which use peerName/peerAvatar instead).
  final List<ConversationMember> members;

  /// True when the conversation is end-to-end encrypted — bodies are
  /// 'e2ee:' ciphertext blobs only participants can open.
  final bool e2ee;

  const Conversation({
    required this.id,
    this.subject,
    required this.type,
    this.peerName,
    this.peerId,
    this.peerAvatar,
    this.lastMessage,
    this.lastMessageAt,
    this.unreadCount = 0,
    this.members = const [],
    this.e2ee = false,
  });

  /// Display title: peer name for directs, subject when one was set,
  /// otherwise the other members' names for groups.
  /// [excludeUserId] drops the viewer from the member-name fallback.
  String title({int? excludeUserId}) {
    final peer = peerName ?? '';
    if (peer.isNotEmpty) return peer;
    final subj = subject ?? '';
    // 'Group chat' is the auto-assigned placeholder — member names are
    // more informative, so only honor real subjects.
    if (subj.isNotEmpty && subj != 'Group chat') return subj;
    final others = members
        .where((m) => m.userId != excludeUserId)
        .map((m) => m.name)
        .where((n) => n.isNotEmpty)
        .toList();
    if (others.isNotEmpty) {
      final joined = others.join(', ');
      return joined.length > 48 ? '${joined.substring(0, 48)}…' : joined;
    }
    return subj.isNotEmpty ? subj : 'Conversation #$id';
  }

  factory Conversation.fromJson(Map<String, dynamic> json) => Conversation(
        id: (json['id'] as num?)?.toInt() ?? 0,
        subject: json['subject'] as String?,
        type: '${json['type'] ?? 'direct'}',
        peerName: json['peer_name'] as String?,
        peerId: (json['peer_id'] as num?)?.toInt(),
        peerAvatar: json['peer_avatar'] as String?,
        lastMessage: json['last_message'] as String?,
        lastMessageAt: json['last_message_at'] as String?,
        unreadCount: (json['unread_count'] as num?)?.toInt() ?? 0,
        members: ((json['members'] as List?) ?? const [])
            .whereType<Map>()
            .map((e) => ConversationMember.fromJson(e.cast<String, dynamic>()))
            .toList(),
        e2ee: json['e2ee'] == true,
      );
}

/// Quick-react emoji set — mirrors the node's REACTION_EMOJIS whitelist.
const kQuickReactions = ['👍', '❤️', '😂', '🎉', '😮', '🙏'];

/// Aggregated emoji reactions on a chat message — one entry per emoji
/// present, with the total count and whether the viewer reacted.
class MessageReaction {
  final String emoji;
  final int count;
  final bool reactedByMe;

  const MessageReaction({
    required this.emoji,
    required this.count,
    required this.reactedByMe,
  });

  factory MessageReaction.fromJson(Map<String, dynamic> json) =>
      MessageReaction(
        emoji: '${json['emoji'] ?? ''}',
        count: (json['count'] as num?)?.toInt() ?? 0,
        reactedByMe: json['reacted_by_me'] == true,
      );
}

class ChatMessage {
  final int id;
  final int senderId;
  final String? senderName;

  /// Sender avatar path (/wasm/user-assets/…) or null.
  final String? senderAvatar;
  final String? body;
  final String messageType;
  final String? attachmentUrl;
  final String? attachmentType;
  final List<MessageReaction> reactions;

  /// Quoted reply target: {id, sender_name, body}.
  final Map<String, dynamic>? replyTo;

  /// Poll payload for message_type 'poll':
  /// {options: [{id, label, votes, voted_by_me}]}.
  final Map<String, dynamic>? poll;
  final String createdAt;

  const ChatMessage({
    required this.id,
    required this.senderId,
    this.senderName,
    this.senderAvatar,
    this.body,
    required this.messageType,
    this.attachmentUrl,
    this.attachmentType,
    this.reactions = const [],
    this.replyTo,
    this.poll,
    required this.createdAt,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
        id: (json['id'] as num?)?.toInt() ?? 0,
        senderId: (json['sender_id'] as num?)?.toInt() ?? 0,
        senderName: json['sender_name'] as String?,
        senderAvatar: json['sender_avatar'] as String?,
        body: json['body'] as String?,
        messageType: '${json['message_type'] ?? 'text'}',
        attachmentUrl: json['attachment_url'] as String?,
        attachmentType: json['attachment_type'] as String?,
        reactions: ((json['reactions'] as List?) ?? const [])
            .whereType<Map>()
            .map((e) => MessageReaction.fromJson(e.cast<String, dynamic>()))
            .toList(),
        replyTo: (json['reply_to'] as Map?)?.cast<String, dynamic>(),
        poll: (json['poll'] as Map?)?.cast<String, dynamic>(),
        createdAt: '${json['created_at'] ?? ''}',
      );
}
