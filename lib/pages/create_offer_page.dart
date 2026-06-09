import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';

class CreateOfferPage extends StatefulWidget {
  const CreateOfferPage({super.key});

  @override
  State<CreateOfferPage> createState() => _CreateOfferPageState();
}

class _CreateOfferPageState extends State<CreateOfferPage> {
  ////////////////////////////////////////////////////////////
  /// CONTROLLERS
  ////////////////////////////////////////////////////////////

  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final locationController = TextEditingController();
  final priceController = TextEditingController();
  final timeController = TextEditingController();

  ////////////////////////////////////////////////////////////
  /// URGENT PAYMENT CONTROLLERS
  ////////////////////////////////////////////////////////////

  final urgentCardController = TextEditingController();
  final urgentNameController = TextEditingController();
  final urgentCvvController = TextEditingController();

  ////////////////////////////////////////////////////////////
  /// FILTERS
  ////////////////////////////////////////////////////////////

  String selectedSex = "Homme";
  String selectedJobType = "Livraison";
  String selectedMissionTime = "4h";

  ////////////////////////////////////////////////////////////
  /// URGENT OFFER
  ////////////////////////////////////////////////////////////

  bool isUrgent = false;

  int maxApplicants = 5;

  String selectedMonth = "01";
  String selectedYear = "2026";

  ////////////////////////////////////////////////////////////
  /// LOADING
  ////////////////////////////////////////////////////////////

  bool isLoading = false;

  ////////////////////////////////////////////////////////////
  /// PUBLISH OFFER
  ////////////////////////////////////////////////////////////

  Future<void> publishOffer() async {
    if (titleController.text.trim().isEmpty ||
        descriptionController.text.trim().isEmpty ||
        locationController.text.trim().isEmpty ||
        priceController.text.trim().isEmpty ||
        timeController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.red,
          content: Text("Veuillez remplir tous les champs"),
        ),
      );

