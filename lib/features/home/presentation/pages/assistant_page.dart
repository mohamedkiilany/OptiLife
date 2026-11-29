import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:optilife_app/core/models/chat_message.dart';
import 'package:optilife_app/core/services/optilife_api_service.dart';
import 'package:optilife_app/core/theme/app_colors.dart';
import 'package:optilife_app/features/home/presentation/widgets/assistant_chat_controls.dart';
import 'package:optilife_app/features/home/presentation/widgets/assistant_chat_header.dart';
import 'package:optilife_app/features/home/presentation/widgets/assistant_chat_messages.dart';

class AssistantPage extends StatefulWidget {
  const AssistantPage({super.key});

  @override
  State<AssistantPage> createState() => _AssistantPageState();
}

class _AssistantPageState extends State<AssistantPage> {
  static const _greeting =
      'Hi! I\'m your OptiLife Coach. Tell me how your day is going and I\'ll '
      'adapt your workouts and meals to fit.';

  static const _suggestions = [
    'I only have 10 minutes',
    'Show cheaper dinner',
    'Swap lunch for something lighter',
  ];

  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final _messages = <ChatMessage>[
    ChatMessage(text: _greeting, isUser: false),
  ];

  CancelToken? _cancelToken;
  bool _loading = false;

  @override
  void dispose() {
    _cancelToken?.cancel();
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _send(String raw) async {
    final text = raw.trim();
    if (text.isEmpty || _loading) return;

    _controller.clear();
    setState(() {
      _messages.add(ChatMessage(text: text, isUser: true));
      _loading = true;
    });
    _scrollToBottom();

    _cancelToken = CancelToken();
    final api = context.read<OptiLifeApiService>();

    String reply;
    try {
      reply = await api.sendChatMessage(text, cancelToken: _cancelToken);
      if (reply.isEmpty) reply = 'I didn\'t get a response. Please try again.';
    } catch (e) {
      if (e is DioException && CancelToken.isCancel(e)) return;
      reply = e.toString().replaceFirst('Exception: ', '');
    }

    if (!mounted) return;
    setState(() {
      _messages.add(ChatMessage(text: reply, isUser: false));
      _loading = false;
    });
    _scrollToBottom();
  }

  void _clearChat() {
    _cancelToken?.cancel();
    setState(() {
      _loading = false;
      _messages
        ..clear()
        ..add(ChatMessage(text: _greeting, isUser: false));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgLight,
      body: SafeArea(
        child: Column(
          children: [
            AssistantChatHeader(onClear: _clearChat),
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                itemCount: _messages.length + 1 + (_loading ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == 0) return const ChatDateChip();
                  final messageIndex = index - 1;
                  if (messageIndex == _messages.length) {
                    return const ChatTypingIndicator();
                  }
                  return ChatMessageBubble(message: _messages[messageIndex]);
                },
              ),
            ),
            SizedBox(
              height: 42,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _suggestions.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, index) => ChatSuggestionChip(
                  label: _suggestions[index],
                  onTap: () => _send(_suggestions[index]),
                ),
              ),
            ),
            ChatInputBar(
              controller: _controller,
              enabled: !_loading,
              onSend: () => _send(_controller.text),
            ),
          ],
        ),
      ),
    );
  }
}
