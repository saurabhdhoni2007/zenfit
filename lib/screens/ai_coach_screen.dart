import 'dart:async';

import 'package:flutter/material.dart';

import '../services/gemini_service.dart';

class AICoachScreen extends StatefulWidget {
  const AICoachScreen({super.key});

  @override
  State<AICoachScreen> createState() => _AICoachScreenState();
}

class _AICoachScreenState extends State<AICoachScreen> {
  final TextEditingController controller = TextEditingController();
  final ScrollController scrollController = ScrollController();

  bool isTyping = false;

  final List<Map<String, dynamic>> messages = [
    {
      'isUser': false,
      'text':
          "Hi! I'm ZenFit AI Coach 👋\n\nAsk me about workouts, muscle gain, fat loss, recovery or gym training.",
    },
  ];

  Future<void> scrollToBottom() async {
    await Future.delayed(const Duration(milliseconds: 150));

    if (!scrollController.hasClients) {
      return;
    }

    await scrollController.animateTo(
      scrollController.position.maxScrollExtent,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  Future<void> sendMessage() async {
    final userMessage = controller.text.trim();

    if (userMessage.isEmpty || isTyping) {
      return;
    }

    setState(() {
      messages.add({'isUser': true, 'text': userMessage});

      isTyping = true;
    });

    controller.clear();

    await scrollToBottom();

    String reply;

    try {
      reply = await GeminiService.ask(
        userMessage,
      ).timeout(const Duration(seconds: 60));
    } on TimeoutException {
      reply = "The AI is taking longer than expected. Please try again.";
    } catch (e) {
      reply =
          "I couldn't connect right now. Please check your internet and try again.";
    }

    if (!mounted) {
      return;
    }

    setState(() {
      isTyping = false;

      messages.add({'isUser': false, 'text': reply});
    });

    await scrollToBottom();
  }

  void clearChat() {
    setState(() {
      messages.clear();

      messages.add({
        'isUser': false,
        'text': "Chat cleared ✓\n\nWhat would you like help with today?",
      });
    });
  }

  @override
  void dispose() {
    controller.dispose();
    scrollController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0C),

      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0A0C),
        elevation: 0,
        titleSpacing: 16,
        title: const Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: Color(0xFFC8F135),
              child: Icon(
                Icons.smart_toy_rounded,
                color: Colors.black,
                size: 21,
              ),
            ),
            SizedBox(width: 11),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ZenFit AI Coach',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Fitness Assistant',
                  style: TextStyle(color: Colors.grey, fontSize: 11),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: isTyping ? null : clearChat,
            tooltip: 'Clear chat',
            icon: const Icon(Icons.delete_outline_rounded, color: Colors.grey),
          ),
        ],
      ),

      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                itemCount: messages.length + (isTyping ? 1 : 0),
                itemBuilder: (context, index) {
                  if (isTyping && index == messages.length) {
                    return const _TypingBubble();
                  }

                  final message = messages[index];

                  final bool isUser = message['isUser'] as bool;

                  final String text = message['text'] as String;

                  return _MessageBubble(isUser: isUser, text: text);
                },
              ),
            ),

            Container(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
              decoration: const BoxDecoration(
                color: Color(0xFF111111),
                border: Border(top: BorderSide(color: Color(0xFF222222))),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller,
                      enabled: !isTyping,
                      minLines: 1,
                      maxLines: 4,
                      textCapitalization: TextCapitalization.sentences,
                      style: const TextStyle(color: Colors.white, fontSize: 15),
                      decoration: InputDecoration(
                        hintText: isTyping
                            ? 'ZenFit AI is thinking...'
                            : 'Ask your AI Coach...',
                        hintStyle: const TextStyle(color: Colors.grey),
                        filled: true,
                        fillColor: const Color(0xFF1D1D1F),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 13,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onSubmitted: (_) {
                        sendMessage();
                      },
                    ),
                  ),

                  const SizedBox(width: 10),

                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: isTyping
                          ? const Color(0xFF252525)
                          : const Color(0xFFC8F135),
                      shape: BoxShape.circle,
                    ),
                    child: isTyping
                        ? const Padding(
                            padding: EdgeInsets.all(15),
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Color(0xFFC8F135),
                            ),
                          )
                        : IconButton(
                            onPressed: sendMessage,
                            icon: const Icon(
                              Icons.arrow_upward_rounded,
                              color: Colors.black,
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final bool isUser;
  final String text;

  const _MessageBubble({required this.isUser, required this.text});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.82,
        ),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
        decoration: BoxDecoration(
          color: isUser ? const Color(0xFFC8F135) : const Color(0xFF1B1B1D),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(19),
            topRight: const Radius.circular(19),
            bottomLeft: Radius.circular(isUser ? 19 : 5),
            bottomRight: Radius.circular(isUser ? 5 : 19),
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isUser ? Colors.black : Colors.white,
            fontSize: 15,
            height: 1.4,
          ),
        ),
      ),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        decoration: BoxDecoration(
          color: const Color(0xFF1B1B1D),
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 15,
              height: 15,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Color(0xFFC8F135),
              ),
            ),
            SizedBox(width: 10),
            Text(
              'ZenFit AI is thinking...',
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}
