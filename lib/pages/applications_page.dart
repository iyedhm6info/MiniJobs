import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'chat_page.dart';

class ApplicationsPage extends StatelessWidget {
  const ApplicationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D47A1),
        title: const Text("Candidatures"),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('applications')
            .where(
              'commercantId',
              isEqualTo: currentUser!.uid,
            )
            .orderBy(
              'createdAt',
              descending: true,
            )
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "Aucune candidature",
              ),
            );
          }

          final applications = snapshot.data!.docs;

          return ListView.builder(
            itemCount: applications.length,
            itemBuilder: (context, index) {
              final app = applications[index];

              final data = app.data() as Map<String, dynamic>;

              return Container(
                margin: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                child: Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  elevation: 2,
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),

                    //////////////////////////////////////////////////////
                    /// AVATAR
                    //////////////////////////////////////////////////////

                    leading: CircleAvatar(
                      backgroundColor: Colors.blue.shade100,
                      child: const Icon(
                        Icons.person,
                        color: Colors.blue,
                      ),
                    ),

                    //////////////////////////////////////////////////////
                    /// NAME
                    //////////////////////////////////////////////////////

                    title: Text(
                      data['fullName'] ?? "Candidat",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    //////////////////////////////////////////////////////
                    /// PHONE
                    //////////////////////////////////////////////////////

                    subtitle: Text(
                      data['phone'] ?? '',
                    ),

                    //////////////////////////////////////////////////////
                    /// BUTTONS
                    //////////////////////////////////////////////////////

                    trailing: SizedBox(
                      width: 130,
                      child: data['status'] == 'pending'
                          ? Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                ////////////////////////////////////////////
                                /// ACCEPT
                                ////////////////////////////////////////////

                                CircleAvatar(
                                  backgroundColor: Colors.green,
                                  radius: 18,
                                  child: IconButton(
                                    padding: EdgeInsets.zero,
                                    icon: const Icon(
                                      Icons.check,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                                    onPressed: () async {
                                      //////////////////////////////////////////////////
                                      /// UPDATE STATUS
                                      //////////////////////////////////////////////////

                                      await FirebaseFirestore.instance
                                          .collection('applications')
                                          .doc(app.id)
                                          .update({
                                        'status': 'accepted',
                                        'chatEnabled': true,
                                      });

                                      //////////////////////////////////////////////////
                                      /// SEND MESSAGE
                                      //////////////////////////////////////////////////

                                      await FirebaseFirestore.instance
                                          .collection('chats')
                                          .doc(app.id)
                                          .collection('messages')
                                          .add({
                                        'text':
                                            "✅ Votre candidature a été acceptée",
                                        'senderId': 'system',
                                        'createdAt': Timestamp.now(),
                                      });

                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            "Candidat accepté ✅",
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),

                                const SizedBox(width: 8),

                                ////////////////////////////////////////////
                                /// REFUSE
                                ////////////////////////////////////////////

                                CircleAvatar(
                                  backgroundColor: Colors.red,
                                  radius: 18,
                                  child: IconButton(
                                    padding: EdgeInsets.zero,
                                    icon: const Icon(
                                      Icons.close,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                                    onPressed: () async {
                                      await FirebaseFirestore.instance
                                          .collection('applications')
                                          .doc(app.id)
                                          .update({
                                        'status': 'refused',
                                        'chatEnabled': false,
                                      });

                                      await FirebaseFirestore.instance
                                          .collection('chats')
                                          .doc(app.id)
                                          .collection('messages')
                                          .add({
                                        'text':
                                            "❌ Votre candidature a été refusée",
                                        'senderId': 'system',
                                        'createdAt': Timestamp.now(),
                                      });

                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            "Candidat refusé ❌",
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            )

                          ////////////////////////////////////////////////
                          /// STATUS
                          ////////////////////////////////////////////////

                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  data['status'],
                                  style: TextStyle(
                                    color: data['status'] == 'accepted'
                                        ? Colors.green
                                        : Colors.red,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                IconButton(
                                  icon: const Icon(
                                    Icons.chat,
                                  ),
                                  onPressed: data['status'] == 'accepted'
                                      ? () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => ChatPage(
                                                chatId: app.id,
                                              ),
                                            ),
                                          );
                                        }
                                      : null,
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
