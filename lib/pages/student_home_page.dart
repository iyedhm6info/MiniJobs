import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'profile_page.dart';
import 'offer_detail_page.dart';
import 'messages_page.dart';
import 'applications_page.dart';
import 'chat_page.dart';

class StudentHomePage extends StatefulWidget {
  const StudentHomePage({super.key});

  @override
  State<StudentHomePage> createState() => _StudentHomePageState();
}

class _StudentHomePageState extends State<StudentHomePage> {
  String userLocation = "Chargement...";
  int currentIndex = 0;

  ////////////////////////////////////////////////////////////
  /// FILTERS
  ////////////////////////////////////////////////////////////

  String selectedSex = "Tous";
  String selectedJobType = "Tous";
  String selectedTime = "Tous";

  ////////////////////////////////////////////////////////////
  /// SEARCH
  ////////////////////////////////////////////////////////////

  final searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    getUserLocation();
  }

  ////////////////////////////////////////////////////////////
  /// LOCATION
  ////////////////////////////////////////////////////////////

  Future<void> getUserLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        setState(() {
          userLocation = "GPS désactivé";
        });
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          userLocation = "Permission refusée";
        });
        return;
      }

      Position position = await Geolocator.getCurrentPosition();

      setState(() {
        userLocation =
            "${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}";
      });
    } catch (e) {
      setState(() {
        userLocation = "Erreur localisation";
      });
    }
  }

  ////////////////////////////////////////////////////////////
  /// NAVIGATION
  ////////////////////////////////////////////////////////////

  void onTabTapped(int index) {
    setState(() {
      currentIndex = index;
    });

    final user = FirebaseAuth.instance.currentUser;

    if (index == 1 && user != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => MessagesPage(userId: user.uid),
        ),
      );
    }

    if (index == 2) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const ApplicationsPage(),
        ),
      );
    }

    if (index == 3) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const ProfilePage(),
        ),
      );
    }
  }

  ////////////////////////////////////////////////////////////
  /// NOTIFICATIONS
  ////////////////////////////////////////////////////////////

  void openNotifications(User user) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.70,
          padding: const EdgeInsets.all(18),
          decoration: const BoxDecoration(
            color: Color(0xFFF5F7FB),
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(30),
            ),
          ),
          child: Column(
            children: [
              Container(
                width: 60,
                height: 6,
                decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              const SizedBox(height: 20),
              const Row(
                children: [
                  Text(
                    "Notifications",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              //////////////////////////////////////////////////
              /// NOTIFICATION LIST
              //////////////////////////////////////////////////

              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('applications')
                      .where(
                        'studentId',
                        isEqualTo: user.uid,
                      )
                      .where(
                    'notification',
                    whereIn: [
                      'accepted',
                      'refused',
                    ],
                  ).snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(
                        child: CircularProgressIndicator(),
                      );
                    }

                    final notifications = snapshot.data!.docs;

                    if (notifications.isEmpty) {
                      return const Center(
                        child: Text("Aucune notification"),
                      );
                    }

                    return ListView.builder(
                      itemCount: notifications.length,
                      itemBuilder: (context, index) {
                        final app = notifications[index];

                        final data = app.data() as Map<String, dynamic>;

                        final status = data['notification'];

                        return GestureDetector(
                          onTap: () async {
                            Navigator.pop(context);

                            if (status == 'accepted') {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ChatPage(
                                    chatId: data['chatId'],
                                  ),
                                ),
                              );
                            }

                            await FirebaseFirestore.instance
                                .collection('applications')
                                .doc(app.id)
                                .update({
                              'notificationSeen': true,
                            });
                          },
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 15),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(22),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 10,
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 55,
                                  height: 55,
                                  decoration: BoxDecoration(
                                    color: status == 'accepted'
                                        ? Colors.green.shade100
                                        : Colors.red.shade100,
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  child: Icon(
                                    status == 'accepted'
                                        ? Icons.check_circle_rounded
                                        : Icons.cancel_rounded,
                                    color: status == 'accepted'
                                        ? Colors.green
                                        : Colors.red,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        status == 'accepted'
                                            ? "Candidature acceptée"
                                            : "Candidature refusée",
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        status == 'accepted'
                                            ? "Le chat est maintenant activé"
                                            : "Votre candidature a été refusée",
                                        style: const TextStyle(
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  ////////////////////////////////////////////////////////////
  /// UI
  ////////////////////////////////////////////////////////////

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),

      ////////////////////////////////////////////////////////
      /// APP BAR
      ////////////////////////////////////////////////////////

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,

        title: const Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: Color(0xFF1565C0),
              child: Icon(
                Icons.work_outline_rounded,
                color: Colors.white,
              ),
            ),
            SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Mini Jobs",
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 22,
                  ),
                ),
                Text(
                  "Trouve ton job facilement",
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),

        //////////////////////////////////////////////////////
        /// NOTIFICATIONS
        //////////////////////////////////////////////////////

        actions: [
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('applications')
                .where(
                  'studentId',
                  isEqualTo: user?.uid,
                )
                .where(
                  'notificationSeen',
                  isEqualTo: false,
                )
                .snapshots(),
            builder: (context, snapshot) {
              int count = snapshot.data?.docs.length ?? 0;

              return Padding(
                padding: const EdgeInsets.only(right: 15),
                child: Stack(
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: IconButton(
                        onPressed: () {
                          openNotifications(user!);
                        },
                        icon: const Icon(
                          Icons.notifications_none_rounded,
                          color: Color(0xFF1565C0),
                        ),
                      ),
                    ),
                    if (count > 0)
                      Positioned(
                        right: 8,
                        top: 8,
                        child: Container(
                          padding: const EdgeInsets.all(5),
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

      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            //////////////////////////////////////////////////
            /// HEADER
            //////////////////////////////////////////////////

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF1565C0),
                    Color(0xFF42A5F5),
                  ],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Trouver un Mini Job 🚀",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 25,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    "Cherchez des missions proches de vous",
                    style: TextStyle(
                      color: Colors.white70,
                    ),
                  ),

                  const SizedBox(height: 20),

                  //////////////////////////////////////////////////
                  /// SEARCH
                  //////////////////////////////////////////////////

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: TextField(
                      controller: searchController,
                      onChanged: (value) {
                        setState(() {});
                      },
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: "Rechercher une offre...",
                        icon: Icon(
                          Icons.search_rounded,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            //////////////////////////////////////////////////
            /// LOCATION
            //////////////////////////////////////////////////

            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.red.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.location_on_rounded,
                      color: Colors.red,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      userLocation,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: modernFilter(
                    value: selectedSex,
                    icon: Icons.people,
                    items: const ["Tous", "Homme", "Femme"],
                    onChanged: (v) {
                      setState(() {
                        selectedSex = v!;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: modernFilter(
                    value: selectedJobType,
                    icon: Icons.work,
                    items: const ["Tous", "Temps plein", "Temps partiel"],
                    onChanged: (v) {
                      setState(() {
                        selectedJobType = v!;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: modernFilter(
                    value: selectedTime,
                    icon: Icons.schedule,
                    items: const ["Tous", "Matin", "Après-midi", "Soir"],
                    onChanged: (v) {
                      setState(() {
                        selectedTime = v!;
                      });
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),
            //////////////////////////////////////////////////
            /// OFFERS LIST
            //////////////////////////////////////////////////

            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('offers')
                    .orderBy(
                      'createdAt',
                      descending: true,
                    )
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  final offers = snapshot.data!.docs;

                  return ListView.builder(
                    itemCount: offers.length,
                    itemBuilder: (context, index) {
                      final doc = offers[index];

                      final data = doc.data() as Map<String, dynamic>;

                      return ModernJobCard(
                        offerId: doc.id,
                        commercantId: data['userId'] ?? '',
                        title: data['title'] ?? '',
                        location: data['location'] ?? '',
                        time: data['time'] ?? '',
                        price: data['price'] ?? '',
                        latitude: data['latitude'],
                        longitude: data['longitude'],
                        jobType: data['jobType'] ?? '',
                        isUrgent: data['isUrgent'] ?? false,
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),

      ////////////////////////////////////////////////////////
      /// BOTTOM NAV
      ////////////////////////////////////////////////////////

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: onTabTapped,
        selectedItemColor: const Color(0xFF1565C0),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: "Accueil",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline),
            label: "Messages",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assignment_rounded),
            label: "Candidatures",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline_rounded),
            label: "Profil",
          ),
        ],
      ),
    );
  }

  ////////////////////////////////////////////////////////////
  /// FILTER
  ////////////////////////////////////////////////////////////

  Widget modernFilter({
    required String value,
    required IconData icon,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          icon: Icon(icon, color: const Color(0xFF1565C0)),
          items: items.map((item) {
            return DropdownMenuItem(
              value: item,
              child: Text(item),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

//////////////////////////////////////////////////////////////////

//////////////////////////////////////////////////////////////////
// NORMAL JOB CARD
//////////////////////////////////////////////////////////////////

class ModernJobCard extends StatelessWidget {
  final String offerId;
  final String commercantId;
  final String title;
  final String location;
  final String time;
  final String price;
  final String jobType;
  final bool isUrgent;

  final double? latitude;
  final double? longitude;

  const ModernJobCard({
    super.key,
    required this.offerId,
    required this.commercantId,
    required this.title,
    required this.location,
    required this.time,
    required this.price,
    required this.jobType,
    required this.isUrgent,
    this.latitude,
    this.longitude,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => OfferDetailPage(
              offerId: offerId,
              commercantId: commercantId,
              title: title,
              location: location,
              time: time,
              price: price,
              latitude: latitude,
              longitude: longitude,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 18),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isUrgent ? Colors.red.shade50 : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: isUrgent
              ? Border.all(
                  color: Colors.red,
                  width: 2,
                )
              : null,
        ),
        child: Column(
          children: [
            if (isUrgent)
              Row(
                children: [
                  const Icon(
                    Icons.local_fire_department,
                    color: Colors.red,
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    "OFFRE URGENTE",
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            if (isUrgent) const SizedBox(height: 14),
            Row(
              children: [
                Container(
                  width: 65,
                  height: 65,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isUrgent
                          ? [
                              Colors.red.shade400,
                              Colors.red.shade700,
                            ]
                          : [
                              Colors.blue.shade400,
                              Colors.blue.shade700,
                            ],
                    ),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(
                    Icons.work_outline_rounded,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        location,
                        style: const TextStyle(
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        time,
                        style: const TextStyle(
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    Text(
                      price,
                      style: TextStyle(
                        color: isUrgent ? Colors.red : Colors.green,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
