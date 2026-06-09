import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'success_page.dart';

class RegisterPage extends StatefulWidget {
  final String role;

  const RegisterPage({
    super.key,
    required this.role,
  });

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  ////////////////////////////////////////////////////////////
  /// CONTROLLERS
  ////////////////////////////////////////////////////////////

  final nameController = TextEditingController();
  final addressController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();

  ////////////////////////////////////////////////////////////
  /// SEX
  ////////////////////////////////////////////////////////////

  String selectedSex = "Homme";

  bool isLoading = false;
  bool obscurePassword = true;

  ////////////////////////////////////////////////////////////
  /// REGISTER
  ////////////////////////////////////////////////////////////

  Future<void> registerUser() async {
    if (emailController.text.isEmpty ||
        passwordController.text.isEmpty ||
        nameController.text.isEmpty ||
        phoneController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Veuillez remplir tous les champs"),
        ),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      ////////////////////////////////////////////////////////
      /// CREATE ACCOUNT
      ////////////////////////////////////////////////////////

      UserCredential userCredential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      String uid = userCredential.user!.uid;

      ////////////////////////////////////////////////////////
      /// SAVE USER
      ////////////////////////////////////////////////////////

      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'name': nameController.text.trim(),
        'address': addressController.text.trim(),
        'email': emailController.text.trim(),
        'phone': phoneController.text.trim(),
        'sex': selectedSex,
        'role': widget.role,
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      setState(() => isLoading = false);

      ////////////////////////////////////////////////////////
      /// SUCCESS PAGE
      ////////////////////////////////////////////////////////

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => const SuccessPage(),
        ),
        (route) => false,
      );
    } on FirebaseAuthException catch (e) {
      String message = "Erreur";

      if (e.code == 'email-already-in-use') {
        message = "Cet email est déjà utilisé";
      } else if (e.code == 'weak-password') {
        message = "Mot de passe trop faible";
      } else if (e.code == 'invalid-email') {
        message = "Email invalide";
      } else if (e.code == 'network-request-failed') {
        message = "Problème de connexion internet";
      }

      setState(() => isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } catch (e) {
      setState(() => isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur: $e")),
      );
    }
  }

  ////////////////////////////////////////////////////////////
  /// MODERN INPUT
  ////////////////////////////////////////////////////////////

  Widget modernInput({
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    bool obscure = false,
    TextInputType type = TextInputType.text,
    Widget? suffixIcon,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        keyboardType: type,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          prefixIcon: Icon(
            icon,
            color: const Color(0xFF0D47A1),
          ),
          suffixIcon: suffixIcon,
          hintText: hint,
          hintStyle: TextStyle(
            color: Colors.grey.shade500,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 18,
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    addressController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool isBusiness = widget.role == "Commerçant";

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),

      //////////////////////////////////////////////////////////
      /// BODY
      //////////////////////////////////////////////////////////

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ////////////////////////////////////////////////////
              /// BACK BUTTON
              ////////////////////////////////////////////////////

              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: const Icon(
                    Icons.arrow_back_ios_new,
                    color: Color(0xFF0D47A1),
                  ),
                ),
              ),

              const SizedBox(height: 25),

              ////////////////////////////////////////////////////
              /// TOP ICON
              ////////////////////////////////////////////////////

              Center(
                child: Container(
                  width: 95,
                  height: 95,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF1565C0),
                        Color(0xFF0D47A1),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withOpacity(0.3),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Icon(
                    isBusiness
                        ? Icons.storefront_rounded
                        : Icons.school_rounded,
                    size: 45,
                    color: Colors.white,
                  ),
                ),
              ),

              const SizedBox(height: 30),

              ////////////////////////////////////////////////////
              /// TITLE
              ////////////////////////////////////////////////////

              Text(
                "Créer un compte",
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade900,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                isBusiness ? "Inscription commerçant" : "Inscription étudiant",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade600,
                ),
              ),

              const SizedBox(height: 35),

              ////////////////////////////////////////////////////
              /// NAME
              ////////////////////////////////////////////////////

              modernInput(
                hint: "Nom et prénom",
                icon: Icons.person_outline_rounded,
                controller: nameController,
              ),

              ////////////////////////////////////////////////////
              /// ADDRESS
              ////////////////////////////////////////////////////

              modernInput(
                hint: "Adresse",
                icon: Icons.location_on_outlined,
                controller: addressController,
              ),

              ////////////////////////////////////////////////////
              /// EMAIL
              ////////////////////////////////////////////////////

              modernInput(
                hint: "Adresse email",
                icon: Icons.email_outlined,
                controller: emailController,
                type: TextInputType.emailAddress,
              ),

              ////////////////////////////////////////////////////
              /// PHONE
              ////////////////////////////////////////////////////

              modernInput(
                hint: "Téléphone",
                icon: Icons.phone_outlined,
                controller: phoneController,
                type: TextInputType.phone,
              ),

              ////////////////////////////////////////////////////
              /// SEX
              ////////////////////////////////////////////////////

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                ),
                margin: const EdgeInsets.only(bottom: 18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: selectedSex,
                    isExpanded: true,
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: "Homme",
                        child: Text("Homme"),
                      ),
                      DropdownMenuItem(
                        value: "Femme",
                        child: Text("Femme"),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() {
                        selectedSex = value!;
                      });
                    },
                  ),
                ),
              ),

              ////////////////////////////////////////////////////
              /// PASSWORD
              ////////////////////////////////////////////////////

              modernInput(
                hint: "Mot de passe",
                icon: Icons.lock_outline_rounded,
                controller: passwordController,
                obscure: obscurePassword,
                suffixIcon: IconButton(
                  onPressed: () {
                    setState(() {
                      obscurePassword = !obscurePassword;
                    });
                  },
                  icon: Icon(
                    obscurePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: Colors.grey,
                  ),
                ),
              ),

              const SizedBox(height: 25),

              ////////////////////////////////////////////////////
              /// REGISTER BUTTON
              ////////////////////////////////////////////////////

              SizedBox(
                width: double.infinity,
                height: 58,
                child: ElevatedButton(
                  onPressed: isLoading ? null : registerUser,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0D47A1),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: isLoading
                      ? const CircularProgressIndicator(
                          color: Colors.white,
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.person_add_alt_1_rounded,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              "Créer un compte",
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                ),
              ),

              const SizedBox(height: 25),

              ////////////////////////////////////////////////////
              /// FOOTER
              ////////////////////////////////////////////////////

              Center(
                child: Text(
                  "Mini Jobs • Modern UI",
                  style: TextStyle(
                    color: Colors.grey.shade500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
