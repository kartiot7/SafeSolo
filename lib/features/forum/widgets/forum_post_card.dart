import 'package:flutter/material.dart';

class ForumPostCard extends StatelessWidget {
  final String location;
  final String title;
  final String description;
  final String time;
  final String badgeText;
  final Color badgeColor;

  final int reactionsCount;
  final int repliesCount;

  final VoidCallback? onReactTap;
  final VoidCallback? onReplyTap;
  final VoidCallback? onReportTap;

  const ForumPostCard({
    super.key,
    required this.location,
    required this.title,
    required this.description,
    required this.time,
    required this.badgeText,
    required this.badgeColor,
    this.reactionsCount = 0,
    this.repliesCount = 0,
    this.onReactTap,
    this.onReplyTap,
    this.onReportTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    location,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: badgeColor,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    badgeText,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(description, style: TextStyle(color: Colors.grey.shade700)),
            const SizedBox(height: 10),
            Text(
              time,
              style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _ActionItem(
                  icon: Icons.thumb_up_alt_outlined,
                  label: "React ($reactionsCount)",
                  onTap: onReactTap,
                ),
                _ActionItem(
                  icon: Icons.reply_outlined,
                  label: "Reply ($repliesCount)",
                  onTap: onReplyTap,
                ),
                _ActionItem(
                  icon: Icons.flag_outlined,
                  label: "Report",
                  onTap: onReportTap,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const _ActionItem({required this.icon, required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Row(
          children: [
            Icon(icon, size: 18),
            const SizedBox(width: 4),
            Text(label, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
