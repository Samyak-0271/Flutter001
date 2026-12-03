import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class ChatMessage {
  final String id;
  final String text;
  final bool isMe;
  final String time;
  final bool isRead;
  final String? reaction;

  const ChatMessage({
    required this.id,
    required this.text,
    required this.isMe,
    required this.time,
    this.isRead = true,
    this.reaction,
  });

  ChatMessage copyWith({
    String? reaction,
    bool clearReaction = false,
    bool? isRead,
  }) {
    return ChatMessage(
      id: id,
      text: text,
      isMe: isMe,
      time: time,
      isRead: isRead ?? this.isRead,
      reaction: clearReaction ? null : (reaction ?? this.reaction),
    );
  }
}

class ChatScreen extends StatefulWidget {
  final String name;
  final String image;
  final bool isOnline;
  final String? initialMessage;
  final String? subtitle;
  final String? heroTag;

  const ChatScreen({
    super.key,
    required this.name,
    required this.image,
    this.isOnline = true,
    this.initialMessage,
    this.subtitle,
    this.heroTag,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();

  late List<ChatMessage> _messages;
  bool _hasText = false;
  bool _isTyping = false;
  bool _showEmojiStrip = false;
  Timer? _typingStartTimer;
  Timer? _replyTimer;

  static const List<String> _quickEmojis = [
    '👍',
    '❤️',
    '😂',
    '🔥',
    '🙌',
    '😮',
    '🎉',
    '😎',
  ];

  @override
  void initState() {
    super.initState();
    _messages = _seedConversation();
    _messageController.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    final hasText = _messageController.text.trim().isNotEmpty;
    if (hasText != _hasText) {
      setState(() {
        _hasText = hasText;
      });
    }
  }

  List<ChatMessage> _seedConversation() {
    final lowerName = widget.name.trim().toLowerCase();
    final lastIncoming = widget.initialMessage?.trim();

    if (lowerName.contains('walter')) {
      return [
        const ChatMessage(
          id: '1',
          text: 'Hey, are we still meeting at the lab tonight?',
          isMe: true,
          time: '10:18 PM',
        ),
        const ChatMessage(
          id: '2',
          text: 'Yes. Make sure everything is calibrated before 11.',
          isMe: false,
          time: '10:22 PM',
        ),
        const ChatMessage(
          id: '3',
          text: 'Got it, already prepping the batch right now.',
          isMe: true,
          time: '10:26 PM',
          reaction: '👍',
        ),
        ChatMessage(
          id: '4',
          text: lastIncoming ?? 'Say My Name',
          isMe: false,
          time: '10:30 PM',
        ),
      ];
    }

    if (lowerName.contains('jesse')) {
      return [
        const ChatMessage(
          id: '1',
          text: 'Did the new glassware finally arrive?',
          isMe: true,
          time: '09:12 PM',
        ),
        const ChatMessage(
          id: '2',
          text: 'Just unboxed it! Purity is looking crazy good.',
          isMe: false,
          time: '09:16 PM',
        ),
        ChatMessage(
          id: '3',
          text: lastIncoming ?? 'Yeahh!! Science',
          isMe: false,
          time: '09:20 PM',
          reaction: '🔥',
        ),
      ];
    }

    return [
      ChatMessage(
        id: '1',
        text: 'Hey ${widget.name.trim()}, hope your day is going great!',
        isMe: true,
        time: '09:15 PM',
      ),
      ChatMessage(
        id: '2',
        text: (lastIncoming != null && lastIncoming.isNotEmpty)
            ? lastIncoming
            : 'Hello! Good to hear from you.',
        isMe: false,
        time: '09:22 PM',
      ),
    ];
  }

  String _formatCurrentTime() {
    final now = DateTime.now();
    final hour24 = now.hour;
    final period = hour24 >= 12 ? 'PM' : 'AM';
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    final minute = now.minute.toString().padLeft(2, '0');
    return '${hour12.toString().padLeft(2, '0')}:$minute $period';
  }

  void _sendMessage([String? presetText]) {
    final text = (presetText ?? _messageController.text).trim();
    if (text.isEmpty) return;

    final newMessage = ChatMessage(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      text: text,
      isMe: true,
      time: _formatCurrentTime(),
      isRead: false,
    );

    setState(() {
      _messages.add(newMessage);
      _showEmojiStrip = false;
    });

    if (presetText == null) {
      _messageController.clear();
    }
    _scrollToBottom();
    _simulateReply(text);
  }

  void _simulateReply(String userText) {
    _typingStartTimer?.cancel();
    _replyTimer?.cancel();

    _typingStartTimer = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      setState(() {
        _isTyping = true;
        // Mark the latest outgoing message as read once they start typing.
        for (int i = _messages.length - 1; i >= 0; i--) {
          if (_messages[i].isMe && !_messages[i].isRead) {
            _messages[i] = _messages[i].copyWith(isRead: true);
          }
        }
      });
      _scrollToBottom();

      _replyTimer = Timer(const Duration(milliseconds: 1100), () {
        if (!mounted) return;
        setState(() {
          _isTyping = false;
          _messages.add(
            ChatMessage(
              id: DateTime.now().microsecondsSinceEpoch.toString(),
              text: _buildContextualReply(userText),
              isMe: false,
              time: _formatCurrentTime(),
            ),
          );
        });
        _scrollToBottom();
      });
    });
  }

