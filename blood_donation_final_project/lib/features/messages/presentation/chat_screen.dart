import 'package:flutter/material.dart';

class Message {
  final String text;
  final bool isMine;
  final String time;

  const Message({
    required this.text,
    required this.isMine,
    required this.time,
  });
}

class ChatScreen extends StatefulWidget {
  final String name;

  const ChatScreen({super.key, required this.name});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  static const red = Color(0xFFD6283C);
  static const lightRed = Color(0xFFFDECEE);
  static const borderColor = Color(0xFFEDE3E1);
  static const green = Color(0xFF1E8E5A);

  final controller = TextEditingController();
  final scrollController = ScrollController();

  final messages = <Message>[
    const Message(
      text:
      'Hi Elena, thank you for responding to our O- request at Mercy General. Are you able to come this afternoon?',
      isMine: true,
      time: '10:04 AM',
    ),
    const Message(
      text:
      'Yes, of course! I am heading out now and should be at Surgical Wing B in about 10 minutes.',
      isMine: false,
      time: '10:06 AM',
    ),
    const Message(
      text: 'I am 5 mins away from Mercy General.',
      isMine: false,
      time: '10:08 AM',
    ),
  ];

  @override
  void dispose() {
    controller.dispose();
    scrollController.dispose();
    super.dispose();
  }

  void sendMessage() {
    final text = controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      messages.add(
        Message(
          text: text,
          isMine: true,
          time: TimeOfDay.now().format(context),
        ),
      );
    });
    controller.clear();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      scrollController.animateTo(
        scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF9F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: const Color(0xFFF1ECEB),
              child: Icon(Icons.person, size: 20, color: Colors.grey.shade500),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          widget.name,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.verified, size: 14, color: green),
                    ],
                  ),
                  const Text(
                    'Available Now · 0.8 km',
                    style: TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () {},
              child: Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: lightRed,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.phone_outlined, size: 18, color: red),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              controller: scrollController,
              padding: const EdgeInsets.all(16),
              children: [
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1ECEB),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Today',
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                ...messages.map(bubble),
              ],
            ),
          ),
          inputBar(),
        ],
      ),
    );
  }

  Widget bubble(Message m) {
    final maxWidth = MediaQuery.of(context).size.width * 0.75;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment:
        m.isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Container(
            constraints: BoxConstraints(maxWidth: maxWidth),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: m.isMine ? red : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: m.isMine ? null : Border.all(color: borderColor),
            ),
            child: Text(
              m.text,
              style: TextStyle(
                fontSize: 14,
                color: m.isMine ? Colors.white : Colors.black87,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            m.time,
            style: const TextStyle(fontSize: 10, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget inputBar() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                onSubmitted: (_) => sendMessage(),
                decoration: InputDecoration(
                  hintText: 'Write a message...',
                  hintStyle: const TextStyle(color: Colors.grey, fontSize: 13),
                  filled: true,
                  fillColor: const Color(0xFFF6F2F1),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            InkWell(
              customBorder: const CircleBorder(),
              onTap: sendMessage,
              child: Container(
                width: 42,
                height: 42,
                decoration: const BoxDecoration(
                  color: red,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.send, size: 18, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}