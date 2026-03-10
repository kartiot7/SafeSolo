import 'package:flutter/material.dart';

class GuestFAQScreen extends StatelessWidget {
  const GuestFAQScreen({super.key});

  final List<Map<String, String>> faqs = const [
    {
      'question': 'Is SafeSolo a social app?',
      'answer':
          'No. SafeSolo is designed for women’s safety while traveling solo. It is not for dating or social networking.',
    },
    {
      'question': 'Can I use SOS as a guest?',
      'answer':
          'No. To send live SOS alerts, you must verify your account (Tier 1+). Guests can only read safety guidelines.',
    },
    {
      'question': 'How is my location protected?',
      'answer':
          'Only verified users in Tier 2 can share their live location with trusted contacts. Guests cannot access or share location.',
    },
    {
      'question': 'What kind of information can I access?',
      'answer':
          'You can explore FAQ, safety tips, and demo screenshots. Sensitive travel data and forum posts are restricted to verified users.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('FAQ / Safety Guidelines'),
        backgroundColor: theme.primaryColor,
        centerTitle: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: faqs.length,
        itemBuilder: (context, index) {
          final faq = faqs[index];
          return Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            margin: const EdgeInsets.only(bottom: 12),
            child: ExpansionTile(
              title: Text(
                faq['question']!,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(faq['answer']!),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
