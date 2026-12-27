import 'package:farmfleet/core/theme/theme.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/ai/data/ai_service.dart';
import 'package:farmfleet/features/ai/data/kb_service.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class _ChatMessage {
  const _ChatMessage({
    required this.isUser,
    required this.text,
    this.sources = const <KbChunk>[],
    this.isFallback = false,
    this.source = AiReplySource.gemini,
    this.statusCode,
    this.isError = false,
  });

  final bool isUser;
  final String text;
  final List<KbChunk> sources;
  final bool isFallback;
  final AiReplySource source;
  final int? statusCode;
  final bool isError;
}

class AiChatScreen extends ConsumerStatefulWidget {
  const AiChatScreen({super.key});

  @override
  ConsumerState<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends ConsumerState<AiChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<_ChatMessage> _messages = <_ChatMessage>[];
  bool _isTyping = false;
  int _charCount = 0;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final len = _controller.text.length;
      if (len != _charCount) {
        setState(() {
          _charCount = len;
        });
      }
    });
    // Pre-warm local KB in background for instant offline fallback.
    ref.read(kbServiceProvider).ensureLoaded();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _sendMessage([String? presetText]) async {
    if (_isTyping) return;
    final l10n = AppLocalizations.of(context);
    final raw = (presetText ?? _controller.text).trim();
    if (raw.isEmpty) return;

    if (raw.length > AiService.maxInputLength) {
      _showSnack(l10n.aiTooLongError);
      return;
    }

    if (presetText == null) {
      _controller.clear();
    }

    setState(() {
      _messages.add(_ChatMessage(isUser: true, text: raw));
      _isTyping = true;
    });
    _scrollToBottom();

    final isOffline = ref.read(isOfflineProvider);
    final reply = await ref.read(aiServiceProvider).ask(
          raw,
          isOffline: isOffline,
        );

    if (!mounted) return;

    if (reply.rejectionReason != null) {
      final errText = switch (reply.rejectionReason!) {
        AiRejectionReason.empty => '',
        AiRejectionReason.tooLong => l10n.aiTooLongError,
        AiRejectionReason.rateLimited => l10n.aiRateLimitError,
        AiRejectionReason.blockedInput => l10n.aiBlockedInputError,
      };
      setState(() {
        _isTyping = false;
        if (errText.isNotEmpty) {
          _messages.add(
            _ChatMessage(isUser: false, text: errText, isError: true),
          );
        }
      });
      _scrollToBottom();
      return;
    }

    final displayText = reply.isFallback || reply.text.trim().isEmpty
        ? l10n.aiFallbackNoMatch
        : reply.text.trim();

    setState(() {
      _isTyping = false;
      _messages.add(
        _ChatMessage(
          isUser: false,
          text: displayText,
          sources: reply.sources,
          isFallback: reply.isFallback,
          source: reply.source,
          statusCode: reply.statusCode,
        ),
      );
    });
    _scrollToBottom();
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  void _clearChat() {
    if (_isTyping || _messages.isEmpty) return;
    setState(() {
      _messages.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;
    final isOffline = ref.watch(isOfflineProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.aiAssistantTitle),
        actions: <Widget>[
          IconButton(
            tooltip: l10n.aiClearChat,
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: _messages.isEmpty || _isTyping ? null : _clearChat,
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          if (isOffline)
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                spacing.md,
                spacing.sm,
                spacing.md,
                0,
              ),
              child: const OfflineBanner(),
            ),
          Expanded(
            child: GestureDetector(
              onVerticalDragUpdate: (details) {
                if (details.delta.dy > 12) {
                  FocusScope.of(context).unfocus();
                }
              },
              child: _messages.isEmpty && !_isTyping
                  ? const _EmptyChatView()
                  : ListView.separated(
                      controller: _scrollController,
                      padding: EdgeInsetsDirectional.all(spacing.md),
                      itemCount: _messages.length + (_isTyping ? 1 : 0),
                      separatorBuilder: (_, _) => SizedBox(height: spacing.sm),
                      itemBuilder: (context, index) {
                        if (_isTyping && index == _messages.length) {
                          return _TypingBubble(label: l10n.aiTypingLabel);
                        }
                        final msg = _messages[index];
                        return EntranceMotion(
                          index: 0,
                          child: _MessageBubble(message: msg),
                        );
                      },
                    ),
            ),
          ),
          LiquidGlass(
            borderRadius: BorderRadius.zero,
            tintOpacity: 0.88,
            borderOpacity: 0.25,
            padding: EdgeInsetsDirectional.fromSTEB(
              spacing.md,
              spacing.sm,
              spacing.md,
              spacing.sm,
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          maxLength: AiService.maxInputLength,
                          maxLines: 3,
                          minLines: 1,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _sendMessage(),
                          style: textStyles.bodyMedium,
                          decoration: InputDecoration(
                            hintText: l10n.aiInputHint,
                            counterText: '',
                            isDense: true,
                            contentPadding: EdgeInsetsDirectional.symmetric(
                              horizontal: spacing.md,
                              vertical: spacing.sm,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(sizes.radius),
                              borderSide: BorderSide(color: colors.border),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(sizes.radius),
                              borderSide: BorderSide(color: colors.border),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(sizes.radius),
                              borderSide: BorderSide(
                                color: colors.borderFocused,
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: spacing.sm),
                      SizedBox(
                        width: sizes.minTapTarget,
                        height: sizes.minTapTarget,
                        child: Material(
                          color: _isTyping || _charCount == 0
                              ? colors.disabledBackground
                              : colors.primary,
                          borderRadius: BorderRadius.circular(sizes.radius),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(sizes.radius),
                            onTap: _isTyping || _charCount == 0
                                ? null
                                : () => _sendMessage(),
                            child: Semantics(
                              label: l10n.aiSendSemantic,
                              button: true,
                              child: Icon(
                                Icons.send_rounded,
                                color: _isTyping || _charCount == 0
                                    ? colors.disabledForeground
                                    : colors.onPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: spacing.xs),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: Text(
                      '$_charCount / ${AiService.maxInputLength}',
                      style: textStyles.labelSmall?.copyWith(
                        color: _charCount >= AiService.maxInputLength
                            ? colors.warning
                            : colors.textMuted,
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

class _EmptyChatView extends StatelessWidget {
  const _EmptyChatView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;

    return SingleChildScrollView(
      padding: EdgeInsetsDirectional.all(spacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: colors.primaryContainer,
                        borderRadius: BorderRadius.circular(sizes.radius),
                      ),
                      child: Icon(
                        Icons.smart_toy_outlined,
                        color: colors.primary,
                      ),
                    ),
                    SizedBox(width: spacing.sm),
                    Expanded(
                      child: Text(
                        l10n.aiWelcomeTitle,
                        style: textStyles.titleMedium,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: spacing.sm),
                Text(
                  l10n.aiWelcomeBody,
                  style: textStyles.bodyMedium?.copyWith(
                    color: colors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final _ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;

    final isUser = message.isUser;
    final bgColor = isUser
        ? colors.primary
        : message.isError
            ? colors.errorContainer
            : colors.surface;
    final fgColor = isUser
        ? colors.onPrimary
        : message.isError
            ? colors.error
            : colors.textPrimary;
    final borderColor = isUser
        ? colors.primary
        : message.isError
            ? colors.errorBorder
            : colors.border;

    return Align(
      alignment: isUser
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.82,
        ),
        child: Container(
          padding: EdgeInsetsDirectional.all(spacing.md),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(sizes.radius),
            border: Border.all(color: borderColor, width: sizes.borderWidth),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (!isUser && !message.isError) ...<Widget>[
                StatusPill(
                  label: switch (message.source) {
                    AiReplySource.gemini => l10n.aiSourceGeminiBadge,
                    AiReplySource.noKey => l10n.aiFallbackNoKeyBadge,
                    AiReplySource.offline => l10n.aiFallbackOfflineBadge,
                    AiReplySource.apiError => message.statusCode != null
                        ? '${l10n.aiFallbackApiErrorBadge} (${message.statusCode})'
                        : l10n.aiFallbackApiErrorBadge,
                  },
                  variant: message.source == AiReplySource.gemini
                      ? StatusPillVariant.success
                      : StatusPillVariant.warning,
                ),
                SizedBox(height: spacing.xs),
              ],
              Text(
                message.text,
                style: textStyles.bodyMedium?.copyWith(color: fgColor),
              ),
              if (!isUser && message.sources.isNotEmpty) ...<Widget>[
                SizedBox(height: spacing.sm),
                Text(
                  l10n.aiSourcesLabel,
                  style: textStyles.labelSmall?.copyWith(
                    color: colors.textMuted,
                  ),
                ),
                SizedBox(height: spacing.xs),
                Wrap(
                  spacing: spacing.xs,
                  runSpacing: spacing.xs,
                  children: message.sources.map((src) {
                    return Container(
                      padding: EdgeInsetsDirectional.symmetric(
                        horizontal: spacing.sm,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surfaceSubtle,
                        borderRadius: sizes.pillBorderRadius,
                        border: Border.all(
                          color: colors.borderSubtle,
                          width: sizes.borderWidth,
                        ),
                      ),
                      child: Text(
                        src.title,
                        style: textStyles.labelSmall?.copyWith(
                          color: colors.textMuted,
                        ),
                      ),
                    );
                  }).toList(growable: false),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;

    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: spacing.md,
          vertical: spacing.sm,
        ),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(sizes.radius),
          border: Border.all(color: colors.border, width: sizes.borderWidth),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: colors.primary,
              ),
            ),
            SizedBox(width: spacing.sm),
            Text(
              label,
              style: textStyles.bodySmall?.copyWith(color: colors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}
