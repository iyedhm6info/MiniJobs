import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'create_offer_page.dart';
import 'applications_page.dart';

class BusinessHomePage extends StatefulWidget {
  const BusinessHomePage({super.key});

  @override
  State<BusinessHomePage> createState() => _BusinessHomePageState();
}

class _BusinessHomePageState extends State<BusinessHomePage> {
  ////////////////////////////////////////////////////////////
  /// UPDATE STATUS
  ////////////////////////////////////////////////////////////

  Future<void> updateStatus(
    String applicationId,
    String status,
    String offerId,
  ) async {
    try {
      ////////////////////////////////////////////////////////
      /// APPLICATION
      ////////////////////////////////////////////////////////

      await FirebaseFirestore.instance
          .collection('applications')
          .doc(applicationId)
          .update({
        'status': status,
        'chatEnabled': status == 'accepted',
        'notification': status,
        'notificationSeen': false,
      });

      ////////////////////////////////////////////////////////
      /// INCREMENT CURRENT APPLICANTS
      ////////////////////////////////////////////////////////

      if (status == 'accepted') {
        await FirebaseFirestore.instance
            .collection('offers')
            .doc(offerId)
            .update({
          'currentApplicants': FieldValue.increment(1),
        });
      }
    } catch (e) {
      debugPrint("ERROR: $e");
    }
  }

  ////////////////////////////////////////////////////////////
  /// DELETE OFFER
  ////////////////////////////////////////////////////////////

  Future<void> deleteOffer(String offerId) async {
    await FirebaseFirestore.instance.collection('offers').doc(offerId).delete();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: Colors.red,
        content: Text("Offre supprimée"),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FC),

