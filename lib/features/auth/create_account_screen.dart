import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../profile/profile_screen.dart';

class CreateAccountScreen extends StatefulWidget {
  const CreateAccountScreen({super.key});

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final ImagePicker _picker = ImagePicker();

  bool agreedToRules = false;
  bool isLoading = false;

  String selectedCountry = "Sri Lanka";
  String selectedLanguage = "English";

  File? frontIdFile;
  File? backIdFile;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  //ID upload
  //bool get canSubmit =>
  //agreedToRules && frontIdFile != null && backIdFile != null;

  bool get canSubmit => agreedToRules;

  Future<void> _pickFrontId() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image == null) return;

    setState(() {
      frontIdFile = File(image.path);
    });
  }

  Future<void> _pickBackId() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image == null) return;

    setState(() {
      backIdFile = File(image.path);
    });
  }

  Future<void> _createAccount() async {
    if (!_formKey.currentState!.validate()) return;
    if (!canSubmit) return;

    setState(() {
      isLoading = true;
    });

    try {
      // 1. Create auth account
      final credential = await _auth.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      final user = credential.user;
      if (user == null) {
        throw Exception("User creation failed.");
      }

      final uid = user.uid;
      final displayName = nameController.text.trim();
      final displayId =
          "SS-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}";

      // 2. Save user profile
      await _firestore.collection('users').doc(uid).set({
        'uid': uid,
        'name': displayName,
        'displayId': displayId,
        'email': emailController.text.trim(),
        'country': selectedCountry,
        'tier': 1,
        'trustedTier': false,
        'verificationStatus': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      // 3. Save verification record
      await _firestore.collection('verifications').doc(uid).set({
        'uid': uid,
        'country': selectedCountry,
        'language': selectedLanguage,
        'frontUploaded': frontIdFile != null,
        'backUploaded': backIdFile != null,
        'frontFileName': frontIdFile?.path.split('/').last,
        'backFileName': backIdFile?.path.split('/').last,
        'status': 'pending',
        'submittedAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ProfileScreen(
            tier: 1,
            displayName: displayName,
            displayId: displayId,
          ),
        ),
      );
    } on FirebaseAuthException catch (e) {
      String message = "Account creation failed.";

      if (e.code == 'email-already-in-use') {
        message = "This email is already in use.";
      } else if (e.code == 'weak-password') {
        message = "Password is too weak.";
      } else if (e.code == 'invalid-email') {
        message = "Invalid email address.";
      }

      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final purple = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(title: const Text("Create Account")),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const SizedBox(height: 8),

                // Language + Country
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade400),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.language_outlined),
                            const SizedBox(width: 10),
                            Expanded(child: Text(selectedLanguage)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: selectedCountry,
                        decoration: const InputDecoration(labelText: "Country"),
                        items: const [
                          DropdownMenuItem(
                            value: "Sri Lanka",
                            child: Text("Sri Lanka"),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              selectedCountry = value;
                            });
                          }
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: "Name"),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Enter your name";
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: emailController,
                  decoration: const InputDecoration(labelText: "Email"),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Enter your email";
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: "Password"),
                  validator: (value) {
                    if (value == null || value.length < 6) {
                      return "Password must be at least 6 characters";
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 20),

                _UploadCard(
                  title: "Government ID - Front Side",
                  uploaded: frontIdFile != null,
                  fileName: frontIdFile?.path.split('/').last,
                  onTap: _pickFrontId,
                ),

                const SizedBox(height: 14),

                _UploadCard(
                  title: "Government ID - Back Side",
                  uploaded: backIdFile != null,
                  fileName: backIdFile?.path.split('/').last,
                  onTap: _pickBackId,
                ),

                const SizedBox(height: 20),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: purple.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Text(
                    "Your ID will be reviewed securely for verification.",
                    style: TextStyle(fontSize: 13),
                  ),
                ),

                const SizedBox(height: 20),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Checkbox(
                      value: agreedToRules,
                      onChanged: (value) {
                        setState(() {
                          agreedToRules = value ?? false;
                        });
                      },
                    ),
                    const Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(top: 12),
                        child: Text(
                          "I agree to SafeSolo rules and zero-tolerance policy.",
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                SizedBox(
                  width: 220,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: (canSubmit && !isLoading)
                        ? _createAccount
                        : null,
                    child: isLoading
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: Colors.white,
                            ),
                          )
                        : const Text("Create Account"),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _UploadCard extends StatelessWidget {
  final String title;
  final bool uploaded;
  final String? fileName;
  final VoidCallback onTap;

  const _UploadCard({
    required this.title,
    required this.uploaded,
    required this.fileName,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final purple = Theme.of(context).colorScheme.primary;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: uploaded ? purple : Colors.grey.shade400),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(
            uploaded ? Icons.check_circle : Icons.badge_outlined,
            color: uploaded ? purple : Colors.grey.shade700,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  uploaded ? (fileName ?? "Selected") : "No file selected",
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                ),
              ],
            ),
          ),
          OutlinedButton(
            onPressed: onTap,
            child: Text(uploaded ? "Change" : "Upload"),
          ),
        ],
      ),
    );
  }
}
