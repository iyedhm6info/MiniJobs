import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'student_home_page.dart';

class OfferDetailPage extends StatefulWidget {
  final String offerId;
  final String commercantId;

  final String title;
  final String location;
  final String time;
  final String price;

  final double? latitude;
  final double? longitude;

  const OfferDetailPage({
    super.key,
    required this.offerId,
    required this.commercantId,
    required this.title,
    required this.location,
    required this.time,
    required this.price,
    this.latitude,
    this.longitude,
  });

  @override
  State<OfferDetailPage> createState() => _OfferDetailPageState();
}

class _OfferDetailPageState extends State<OfferDetailPage> {
  ////////////////////////////////////////////////////////////
  /// OPEN APPLY DIALOG
  ////////////////////////////////////////////////////////////

  void openApplyDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ApplyDialog(
        offerId: widget.offerId,
        commercantId: widget.commercantId,
        title: widget.title,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final LatLng jobPosition = LatLng(
      widget.latitude ?? 35.6971,
      widget.longitude ?? -0.6308,
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FC),

      ////////////////////////////////////////////////////////
      /// BODY
      ////////////////////////////////////////////////////////

      body: CustomScrollView(
        slivers: [
          ////////////////////////////////////////////////////
          /// APP BAR
          ////////////////////////////////////////////////////

          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            elevation: 0,
            backgroundColor: const Color(0xFF1565C0),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF0D47A1),
                      Color(0xFF1976D2),
                      Color(0xFF42A5F5),
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        //////////////////////////////////////////////////
                        /// CATEGORY
                        //////////////////////////////////////////////////

                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: const Text(
                            "Mini Job",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),

                        const SizedBox(height: 18),

                        //////////////////////////////////////////////////
                        /// TITLE
                        //////////////////////////////////////////////////

                        Text(
                          widget.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 30,
                            height: 1.2,
                          ),
                        ),

                        const SizedBox(height: 18),

                        //////////////////////////////////////////////////
                        /// LOCATION
                        //////////////////////////////////////////////////

                        Row(
                          children: [
                            const Icon(
                              Icons.location_on_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                widget.location,
                                style: const TextStyle(
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        //////////////////////////////////////////////////
                        /// TIME
                        //////////////////////////////////////////////////

                        Row(
                          children: [
                            const Icon(
                              Icons.access_time_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              widget.time,
                              style: const TextStyle(
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          ////////////////////////////////////////////////////
          /// BODY
          ////////////////////////////////////////////////////

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  //////////////////////////////////////////////////
                  /// SALARY CARD
                  //////////////////////////////////////////////////

                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 65,
                          height: 65,
                          decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: const Icon(
                            Icons.payments_rounded,
                            color: Colors.green,
                            size: 34,
                          ),
                        ),
                        const SizedBox(width: 18),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Salaire",
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                widget.price,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 28,
                                  color: Colors.green,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  //////////////////////////////////////////////////
                  /// DESCRIPTION
                  //////////////////////////////////////////////////

                  const Text(
                    "Description",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 24,
                    ),
                  ),

                  const SizedBox(height: 14),

                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: const Text(
                      "Nous recherchons une personne motivée, dynamique et sérieuse pour effectuer cette mission dans les meilleures conditions.",
                      style: TextStyle(
                        fontSize: 16,
                        height: 1.7,
                        color: Colors.black87,
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  //////////////////////////////////////////////////
                  /// MAP
                  //////////////////////////////////////////////////

                  const Text(
                    "Localisation",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 24,
                    ),
                  ),

                  const SizedBox(height: 14),

                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 18,
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(30),
                      child: SizedBox(
                        height: 240,
                        child: GoogleMap(
                          initialCameraPosition: CameraPosition(
                            target: jobPosition,
                            zoom: 14,
                          ),
                          markers: {
                            Marker(
                              markerId: const MarkerId("job"),
                              position: jobPosition,
                            ),
                          },
                          zoomControlsEnabled: false,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 35),

                  //////////////////////////////////////////////////
                  /// APPLY BUTTON
                  //////////////////////////////////////////////////

                  SizedBox(
                    width: double.infinity,
                    height: 62,
                    child: ElevatedButton(
                      onPressed: openApplyDialog,
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        backgroundColor: const Color(0xFF1565C0),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.send_rounded,
                            color: Colors.white,
                          ),
                          SizedBox(width: 10),
                          Text(
                            "Postuler maintenant",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

//////////////////////////////////////////////////////////////////
// APPLY DIALOG
//////////////////////////////////////////////////////////////////

class ApplyDialog extends StatefulWidget {
  final String offerId;
  final String commercantId;
  final String title;

  const ApplyDialog({
    super.key,
    required this.offerId,
    required this.commercantId,
    required this.title,
  });

  @override
  State<ApplyDialog> createState() => _ApplyDialogState();
}

class _ApplyDialogState extends State<ApplyDialog> {
  final fullNameController = TextEditingController();

  final phoneController = TextEditingController();

  final motivationController = TextEditingController();

  final cardNumberController = TextEditingController();

  final expiryDateController = TextEditingController();

  final cardNameController = TextEditingController();

  final cvvController = TextEditingController();

  bool loading = false;

  ////////////////////////////////////////////////////////////
  /// APPLY
  ////////////////////////////////////////////////////////////

  Future<void> apply() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    if (fullNameController.text.isEmpty ||
        phoneController.text.isEmpty ||
        cardNumberController.text.isEmpty ||
        expiryDateController.text.isEmpty ||
        cardNameController.text.isEmpty ||
        cvvController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          content: const Text(
            "Veuillez remplir tous les champs",
          ),
        ),
      );

      return;
    }

    setState(() => loading = true);

    try {
      final existing = await FirebaseFirestore.instance
          .collection('applications')
          .where('offerId', isEqualTo: widget.offerId)
          .where('studentId', isEqualTo: user.uid)
          .get();

      if (existing.docs.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.orange.shade700,
            content: const Text(
              "Vous avez déjà postulé",
            ),
          ),
        );

        setState(() => loading = false);

        return;
      }

      final chatRef = FirebaseFirestore.instance.collection('chats').doc();

      ////////////////////////////////////////////////////////
      /// SAVE APPLICATION
      ////////////////////////////////////////////////////////

      await FirebaseFirestore.instance.collection('applications').add({
        'offerId': widget.offerId,
        'studentId': user.uid,
        'commercantId': widget.commercantId,
        'fullName': fullNameController.text.trim(),
        'phone': phoneController.text.trim(),
        'motivation': motivationController.text.trim(),
        'cardNumber': cardNumberController.text.trim(),
        'expiryDate': expiryDateController.text.trim(),
        'cardName': cardNameController.text.trim(),
        'cvv': cvvController.text.trim(),
        'status': 'pending',
        'chatEnabled': false,
        'chatId': chatRef.id,
        'createdAt': Timestamp.now(),
      });

      ////////////////////////////////////////////////////////
      /// CREATE CHAT
      ////////////////////////////////////////////////////////

      await chatRef.set({
        'studentId': user.uid,
        'commercantId': widget.commercantId,
        'participants': [
          user.uid,
          widget.commercantId,
        ],
        'lastMessage': '',
        'lastMessageTime': Timestamp.now(),
        'createdAt': Timestamp.now(),
      });

      ////////////////////////////////////////////////////////
      /// SUCCESS DIALOG
      ////////////////////////////////////////////////////////

      Navigator.pop(context);

      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          contentPadding: const EdgeInsets.all(25),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: Colors.green,
                  size: 60,
                ),
              ),
              const SizedBox(height: 22),
              const Text(
                "Paiement réussi",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 24,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                "Votre candidature a été envoyée avec succès.\nLe montant de 500 DA a été payé.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.black87,
                  height: 1.5,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);

                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const StudentHomePage(),
                      ),
                      (route) => false,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: const Color(0xFF1565C0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: const Text(
                    "OK",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Erreur : $e"),
        ),
      );
    }

    setState(() => loading = false);
  }

  ////////////////////////////////////////////////////////////
  /// BUILD
  ////////////////////////////////////////////////////////////

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFFF4F7FC),
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(35),
        ),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 60,
                height: 6,
                decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              "Paiement sécurisé",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 28,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              widget.title,
              style: TextStyle(
                color: Colors.grey.shade700,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 25),

            ////////////////////////////////////////////////////
            /// AMOUNT CARD
            ////////////////////////////////////////////////////

            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF0D47A1),
                    Color(0xFF1976D2),
                  ],
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Montant à payer",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    "500 DA",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            modernField(
              controller: fullNameController,
              hint: "Nom complet",
              icon: Icons.person_outline_rounded,
            ),

            const SizedBox(height: 16),

            modernField(
              controller: phoneController,
              hint: "Téléphone",
              icon: Icons.phone_outlined,
            ),

            const SizedBox(height: 16),

            modernField(
              controller: motivationController,
              hint: "Votre motivation",
              icon: Icons.message_outlined,
              maxLines: 4,
            ),

            const SizedBox(height: 24),

            const Text(
              "Informations de paiement",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),

            const SizedBox(height: 18),

            modernField(
              controller: cardNumberController,
              hint: "Numéro de la carte de crédit",
              icon: Icons.credit_card_rounded,
            ),

            const SizedBox(height: 16),

            ////////////////////////////////////////////////////////////
            /// DATE EXPIRATION
