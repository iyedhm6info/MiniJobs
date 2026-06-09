import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatPage extends StatefulWidget {
  final String chatId;

  const ChatPage({
    super.key,
    required this.chatId,
  });

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController messageController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  bool chatEnabled = true; // 🔥 FIXED: always enabled

  String commercantName = "Discussion";

  @override
  void initState() {
    super.initState();
    loadChatData();
  }

  ////////////////////////////////////////////////////////////
  /// LOAD CHAT DATA (FIXED)
  ////////////////////////////////////////////////////////////
  Future<void> loadChatData() async {
    try {
      final chatDoc = await FirebaseFirestore.instance
          .collection('chats')
          .doc(widget.chatId)
          .get();

      if (!chatDoc.exists) return;

      final chatData = chatDoc.data() as Map<String, dynamic>;

      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) return;

      final participants = List<String>.from(chatData['participants']);

      final otherUserId =
          participants.firstWhere((id) => id != currentUser.uid);

      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(otherUserId)
          .get();

      setState(() {
        commercantName = userDoc.data()?['name'] ?? "Commerçant";

        // 🔥 FIX: CHAT ALWAYS ACTIVE
        chatEnabled = true;
      });
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  ////////////////////////////////////////////////////////////
  /// SEND MESSAGE (FIXED)
  ////////////////////////////////////////////////////////////
  Future<void> sendMessage() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    if (messageController.text.trim().isEmpty) return;

    final text = messageController.text.trim();

    try {
      await FirebaseFirestore.instance
          .collection('chats')
          .doc(widget.chatId)
          .collection('messages')
          .add({
        'text': text,
        'senderId': user.uid,
        'createdAt': Timestamp.now(),
      });

      await FirebaseFirestore.instance
          .collection('chats')
          .doc(widget.chatId)
          .set({
        'lastMessage': text,
        'lastMessageTime': Timestamp.now(),
      }, SetOptions(merge: true));

      messageController.clear();

      Future.delayed(const Duration(milliseconds: 200), () {
        if (scrollController.hasClients) {
          scrollController.animateTo(
            scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur: $e")),
      );
    }
  }

  String formatTime(Timestamp? timestamp) {
    if (timestamp == null) return "";
    final date = timestamp.toDate();
    return "${date.hour}:${date.minute.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FC),

      //////////////////////////////////////////////////////
      /// APP BAR
      //////////////////////////////////////////////////////
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D47A1),
        title: Text(commercantName),
      ),

      body: Column(
        children: [
          //////////////////////////////////////////////////////
          /// INFO BANNER (REMOVED LOCK)
          //////////////////////////////////////////////////////

          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              "💬 Chat actif",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),

          //////////////////////////////////////////////////////
          /// MESSAGES
          //////////////////////////////////////////////////////
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('chats')
                  .doc(widget.chatId)
                  .collection('messages')
                  .orderBy('createdAt')
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final messages = snapshot.data!.docs;

                if (messages.isEmpty) {
                  return const Center(
                    child: Text("Commencez la discussion 👇"),
                  );
                }

                return ListView.builder(
                  controller: scrollController,
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final data = messages[index].data() as Map<String, dynamic>;

                    final isMe = data['senderId'] == user?.uid;

                    return Align(
                      alignment:
                          isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.all(8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isMe ? Colors.blue : Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(data['text'] ?? ""),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          //////////////////////////////////////////////////////
          /// INPUT (UNLOCKED)
          //////////////////////////////////////////////////////
          Container(
            padding: const EdgeInsets.all(8),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: messageController,
                    decoration: const InputDecoration(
                      hintText: "Écrire un message...",
                      border: InputBorder.none,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send, color: Colors.blue),
                  onPressed: sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
