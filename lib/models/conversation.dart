/// DatingTP - Conversation and Message Models
library;

import 'package:equatable/equatable.dart';
import '../services/translation_service.dart';

/// Conversation model - Sohbet/konuşma
class Conversation extends Equatable {
  final int id;
  final int user1Id;
  final int user2Id;
  final int otherUserId;
  final String? otherNickname;
  final String? otherProfilePhoto;
  final bool otherIsOnline;
  final String? otherGender;
  final String? otherType;
  final int? lastMessageId;
  final DateTime? lastMessageAt;
  final String? lastMessagePreview;
  final int unreadCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Conversation({
    required this.id,
    required this.user1Id,
    required this.user2Id,
    required this.otherUserId,
    this.otherNickname,
    this.otherProfilePhoto,
    this.otherIsOnline = false,
    this.otherGender,
    this.otherType,
    this.lastMessageId,
    this.lastMessageAt,
    this.lastMessagePreview,
    this.unreadCount = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) {
    return Conversation(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      user1Id: json['user1_id'] is int ? json['user1_id'] : int.parse(json['user1_id'].toString()),
      user2Id: json['user2_id'] is int ? json['user2_id'] : int.parse(json['user2_id'].toString()),
      otherUserId: json['other_user_id'] is int ? json['other_user_id'] : int.parse(json['other_user_id'].toString()),
      otherNickname: json['other_nickname'],
      otherProfilePhoto: json['other_profile_photo'],
      otherIsOnline: json['other_is_online'] == 1 || json['other_is_online'] == true,
      otherGender: json['other_gender'],
      otherType: json['other_type'],
      lastMessageId: json['last_message_id'] != null 
          ? (json['last_message_id'] is int ? json['last_message_id'] : int.tryParse(json['last_message_id'].toString()))
          : null,
      lastMessageAt: json['last_message_at'] != null 
          ? DateTime.tryParse(json['last_message_at']) 
          : null,
      lastMessagePreview: json['last_message_preview'],
      unreadCount: json['unread_count'] is int ? json['unread_count'] : int.tryParse(json['unread_count']?.toString() ?? '0') ?? 0,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at'] ?? json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user1_id': user1Id,
      'user2_id': user2Id,
      'other_user_id': otherUserId,
      'other_nickname': otherNickname,
      'other_profile_photo': otherProfilePhoto,
      'other_is_online': otherIsOnline,
      'other_gender': otherGender,
      'other_type': otherType,
      'last_message_id': lastMessageId,
      'last_message_at': lastMessageAt?.toIso8601String(),
      'last_message_preview': lastMessagePreview,
      'unread_count': unreadCount,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Conversation copyWith({
    int? unreadCount,
    String? lastMessagePreview,
    DateTime? lastMessageAt,
  }) {
    return Conversation(
      id: id,
      user1Id: user1Id,
      user2Id: user2Id,
      otherUserId: otherUserId,
      otherNickname: otherNickname,
      otherProfilePhoto: otherProfilePhoto,
      otherIsOnline: otherIsOnline,
      otherGender: otherGender,
      otherType: otherType,
      lastMessageId: lastMessageId,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      lastMessagePreview: lastMessagePreview ?? this.lastMessagePreview,
      unreadCount: unreadCount ?? this.unreadCount,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  @override
  List<Object?> get props => [id, otherUserId, unreadCount, lastMessageAt];
}

/// Message types enum
enum MessageType { text, photo, audio, video, gift }

/// Message model - Mesaj
class Message extends Equatable {
  final int id;
  final int conversationId;
  final int senderId;
  final int receiverId;
  final MessageType messageType;
  final String? content;
  final String? translatedContent;
  final String? mediaPath;
  final int? giftId;
  final int? sentByAdminId;
  final bool isRead;
  final DateTime? readAt;
  final int creditsSpent;
  final int creditsEarned;
  final DateTime createdAt;
  final bool isLocked;
  final int unlockPrice;
  
  // Joined fields
  final String? senderNickname;
  final String? senderPhoto;

  const Message({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.receiverId,
    required this.messageType,
    this.content,
    this.translatedContent,
    this.mediaPath,
    this.giftId,
    this.sentByAdminId,
    this.isRead = false,
    this.readAt,
    this.creditsSpent = 0,
    this.creditsEarned = 0,
    required this.createdAt,
    this.isLocked = false,
    this.unlockPrice = 0,
    this.senderNickname,
    this.senderPhoto,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      conversationId: json['conversation_id'] is int ? json['conversation_id'] : int.parse(json['conversation_id'].toString()),
      senderId: json['sender_id'] is int ? json['sender_id'] : int.parse(json['sender_id'].toString()),
      receiverId: json['receiver_id'] is int ? json['receiver_id'] : int.parse(json['receiver_id'].toString()),
      messageType: _parseMessageType(json['message_type']),
      content: json['content'],
      translatedContent: json['translated_content'],
      mediaPath: json['media_path'],
      giftId: json['gift_id'] != null 
          ? (json['gift_id'] is int ? json['gift_id'] : int.tryParse(json['gift_id'].toString()))
          : null,
      sentByAdminId: json['sent_by_admin_id'] != null 
          ? (json['sent_by_admin_id'] is int ? json['sent_by_admin_id'] : int.tryParse(json['sent_by_admin_id'].toString()))
          : null,
      isRead: json['is_read'] == 1 || json['is_read'] == true,
      readAt: json['read_at'] != null ? DateTime.tryParse(json['read_at']) : null,
      creditsSpent: json['credits_spent'] is int ? json['credits_spent'] : int.tryParse(json['credits_spent']?.toString() ?? '0') ?? 0,
      creditsEarned: json['credits_earned'] is int ? json['credits_earned'] : int.tryParse(json['credits_earned']?.toString() ?? '0') ?? 0,
      createdAt: DateTime.parse(json['created_at']),
      isLocked: json['is_locked'] == 1 || json['is_locked'] == true,
      unlockPrice: json['unlock_price'] is int ? json['unlock_price'] : int.tryParse(json['unlock_price']?.toString() ?? '0') ?? 0,
      senderNickname: json['sender_nickname'],
      senderPhoto: json['sender_photo'],
    );
  }

  static MessageType _parseMessageType(String? type) {
    switch (type) {
      case 'photo':
        return MessageType.photo;
      case 'audio':
        return MessageType.audio;
      case 'video':
        return MessageType.video;
      case 'gift':
        return MessageType.gift;
      default:
        return MessageType.text;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'conversation_id': conversationId,
      'sender_id': senderId,
      'receiver_id': receiverId,
      'message_type': messageType.name,
      'content': content,
      'translated_content': translatedContent,
      'media_path': mediaPath,
      'gift_id': giftId,
      'sent_by_admin_id': sentByAdminId,
      'is_read': isRead,
      'read_at': readAt?.toIso8601String(),
      'credits_spent': creditsSpent,
      'credits_earned': creditsEarned,
      'created_at': createdAt.toIso8601String(),
      'sender_nickname': senderNickname,
      'sender_photo': senderPhoto,
    };
  }

  bool get isFromMe => false; // Will be set by provider

  String get displayContent {
    switch (messageType) {
      case MessageType.photo:
        return '📷 ${tr('chat.photo')}';
      case MessageType.audio:
        return '🎤 ${tr('chat.voice_message')}';
      case MessageType.video:
        return '🎥 ${tr('chat.video')}';
      case MessageType.gift:
        return '🎁 ${tr('gift.gift')}';
      case MessageType.text:
      default:
        return content ?? '';
    }
  }

  @override
  List<Object?> get props => [id, conversationId, senderId, isRead, createdAt];
}

/// Conversations list result
class ConversationsResult {
  final List<Conversation> conversations;
  final int totalUnread;

  ConversationsResult({
    required this.conversations,
    required this.totalUnread,
  });

  factory ConversationsResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;
    return ConversationsResult(
      conversations: (data['conversations'] as List? ?? [])
          .map((c) => Conversation.fromJson(c))
          .toList(),
      totalUnread: data['total_unread'] ?? 0,
    );
  }
}

/// Messages list result with pagination
class MessagesResult {
  final List<Message> messages;
  final Conversation? conversation;
  final OtherUser? otherUser;
  final int currentPage;
  final int totalPages;
  final int total;

  MessagesResult({
    required this.messages,
    this.conversation,
    this.otherUser,
    required this.currentPage,
    required this.totalPages,
    required this.total,
  });

  factory MessagesResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;
    final pagination = data['pagination'] ?? {};
    
    // Parse conversation if present
    Conversation? conversation;
    if (data['conversation'] != null) {
      final convData = data['conversation'] as Map<String, dynamic>;
      // Merge other_user info into conversation for otherUserId
      if (data['other_user'] != null) {
        final otherUser = data['other_user'] as Map<String, dynamic>;
        convData['other_user_id'] = otherUser['id'];
        convData['other_nickname'] = otherUser['nickname'];
        convData['other_profile_photo'] = otherUser['profile_photo'];
        convData['other_is_online'] = otherUser['is_online'];
        convData['other_gender'] = otherUser['gender'];
        convData['other_type'] = otherUser['type'];
      }
      conversation = Conversation.fromJson(convData);
    }
    
    return MessagesResult(
      messages: (data['messages'] as List? ?? [])
          .map((m) => Message.fromJson(m))
          .toList(),
      conversation: conversation,
      otherUser: data['other_user'] != null 
          ? OtherUser.fromJson(data['other_user']) 
          : null,
      currentPage: pagination['current_page'] ?? 1,
      totalPages: pagination['total_pages'] ?? 1,
      total: pagination['total'] ?? 0,
    );
  }
}

/// Other user info from conversation
class OtherUser {
  final int id;
  final String? nickname;
  final String? profilePhoto;
  final bool isOnline;
  final String? gender;
  final String? type;
  final DateTime? lastOnlineAt;

  OtherUser({
    required this.id,
    this.nickname,
    this.profilePhoto,
    this.isOnline = false,
    this.gender,
    this.type,
    this.lastOnlineAt,
  });

  factory OtherUser.fromJson(Map<String, dynamic> json) {
    return OtherUser(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      nickname: json['nickname'],
      profilePhoto: json['profile_photo'],
      isOnline: json['is_online'] == 1 || json['is_online'] == true,
      gender: json['gender'],
      type: json['type'],
      lastOnlineAt: json['last_online_at'] != null 
          ? DateTime.tryParse(json['last_online_at']) 
          : null,
    );
  }
}

/// Send message result
class SendMessageResult {
  final bool success;
  final Message? message;
  final int? conversationId;
  final int creditsSpent;
  final int remainingCredits;
  final String? error;

  SendMessageResult({
    required this.success,
    this.message,
    this.conversationId,
    this.creditsSpent = 0,
    this.remainingCredits = 0,
    this.error,
  });

  factory SendMessageResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;
    return SendMessageResult(
      success: json['success'] ?? true,
      message: data['message'] != null ? Message.fromJson(data['message']) : null,
      conversationId: data['conversation_id'],
      creditsSpent: data['credits_spent'] ?? 0,
      remainingCredits: data['remaining_credits'] ?? 0,
      error: json['message'],
    );
  }
}