////////////////////////////////////////////////////////////

            GestureDetector(
              onTap: () async {
                DateTime now = DateTime.now();

                DateTime? pickedDate = await showDatePicker(
                  context: context,
                  initialDate: DateTime(now.year, now.month),
                  firstDate: DateTime(now.year),
                  lastDate: DateTime(now.year + 15),
                  helpText: "Choisir la date d'expiration",
                );

                if (pickedDate != null) {
                  String formatted =
                      "${pickedDate.month.toString().padLeft(2, '0')}/${pickedDate.year}";

                  expiryDateController.text = formatted;
                }
              },
              child: AbsorbPointer(
                child: modernField(
                  controller: expiryDateController,
                  hint: "Date d'expiration",
                  icon: Icons.calendar_month_rounded,
                ),
              ),
            ),

            const SizedBox(height: 16),
            modernField(
              controller: cardNameController,
              hint: "Nom et prénom",
              icon: Icons.badge_outlined,
            ),
////////////////////////////////////////////////////////////
            /// CVV
////////////////////////////////////////////////////////////

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: TextField(
                controller: cvvController,
                obscureText: true,
                keyboardType: TextInputType.number,
                maxLength: 3,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  counterText: "",
                  hintText: "Code CVC2 / CVV2",
                  icon: Icon(
                    Icons.lock_outline_rounded,
                    color: Color(0xFF1565C0),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),

            const Padding(
              padding: EdgeInsets.only(left: 5),
              child: Text(
                "(Situé au dos de la carte)",
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 13,
                ),
              ),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: loading ? null : apply,
                style: ElevatedButton.styleFrom(
                  elevation: 0,
                  backgroundColor: const Color(0xFF1565C0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                  ),
                ),
                child: loading
                    ? const CircularProgressIndicator(
                        color: Colors.white,
                      )
                    : const Text(
                        "Payer & Postuler",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  ////////////////////////////////////////////////////////////
  /// MODERN FIELD
  ////////////////////////////////////////////////////////////

  Widget modernField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    int maxLines = 1,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: hint,
          icon: Icon(
            icon,
            color: const Color(0xFF1565C0),
          ),
        ),
      ),
    );
  }
}