      ////////////////////////////////////////////////////////
      /// FLOATING BUTTON
      ////////////////////////////////////////////////////////

      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF1565C0),
        elevation: 0,
        icon: const Icon(
          Icons.add,
          color: Colors.white,
        ),
        label: const Text(
          "Nouvelle Offre",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const CreateOfferPage(),
            ),
          );
        },
      ),

      ////////////////////////////////////////////////////////
      /// APP BAR
      ////////////////////////////////////////////////////////

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        automaticallyImplyLeading: false,
        title: const Text(
          "Business Dashboard",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),

        //////////////////////////////////////////////////////
        /// NOTIFICATION
        //////////////////////////////////////////////////////

        actions: [
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('applications')
                .where(
                  'commercantId',
                  isEqualTo: user?.uid,
                )
                .where(
                  'status',
                  isEqualTo: 'pending',
                )
                .snapshots(),
            builder: (context, snapshot) {
              int count = snapshot.data?.docs.length ?? 0;

              return Padding(
                padding: const EdgeInsets.only(right: 15),
                child: Stack(
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.notifications_rounded,
                        color: Color(0xFF1565C0),
                        size: 30,
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ApplicationsPage(),
                          ),
                        );
                      },
                    ),
                    if (count > 0)
                      Positioned(
                        right: 5,
                        top: 5,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            count.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ),

      ////////////////////////////////////////////////////////
      /// BODY
      ////////////////////////////////////////////////////////

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //////////////////////////////////////////////////
            /// HEADER
            //////////////////////////////////////////////////

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF1565C0),
                    Color(0xFF42A5F5),
                  ],
                ),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Bienvenue 👋",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 15,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    "Gérez vos offres\net candidats",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 28,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            //////////////////////////////////////////////////
            /// STATS
            //////////////////////////////////////////////////

            Row(
              children: [
                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('offers')
                        .where(
                          'userId',
                          isEqualTo: user?.uid,
                        )
                        .snapshots(),
                    builder: (context, snapshot) {
                      final offers = snapshot.data?.docs ?? [];

                      return statCard(
                        offers.length.toString(),
                        "Offres",
                        Icons.work_outline_rounded,
                        Colors.blue,
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('applications')
                        .where(
                          'commercantId',
                          isEqualTo: user?.uid,
                        )
                        .snapshots(),
                    builder: (context, snapshot) {
                      final apps = snapshot.data?.docs ?? [];

                      return statCard(
                        apps.length.toString(),
                        "Demandes",
                        Icons.groups_rounded,
                        Colors.orange,
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('offers')
                        .where(
                          'userId',
                          isEqualTo: user?.uid,
                        )
                        .where(
                          'isUrgent',
                          isEqualTo: true,
                        )
                        .snapshots(),
                    builder: (context, snapshot) {
                      final urgent = snapshot.data?.docs ?? [];

                      return statCard(
                        urgent.length.toString(),
                        "Urgentes",
                        Icons.priority_high_rounded,
                        Colors.red,
                      );
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 35),

            //////////////////////////////////////////////////
            /// MES OFFRES
            //////////////////////////////////////////////////

            const Text(
              "Mes Offres",
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 18),

            //////////////////////////////////////////////////
            /// OFFERS STREAM
            //////////////////////////////////////////////////

            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('offers')
                  .where(
                    'userId',
                    isEqualTo: user?.uid,
                  )
                  .orderBy(
                    'createdAt',
                    descending: true,
                  )
                  .snapshots(),
              builder: (context, snapshot) {
                //////////////////////////////////////////////////
                /// LOADING
                //////////////////////////////////////////////////

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(30),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                //////////////////////////////////////////////////
                /// EMPTY
                //////////////////////////////////////////////////

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(35),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: const Column(
                      children: [
                        Icon(
                          Icons.work_outline_rounded,
                          size: 70,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 15),
                        Text(
                          "Aucune offre",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                final offers = snapshot.data!.docs;

                //////////////////////////////////////////////////
                /// LIST
                //////////////////////////////////////////////////

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: offers.length,
                  itemBuilder: (context, index) {
                    final offer = offers[index];

                    final data = offer.data() as Map<String, dynamic>;

                    final bool isUrgent = data['isUrgent'] ?? false;

                    final int maxApplicants = data['maxApplicants'] ?? 999;

                    final int currentApplicants =
                        data['currentApplicants'] ?? 0;

                    final bool full = currentApplicants >= maxApplicants;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 20),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(
                              0.04,
                            ),
                            blurRadius: 12,
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          //////////////////////////////////////////////////
                          /// TOP
                          //////////////////////////////////////////////////

                          Row(
                            children: [
                              Container(
                                width: 65,
                                height: 65,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  gradient: LinearGradient(
                                    colors: isUrgent
                                        ? [
                                            Colors.red,
                                            Colors.orange,
                                          ]
                                        : [
                                            const Color(
                                              0xFF1565C0,
                                            ),
                                            const Color(
                                              0xFF42A5F5,
                                            ),
                                          ],
                                  ),
                                ),
                                child: Icon(
                                  isUrgent
                                      ? Icons.flash_on_rounded
                                      : Icons.work_rounded,
                                  color: Colors.white,
                                  size: 34,
                                ),
                              ),
                              const SizedBox(width: 15),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            data['title'] ?? '',
                                            style: const TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        if (isUrgent)
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 6,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.red,
                                              borderRadius:
                                                  BorderRadius.circular(
                                                30,
                                              ),
                                            ),
                                            child: const Text(
                                              "URGENT",
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 11,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      data['location'] ?? '',
                                      style: TextStyle(
                                        color: Colors.grey.shade700,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      "${data['price']} DA",
                                      style: const TextStyle(
                                        color: Colors.green,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 20),

                          //////////////////////////////////////////////////
                          /// APPLICANTS
                          //////////////////////////////////////////////////

                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(15),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade100,
                                    borderRadius: BorderRadius.circular(
                                      18,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.groups_rounded,
                                        color: Color(0xFF1565C0),
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        "$currentApplicants / $maxApplicants candidats",
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 18),

                          //////////////////////////////////////////////////
                          /// STATUS
                          //////////////////////////////////////////////////

                          if (full)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.red.shade50,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: const Row(
                                children: [
                                  Icon(
                                    Icons.lock_rounded,
                                    color: Colors.red,
                                  ),
                                  SizedBox(width: 10),
                                  Text(
                                    "Nombre maximum atteint",
                                    style: TextStyle(
                                      color: Colors.red,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                          const SizedBox(height: 18),

                          //////////////////////////////////////////////////
                          /// BUTTONS
                          //////////////////////////////////////////////////

                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            const ApplicationsPage(),
                                      ),
                                    );
                                  },
                                  icon: const Icon(
                                    Icons.people_alt_rounded,
                                    color: Colors.white,
                                  ),
                                  label: const Text(
                                    "Candidatures",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(
                                      0xFF1565C0,
                                    ),
                                    elevation: 0,
                                    minimumSize: const Size(
                                      double.infinity,
                                      55,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                        18,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.red.shade50,
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: IconButton(
                                  onPressed: () {
                                    deleteOffer(offer.id);
                                  },
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    color: Colors.red,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),

            const SizedBox(height: 120),
          ],
        ),
      ),
    );
  }

  ////////////////////////////////////////////////////////////
  /// STAT CARD
  ////////////////////////////////////////////////////////////

  Widget statCard(
    String value,
    String label,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 20,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: color,
            size: 30,
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 24,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            label,
            style: const TextStyle(
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}
