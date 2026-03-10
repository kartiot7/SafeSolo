import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'safety_score_service.dart';

class StructuredPostForm extends StatefulWidget {
  final String category;

  const StructuredPostForm({super.key, required this.category});

  @override
  State<StructuredPostForm> createState() => _StructuredPostFormState();
}

class _StructuredPostFormState extends State<StructuredPostForm> {
  final _formKey = GlobalKey<FormState>();

  final descriptionController = TextEditingController();
  final adviceController = TextEditingController();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final SafetyScoreService _scoreService = SafetyScoreService();

  String selectedCity = "Colombo";
  String selectedTime = "Evening";
  int riskLevel = 1;

  bool isLoading = false;

  String getCollectionName() {
    switch (widget.category) {
      case "Route":
        return "route_reports";
      case "Incident":
        return "incident_reports";
      case "Place":
        return "place_reports";
      case "Ask":
        return "ask_posts";
      default:
        return "route_reports";
    }
  }

  Future<void> submitPost() async {
    if (!_formKey.currentState!.validate()) return;

    final user = _auth.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("You must be logged in to post.")),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final collection = getCollectionName();

      await _firestore.collection(collection).add({
        "city": selectedCity,
        "time": selectedTime,
        "risk": riskLevel,
        "description": descriptionController.text.trim(),
        "advice": adviceController.text.trim(),
        "category": widget.category,
        "userId": user.uid,
        "reactionsCount": 0,
        "createdAt": FieldValue.serverTimestamp(),
      });

      if (widget.category == "Route" ||
          widget.category == "Incident" ||
          widget.category == "Place") {
        await _scoreService.updateMapSafetyScore(
          city: selectedCity,
          category: widget.category,
          risk: riskLevel,
        );
      }

      if (!mounted) return;
      Navigator.pop(context);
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
  void dispose() {
    descriptionController.dispose();
    adviceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isAskCategory = widget.category == "Ask";

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              initialValue: selectedCity,
              decoration: const InputDecoration(labelText: "City"),
              items: const [
                DropdownMenuItem(value: "Colombo", child: Text("Colombo")),
                DropdownMenuItem(value: "Kandy", child: Text("Kandy")),
                DropdownMenuItem(value: "Jaffna", child: Text("Jaffna")),
              ],
              onChanged: (value) {
                setState(() {
                  selectedCity = value!;
                });
              },
            ),

            const SizedBox(height: 16),

            DropdownButtonFormField<String>(
              initialValue: selectedTime,
              decoration: const InputDecoration(labelText: "Time"),
              items: const [
                DropdownMenuItem(value: "Morning", child: Text("Morning")),
                DropdownMenuItem(value: "Afternoon", child: Text("Afternoon")),
                DropdownMenuItem(value: "Evening", child: Text("Evening")),
                DropdownMenuItem(value: "Night", child: Text("Night")),
              ],
              onChanged: (value) {
                setState(() {
                  selectedTime = value!;
                });
              },
            ),

            const SizedBox(height: 16),

            DropdownButtonFormField<int>(
              initialValue: riskLevel,
              decoration: const InputDecoration(labelText: "Risk Level"),
              items: const [
                DropdownMenuItem(value: 1, child: Text("Low")),
                DropdownMenuItem(value: 2, child: Text("Medium")),
                DropdownMenuItem(value: 3, child: Text("High")),
              ],
              onChanged: (value) {
                setState(() {
                  riskLevel = value!;
                });
              },
            ),

            const SizedBox(height: 16),

            TextFormField(
              controller: descriptionController,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: isAskCategory ? "Question" : "Description",
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return isAskCategory
                      ? "Please enter your question"
                      : "Please enter description";
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            TextFormField(
              controller: adviceController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: isAskCategory
                    ? "Extra details (optional)"
                    : "Advice for others",
              ),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: 220,
              height: 50,
              child: ElevatedButton(
                onPressed: isLoading ? null : submitPost,
                child: isLoading
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(isAskCategory ? "Submit Question" : "Submit Post"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
