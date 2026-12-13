/// Plain-Dart models mirroring the node JSON APIs. Kept dependency-free
/// so they can move into a shared package later (the WASM frontend has
/// its own DOM-bound equivalents).
library trellis_shared.node.models;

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
  });

  String get title {
    final peer = peerName ?? '';
    if (peer.isNotEmpty) return peer;
    final subj = subject ?? '';
    if (subj.isNotEmpty) return subj;
    return 'Conversation #$id';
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