  String _buildContextualReply(String input) {
    final lower = input.toLowerCase();
    final firstName = widget.name.trim().split(' ').first;
    if (lower.contains('hello') || lower.contains('hi') || lower.contains('hey')) {
      return 'Hey! What’s the plan?';
    }
    if (lower.contains('?')) {
      return 'Sounds good to me — let’s lock that in.';
    }
    if (firstName.toLowerCase() == 'walter') {
      return 'Understood. Stay sharp.';
    }
    if (firstName.toLowerCase() == 'jesse') {
      return 'Yo, for sure! Let’s do it.';
    }
    return 'Got it, thanks for the update!';
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 120,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    });
  }

  void _showReactionPicker(int index) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: ['❤️', '😂', '😮', '👍', '🔥', '🙏'].map((emoji) {
              final current = _messages[index].reaction;
              final isSelected = current == emoji;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _messages[index] = _messages[index].copyWith(
                      reaction: emoji,
                      clearReaction: isSelected,
                    );
                  });
                  Navigator.pop(context);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary.withValues(alpha: 0.12)
                        : Colors.transparent,
                    shape: BoxShape.circle,
                  ),
                  child: Text(emoji, style: const TextStyle(fontSize: 24)),
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  void _showAttachmentSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        final items = [
          (Icons.photo_library_rounded, 'Gallery', const Color(0xFF4F46E5), 'Shared a photo'),
          (Icons.camera_alt_rounded, 'Camera', const Color(0xFFEC4899), 'Captured a photo'),
          (Icons.insert_drive_file_rounded, 'Document', const Color(0xFF0EA5E9), 'Sent project_notes.pdf'),
          (Icons.location_on_rounded, 'Location', const Color(0xFF10B981), 'Shared live location'),
        ];

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 18),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Share Content',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: items.map((item) {
                    return InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        Navigator.pop(context);
                        _sendMessage('📎 ${item.$4}');
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          children: [
                            Container(
                              width: 54,
                              height: 54,
                              decoration: BoxDecoration(
                                color: item.$3.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Icon(item.$1, color: item.$3, size: 26),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              item.$2,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showActionToast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  void dispose() {
    _typingStartTimer?.cancel();
    _replyTimer?.cancel();
    _messageController.removeListener(_onTextChanged);
    _messageController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final displayName = widget.name.trim();
    final statusText = _isTyping
        ? 'Typing...'
        : (widget.subtitle ??
            (widget.isOnline ? 'Active now' : 'Last seen recently'));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(68),
        child: Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(
              bottom: BorderSide(color: AppColors.border, width: 1),
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.maybePop(context),
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 20,
                      color: AppColors.textPrimary,
                    ),
                    tooltip: 'Back',
                  ),
                  UserAvatar(
                    image: widget.image,
                    radius: 21,
                    isOnline: widget.isOnline,
                    heroTag: widget.heroTag,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            if (_isTyping || widget.isOnline)
                              Container(
                                width: 7,
                                height: 7,
                                margin: const EdgeInsets.only(right: 5),
                                decoration: BoxDecoration(
                                  color: _isTyping
                                      ? AppColors.primary
                                      : AppColors.online,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            Flexible(
                              child: Text(
                                statusText,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: _isTyping
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  color: _isTyping
                                      ? AppColors.primary
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  _HeaderActionButton(
                    icon: Icons.call_outlined,
                    tooltip: 'Voice call',
                    onTap: () => _showActionToast('Calling $displayName...'),
                  ),
                  const SizedBox(width: 6),
                  _HeaderActionButton(
                    icon: Icons.videocam_outlined,
                    tooltip: 'Video call',
                    onTap: () =>
                        _showActionToast('Starting video call with $displayName...'),
                  ),
                  const SizedBox(width: 4),
                  PopupMenuButton<String>(
                    icon: const Icon(
                      Icons.more_vert_rounded,
                      color: AppColors.textSecondary,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    onSelected: (value) {
                      if (value == 'clear') {
                        setState(() => _messages.clear());
                      } else if (value == 'mute') {
                        _showActionToast('Notifications muted for $displayName');
                      }
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(
                        value: 'mute',
                        child: Text('Mute notifications'),
                      ),
                      PopupMenuItem(
                        value: 'clear',
                        child: Text('Clear conversation'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => FocusScope.of(context).unfocus(),
              child: _messages.isEmpty
                  ? _buildEmptyState(displayName)
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                      itemCount: _messages.length + (_isTyping ? 2 : 1),
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          return const _DateDivider(label: 'Today');
                        }

                        final msgIndex = index - 1;
                        if (_isTyping && msgIndex == _messages.length) {
                          return const _TypingIndicatorBubble();
                        }

                        final msg = _messages[msgIndex];
                        final prevIsSame = msgIndex > 0 &&
                            _messages[msgIndex - 1].isMe == msg.isMe;
                        final nextIsSame = msgIndex < _messages.length - 1 &&
                            _messages[msgIndex + 1].isMe == msg.isMe;

                        return _MessageBubble(
                          message: msg,
                          showAvatar: !msg.isMe && !nextIsSame,
                          avatarImage: widget.image,
                          prevIsSame: prevIsSame,
                          nextIsSame: nextIsSame,
                          onLongPress: () => _showReactionPicker(msgIndex),
                        );
                      },
                    ),
            ),
          ),
          if (_showEmojiStrip) _buildEmojiStrip(),
          _buildComposer(),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String displayName) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            UserAvatar(
              image: widget.image,
              radius: 38,
              showBorderRing: true,
            ),
            const SizedBox(height: 16),
            Text(
              'Start chatting with $displayName',
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Send a message below to kick off the conversation.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmojiStrip() {
    return Container(
      height: 48,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        itemCount: _quickEmojis.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final emoji = _quickEmojis[index];
          return InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              _messageController.text = '${_messageController.text}$emoji';
              _messageController.selection = TextSelection.fromPosition(
                TextPosition(offset: _messageController.text.length),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(emoji, style: const TextStyle(fontSize: 20)),
            ),
          );
        },
      ),
    );
  }

  Widget _buildComposer() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: const Border(top: BorderSide(color: AppColors.border)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Material(
                color: AppColors.surfaceMuted,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: _showAttachmentSheet,
                  child: const SizedBox(
                    width: 44,
                    height: 44,
                    child: Icon(
                      Icons.add_rounded,
                      color: AppColors.textPrimary,
                      size: 24,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceMuted,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _messageController,
                          focusNode: _focusNode,
                          minLines: 1,
                          maxLines: 4,
                          textCapitalization: TextCapitalization.sentences,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _sendMessage(),
                          style: const TextStyle(
                            fontSize: 15,
                            color: AppColors.textPrimary,
                          ),
                          decoration: const InputDecoration(
                            hintText: 'Message...',
                            hintStyle: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 15,
                            ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.fromLTRB(16, 11, 8, 11),
                            isDense: true,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          setState(() => _showEmojiStrip = !_showEmojiStrip);
                        },
                        icon: Icon(
                          _showEmojiStrip
                              ? Icons.keyboard_rounded
                              : Icons.sentiment_satisfied_alt_rounded,
                          color: _showEmojiStrip
                              ? AppColors.primary
                              : AppColors.textSecondary,
                          size: 22,
                        ),
                        padding: const EdgeInsets.all(8),
                        constraints: const BoxConstraints(),
                      ),
                      const SizedBox(width: 4),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: _hasText ? AppColors.brandGradient : null,
                  color: _hasText ? null : AppColors.surfaceMuted,
                  boxShadow: _hasText
                      ? [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.32),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : null,
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: _hasText
                        ? () => _sendMessage()
                        : () => _showActionToast('Hold to record voice note'),
                    child: Icon(
                      _hasText ? Icons.send_rounded : Icons.mic_rounded,
                      color: _hasText ? Colors.white : AppColors.textSecondary,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderActionButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _HeaderActionButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.surfaceMuted,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 38,
            height: 38,
            child: Icon(
              icon,
              size: 19,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _DateDivider extends StatelessWidget {
  final String label;
  const _DateDivider({required this.label});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
            letterSpacing: 0.2,
          ),
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final ChatMessage message;
  final bool showAvatar;
  final String avatarImage;
  final bool prevIsSame;
  final bool nextIsSame;
  final VoidCallback onLongPress;

  const _MessageBubble({
    required this.message,
    required this.showAvatar,
    required this.avatarImage,
    required this.prevIsSame,
    required this.nextIsSame,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final isMe = message.isMe;
    final maxBubbleWidth = MediaQuery.of(context).size.width * 0.74;

    final topLeft = Radius.circular(!isMe && prevIsSame ? 8 : 20);
    final topRight = Radius.circular(isMe && prevIsSame ? 8 : 20);
    final bottomLeft = Radius.circular(!isMe && !nextIsSame ? 5 : 20);
    final bottomRight = Radius.circular(isMe && !nextIsSame ? 5 : 20);

    return Padding(
      padding: EdgeInsets.only(
        top: prevIsSame ? 3 : 10,
        bottom: message.reaction != null ? 14 : 2,
      ),
      child: Row(
        mainAxisAlignment:
            isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe) ...[
            SizedBox(
              width: 30,
              child: showAvatar
                  ? CircleAvatar(
                      radius: 14,
                      backgroundImage: AssetImage(avatarImage),
                    )
                  : null,
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: GestureDetector(
              onLongPress: onLongPress,
              onDoubleTap: onLongPress,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxBubbleWidth),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
                      decoration: BoxDecoration(
                        gradient: isMe ? AppColors.brandGradient : null,
                        color: isMe ? null : AppColors.surface,
                        borderRadius: BorderRadius.only(
                          topLeft: topLeft,
                          topRight: topRight,
                          bottomLeft: bottomLeft,
                          bottomRight: bottomRight,
                        ),
                        border: isMe
                            ? null
                            : Border.all(color: AppColors.border, width: 1),
                        boxShadow: [
                          BoxShadow(
                            color: isMe
                                ? AppColors.primary.withValues(alpha: 0.18)
                                : Colors.black.withValues(alpha: 0.04),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            widthFactor: 1,
                            child: Text(
                              message.text,
                              style: TextStyle(
                                color: isMe
                                    ? Colors.white
                                    : AppColors.textPrimary,
                                fontSize: 15,
                                height: 1.38,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                message.time,
                                style: TextStyle(
                                  color: isMe
                                      ? Colors.white.withValues(alpha: 0.78)
                                      : AppColors.textMuted,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              if (isMe) ...[
                                const SizedBox(width: 4),
                                Icon(
                                  message.isRead
                                      ? Icons.done_all_rounded
                                      : Icons.check_rounded,
                                  size: 14,
                                  color: message.isRead
                                      ? const Color(0xFFA5F3FC)
                                      : Colors.white.withValues(alpha: 0.75),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (message.reaction != null)
                    Positioned(
                      bottom: -12,
                      right: isMe ? 10 : null,
                      left: isMe ? null : 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.07),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Text(
                          message.reaction!,
                          style: const TextStyle(fontSize: 13),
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
}

class _TypingIndicatorBubble extends StatefulWidget {
  const _TypingIndicatorBubble();

  @override
  State<_TypingIndicatorBubble> createState() => _TypingIndicatorBubbleState();
}

class _TypingIndicatorBubbleState extends State<_TypingIndicatorBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, left: 38),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(3, (index) {
                  final phase = (_controller.value - index * 0.2) % 1.0;
                  final scale = 0.65 +
                      0.55 * (phase < 0.5 ? phase * 2 : (1 - phase) * 2);
                  return Container(
                    margin: EdgeInsets.only(right: index < 2 ? 5 : 0),
                    width: 7 * scale,
                    height: 7 * scale,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.65),
                      shape: BoxShape.circle,
                    ),
                  );
                }),
              );
            },
          ),
        ),
      ),
    );
  }
}