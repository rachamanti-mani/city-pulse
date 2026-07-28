import 'package:flutter/material.dart';

class QuickActions extends StatelessWidget {
  final String? phoneNumber;
  final String? website;

  final VoidCallback? onCall;
  final VoidCallback? onNavigate;
  final VoidCallback? onWebsite;
  final VoidCallback? onShare;

  const QuickActions({
    super.key,
    this.phoneNumber,
    this.website,
    this.onCall,
    this.onNavigate,
    this.onWebsite,
    this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    final actions = <Widget>[];

    if (phoneNumber != null && phoneNumber!.isNotEmpty) {
      actions.add(
        _ActionCard(
          icon: Icons.call,
          title: "Call",
          color: Colors.green,
          onTap: onCall,
        ),
      );
    }

    actions.add(
      _ActionCard(
        icon: Icons.navigation,
        title: "Navigate",
        color: Colors.blue,
        onTap: onNavigate,
      ),
    );

    if (website != null && website!.isNotEmpty) {
      actions.add(
        _ActionCard(
          icon: Icons.language,
          title: "Website",
          color: Colors.orange,
          onTap: onWebsite,
        ),
      );
    }

    actions.add(
      _ActionCard(
        icon: Icons.share,
        title: "Share",
        color: Colors.purple,
        onTap: onShare,
      ),
    );

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: actions.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 2.2,
      ),
      itemBuilder: (context, index) => actions[index],
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback? onTap;

  const _ActionCard({
    required this.icon,
    required this.title,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: color,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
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