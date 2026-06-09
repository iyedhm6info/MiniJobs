import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'chat_page.dart';

class MessagesPage extends StatelessWidget {
  final String userId;

  const MessagesPage({
    super.key,
    required this.userId,
  });

  ////////////////////////////////////////////////////////////
  /// FORMAT TIME
  ////////////////////////////////////////////////////////////

  String formatTime(Timestamp? timestamp) {
    if (timestamp == null) return "";

    final date = timestamp.toDate();

    return "${date.hour}:${date.minute.toString().padLeft(2, '0')}";
  }

  ////////////////////////////////////////////////////////////
  /// UI
  ////////////////////////////////////////////////////////////

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FC),

      ////////////////////////////////////////////////////////
      /// APP BAR
      ////////////////////////////////////////////////////////

      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFFF4F7FC),
        foregroundColor: Colors.black,
        centerTitle: false,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Messages",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 28,
              ),
            ),
            SizedBox(height: 4),
            Text(
              "Vos discussions acceptées",
              style: TextStyle(
                color: Colors.grey,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),

      ////////////////////////////////////////////////////////
      /// BODY
      ////////////////////////////////////////////////////////

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('applications')
            .where(
              'studentId',
              isEqualTo: userId,
            )
            .where(
              'status',
              isEqualTo: 'accepted',
            )
            .orderBy(
              'createdAt',
              descending: true,
            )
            .snapshots(),
        builder: (context, snapshot) {
          ////////////////////////////////////////////////////
          /// LOADING
          ////////////////////////////////////////////////////

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          ////////////////////////////////////////////////////
          /// ERROR
          ////////////////////////////////////////////////////

          if (snapshot.hasError) {
            return Center(
              child: Text(
                "Erreur : ${snapshot.error}",
              ),
            );
          }

          ////////////////////////////////////////////////////
          /// EMPTY
          ////////////////////////////////////////////////////

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(30),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    //////////////////////////////////////////////////
                    /// ICON
                    //////////////////////////////////////////////////

                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.blue.shade100,
                            Colors.blue.shade50,
                          ],
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.chat_bubble_outline_rounded,
                        size: 60,
                        color: Colors.blue.shade700,
                      ),
                    ),

                    const SizedBox(height: 28),

                    //////////////////////////////////////////////////
                    /// TITLE
                    //////////////////////////////////////////////////

                    const Text(
                      "Aucune discussion",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    //////////////////////////////////////////////////
                    /// SUBTITLE
                    //////////////////////////////////////////////////

                    const Text(
                      "Les commerçants qui acceptent vos candidatures apparaîtront ici.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 15,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final applications = snapshot.data!.docs;

          //////////////////////////////////////////////////////
          /// LIST
          //////////////////////////////////////////////////////

          return ListView.builder(
            padding: const EdgeInsets.all(18),
            itemCount: applications.length,
            itemBuilder: (context, index) {
              final application =
                  applications[index].data() as Map<String, dynamic>;

              final String commercantId = application['commercantId'] ?? "";

              final String chatId = application['chatId'] ?? "";

              ////////////////////////////////////////////////////
              /// SECURITY
              ////////////////////////////////////////////////////

              if (chatId.isEmpty) {
                return const SizedBox();
              }

              ////////////////////////////////////////////////////
              /// LOAD COMMERCANT
              ////////////////////////////////////////////////////

              return FutureBuilder<DocumentSnapshot>(
                future: FirebaseFirestore.instance
                    .collection('users')
                    .doc(commercantId)
                    .get(),
                builder: (context, userSnapshot) {
                  //////////////////////////////////////////////////
                  /// DEFAULT VALUES
                  //////////////////////////////////////////////////

                  String commercantName = "Commerçant";

                  if (userSnapshot.hasData &&
                      userSnapshot.data != null &&
                      userSnapshot.data!.exists) {
                    final data =
                        userSnapshot.data!.data() as Map<String, dynamic>;

                    commercantName = data['name'] ?? "Commerçant";
                  }

                  //////////////////////////////////////////////////
                  /// CHAT TILE
                  //////////////////////////////////////////////////

                  return StreamBuilder<DocumentSnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('chats')
                        .doc(chatId)
                        .snapshots(),
                    builder: (context, chatSnapshot) {
                      String lastMessage = "Discussion disponible";

                      Timestamp? lastTime;

                      if (chatSnapshot.hasData && chatSnapshot.data!.exists) {
                        final chatData =
                            chatSnapshot.data!.data() as Map<String, dynamic>;

                        lastMessage =
                            chatData['lastMessage'] ?? "Discussion disponible";

                        lastTime = chatData['lastMessageTime'];
                      }

                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ChatPage(
                                chatId: chatId,
                              ),
                            ),
                          );
                        },
                        child: AnimatedContainer(
                          duration: const Duration(
                            milliseconds: 250,
                          ),
                          margin: const EdgeInsets.only(
                            bottom: 18,
                          ),
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(28),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(
                                  0.05,
                                ),
                                blurRadius: 16,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              //////////////////////////////////////
                              /// AVATAR
                              //////////////////////////////////////

                              Stack(
                                children: [
                                  Container(
                                    width: 72,
                                    height: 72,
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          Color(0xFF0D47A1),
                                          Color(0xFF42A5F5),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(
                                        24,
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.storefront_rounded,
                                      color: Colors.white,
                                      size: 36,
                                    ),
                                  ),

                                  //////////////////////////////////
                                  /// ONLINE DOT
                                  //////////////////////////////////

                                  Positioned(
                                    bottom: 4,
                                    right: 4,
                                    child: Container(
                                      width: 16,
                                      height: 16,
                                      decoration: BoxDecoration(
                                        color: Colors.green,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 2,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(width: 16),

                              //////////////////////////////////////
                              /// INFO
                              //////////////////////////////////////

                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    //////////////////////////////////
                                    /// NAME + TIME
                                    //////////////////////////////////

                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            commercantName,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 18,
                                            ),
                                          ),
                                        ),
                                        if (lastTime != null)
                                          Text(
                                            formatTime(
                                              lastTime,
                                            ),
                                            style: const TextStyle(
                                              color: Colors.grey,
                                              fontSize: 12,
                                            ),
                                          ),
                                      ],
                                    ),

                                    const SizedBox(height: 8),

                                    //////////////////////////////////
                                    /// LAST MESSAGE
                                    //////////////////////////////////

                                    Text(
                                      lastMessage.isEmpty
                                          ? "Commencez votre discussion"
                                          : lastMessage,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: Colors.grey.shade700,
                                        fontSize: 14,
                                      ),
                                    ),

                                    const SizedBox(height: 12),

                                    //////////////////////////////////
                                    /// STATUS
                                    //////////////////////////////////

                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.green.shade50,
                                        borderRadius: BorderRadius.circular(
                                          14,
                                        ),
                                      ),
                                      child: const Text(
                                        "Candidature acceptée",
                                        style: TextStyle(
                                          color: Colors.green,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(width: 10),

                              //////////////////////////////////////
                              /// ARROW
                              //////////////////////////////////////

                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xFFF1F4FA,
                                  ),
                                  borderRadius: BorderRadius.circular(
                                    14,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  size: 16,
                                  color: Color(0xFF1565C0),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