      return;
    }

    //////////////////////////////////////////////////////////
    /// URGENT VALIDATION
    //////////////////////////////////////////////////////////

    if (isUrgent) {
      if (urgentCardController.text.isEmpty ||
          urgentNameController.text.isEmpty ||
          urgentCvvController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Colors.red,
            content: Text(
              "Veuillez remplir les informations de paiement",
            ),
          ),
        );

        return;
      }
    }

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    setState(() {
      isLoading = true;
    });

    try {
      ////////////////////////////////////////////////////////
      /// SAVE OFFER
      ////////////////////////////////////////////////////////

      await FirebaseFirestore.instance.collection('offers').add({
        //////////////////////////////////////////////////////
        /// OFFER DATA
        //////////////////////////////////////////////////////

        'title': titleController.text.trim(),
        'description': descriptionController.text.trim(),
        'location': locationController.text.trim(),
        'price': priceController.text.trim(),
        'time': timeController.text.trim(),

        //////////////////////////////////////////////////////
        /// FILTERS
        //////////////////////////////////////////////////////

        'sex': selectedSex,
        'jobType': selectedJobType,
        'missionTime': selectedMissionTime,

        //////////////////////////////////////////////////////
        /// URGENT OFFER
        //////////////////////////////////////////////////////

        'isUrgent': isUrgent,
        'urgentPaid': isUrgent,
        'maxApplicants': isUrgent ? maxApplicants : 999,
        'currentApplicants': 0,
        'urgentCreatedAt': Timestamp.now(),

        //////////////////////////////////////////////////////
        /// USER
        //////////////////////////////////////////////////////

        'userId': user.uid,

        //////////////////////////////////////////////////////
        /// DATE
        //////////////////////////////////////////////////////

        'createdAt': FieldValue.serverTimestamp(),
      });

      ////////////////////////////////////////////////////////
      /// CLEAR
      ////////////////////////////////////////////////////////

      titleController.clear();
      descriptionController.clear();
      locationController.clear();
      priceController.clear();
      timeController.clear();

      ////////////////////////////////////////////////////////
      /// SUCCESS
      ////////////////////////////////////////////////////////

      if (!mounted) return;

      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 85,
                height: 85,
                decoration: BoxDecoration(
                  color: Colors.green.shade100,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: Colors.green,
                  size: 50,
                ),
              ),
              const SizedBox(height: 22),
              Text(
                isUrgent ? "Offre urgente publiée" : "Offre publiée",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 24,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                isUrgent
                    ? "Votre offre urgente est maintenant visible en haut de la page des étudiants."
                    : "Votre offre a été publiée avec succès.",
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.grey,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 25),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1565C0),
                  minimumSize: const Size(
                    double.infinity,
                    55,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: const Text(
                  "Terminer",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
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
          backgroundColor: Colors.red,
          content: Text("Erreur : $e"),
        ),
      );
    }

    setState(() {
      isLoading = false;
    });
  }

  ////////////////////////////////////////////////////////////
  /// DISPOSE
  ////////////////////////////////////////////////////////////

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    locationController.dispose();
    priceController.dispose();
    timeController.dispose();

    urgentCardController.dispose();
    urgentNameController.dispose();
    urgentCvvController.dispose();

    super.dispose();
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
        centerTitle: true,
        title: const Text(
          "Créer une Offre",
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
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
            /// TOP CARD
            //////////////////////////////////////////////////

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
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
                  Icon(
                    Icons.work_outline_rounded,
                    color: Colors.white,
                    size: 40,
                  ),
                  SizedBox(height: 15),
                  Text(
                    "Publier un Mini Job 🚀",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    "Créez une offre professionnelle et trouvez rapidement des étudiants.",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            //////////////////////////////////////////////////
            /// URGENT OFFER CARD
            //////////////////////////////////////////////////

            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: Colors.red.shade200,
                ),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 65,
                        height: 65,
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Icon(
                          Icons.local_fire_department_rounded,
                          color: Colors.white,
                          size: 34,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              "Offre Urgente",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 22,
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              "Visible en haut de la page des étudiants",
                              style: TextStyle(
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: isUrgent,
                        activeColor: Colors.red,
                        onChanged: (value) {
                          setState(() {
                            isUrgent = value;
                          });
                        },
                      ),
                    ],
                  ),
                  if (isUrgent) ...[
                    const SizedBox(height: 20),

                    //////////////////////////////////////////////////
                    /// PRICE
                    //////////////////////////////////////////////////

                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Row(
                        children: const [
                          Icon(
                            Icons.payments_rounded,
                            color: Colors.red,
                          ),
                          SizedBox(width: 12),
                          Text(
                            "Montant à payer : 500 DA",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    modernInput(
                      controller: urgentCardController,
                      hint: "Numéro de carte",
                      icon: Icons.credit_card_rounded,
                      keyboardType: TextInputType.number,
                    ),

                    //////////////////////////////////////////////////
                    /// DATE
                    //////////////////////////////////////////////////

                    Row(
                      children: [
                        Expanded(
                          child: modernSimpleDropdown(
                            value: selectedMonth,
                            items: const [
                              "01",
                              "02",
                              "03",
                              "04",
                              "05",
                              "06",
                              "07",
                              "08",
                              "09",
                              "10",
                              "11",
                              "12",
                            ],
                            onChanged: (value) {
                              setState(() {
                                selectedMonth = value!;
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: modernSimpleDropdown(
                            value: selectedYear,
                            items: const [
                              "2026",
                              "2027",
                              "2028",
                              "2029",
                              "2030",
                            ],
                            onChanged: (value) {
                              setState(() {
                                selectedYear = value!;
                              });
                            },
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    modernInput(
                      controller: urgentNameController,
                      hint: "Nom et prénom",
                      icon: Icons.person_outline_rounded,
                    ),

                    modernInput(
                      controller: urgentCvvController,
                      hint: "CVV",
                      icon: Icons.lock_outline_rounded,
                      keyboardType: TextInputType.number,
                      obscureText: true,
                      maxLength: 3,
                    ),

                    const SizedBox(height: 12),

                    //////////////////////////////////////////////////
                    /// MAX APPLICANTS
                    //////////////////////////////////////////////////

                    modernInput(
                      controller: TextEditingController(
                        text: maxApplicants.toString(),
                      ),
                      hint: "Nombre maximum",
                      icon: Icons.groups_rounded,
                      keyboardType: TextInputType.number,
                      onChanged: (value) {
                        maxApplicants = int.tryParse(value) ?? 5;
                      },
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 28),

            //////////////////////////////////////////////////
            /// SECTION TITLE
            //////////////////////////////////////////////////

            const Text(
              "Informations de l'offre",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 18),

            //////////////////////////////////////////////////
            /// INPUTS
            //////////////////////////////////////////////////

            modernInput(
              controller: titleController,
              hint: "Titre de l'offre",
              icon: Icons.badge_outlined,
            ),

            modernInput(
              controller: descriptionController,
              hint: "Description détaillée",
              icon: Icons.description_outlined,
              maxLines: 4,
            ),

            modernInput(
              controller: locationController,
              hint: "Localisation",
              icon: Icons.location_on_outlined,
            ),

            modernInput(
              controller: priceController,
              hint: "Salaire (DA)",
              icon: Icons.payments_outlined,
              keyboardType: TextInputType.number,
            ),

            modernInput(
              controller: timeController,
              hint: "Horaire (09h - 15h)",
              icon: Icons.access_time_rounded,
            ),

            const SizedBox(height: 10),

            //////////////////////////////////////////////////
            /// FILTERS TITLE
            //////////////////////////////////////////////////

            const Text(
              "Filtres de recrutement",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),

            const SizedBox(height: 18),

            modernDropdown(
              title: "Sexe recherché",
              icon: Icons.person_outline_rounded,
              value: selectedSex,
              items: const [
                "Homme",
                "Femme",
              ],
              onChanged: (value) {
                setState(() {
                  selectedSex = value!;
                });
              },
            ),

            modernDropdown(
              title: "Type de mission",
              icon: Icons.work_outline_rounded,
              value: selectedJobType,
              items: const [
                "Livraison",
                "Serveur",
                "Nettoyage",
                "Vente",
              ],
              onChanged: (value) {
                setState(() {
                  selectedJobType = value!;
                });
              },
            ),

            modernDropdown(
              title: "Durée de mission",
              icon: Icons.schedule_rounded,
              value: selectedMissionTime,
              items: const [
                "4h",
                "6h",
                "8h",
                "10h",
              ],
              onChanged: (value) {
                setState(() {
                  selectedMissionTime = value!;
                });
              },
            ),

            const SizedBox(height: 30),

            //////////////////////////////////////////////////
            /// BUTTON
            //////////////////////////////////////////////////

            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: isLoading ? null : publishOffer,
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      isUrgent ? Colors.red : const Color(0xFF1565C0),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                  ),
                ),
                child: isLoading
                    ? const CircularProgressIndicator(
                        color: Colors.white,
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            isUrgent
                                ? Icons.local_fire_department
                                : Icons.publish_rounded,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            isUrgent
                                ? "Payer & Publier Offre Urgente"
                                : "Publier l'offre",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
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
    );
  }

  ////////////////////////////////////////////////////////////
  /// MODERN INPUT
  ////////////////////////////////////////////////////////////

  Widget modernInput({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    int? maxLength,
    Function(String)? onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
            ),
          ],
        ),
        child: TextField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          obscureText: obscureText,
          maxLength: maxLength,
          onChanged: onChanged,
          inputFormatters: maxLength != null
              ? [
                  LengthLimitingTextInputFormatter(
                    maxLength,
                  ),
                ]
              : [],
          decoration: InputDecoration(
            counterText: "",
            prefixIcon: Icon(
              icon,
              color: const Color(0xFF1565C0),
            ),
            hintText: hint,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 18,
            ),
          ),
        ),
      ),
    );
  }

  ////////////////////////////////////////////////////////////
  /// MODERN DROPDOWN
  ////////////////////////////////////////////////////////////

  Widget modernDropdown({
    required String title,
    required IconData icon,
    required String value,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.symmetric(
        horizontal: 18,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
          ),
        ],
      ),
      child: DropdownButton<String>(
        value: value,
        isExpanded: true,
        underline: const SizedBox(),
        icon: const Icon(
          Icons.keyboard_arrow_down_rounded,
        ),
        items: items.map((item) {
          return DropdownMenuItem(
            value: item,
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: const Color(0xFF1565C0),
                ),
                const SizedBox(width: 12),
                Text(item),
              ],
            ),
          );
        }).toList(),
        onChanged: onChanged,
        hint: Text(title),
      ),
    );
  }

  ////////////////////////////////////////////////////////////
  /// SIMPLE DROPDOWN
  ////////////////////////////////////////////////////////////

  Widget modernSimpleDropdown({
    required String value,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 18,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: DropdownButton<String>(
        value: value,
        isExpanded: true,
        underline: const SizedBox(),
        items: items.map((item) {
          return DropdownMenuItem(
            value: item,
            child: Text(item),
          );
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }
}
