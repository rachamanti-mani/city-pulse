import 'package:flutter/material.dart';
import 'contribution_rules_screen.dart';
import 'content_quality_rules_screen.dart';
import 'moderation_workflow_screen.dart';
import 'citizen_experience_screen.dart';

class AdminSettingsScreen extends StatelessWidget {
  const AdminSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF172033),
        title: const Text(
          'Admin Settings',
          style: TextStyle(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            20,
            20,
            20,
            30,
          ),
          children: [
            // --------------------------------------------------
            // HEADER
            // --------------------------------------------------

            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF1565C0),
                    Color(0xFF1976D2),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: Colors.white24,
                    child: Icon(
                      Icons.admin_panel_settings,
                      color: Colors.white,
                      size: 29,
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Administration Settings',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Configure how citizen contributions and '
                              'administration work in City Pulse.',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            const Text(
              'Administration',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF172033),
              ),
            ),

            const SizedBox(height: 6),

            const Text(
              'Manage rules that affect the way City Pulse '
                  'content is submitted and handled.',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
                height: 1.4,
              ),
            ),

            const SizedBox(height: 16),

            // --------------------------------------------------
            // CONTRIBUTION RULES
            // --------------------------------------------------

            _SettingsCard(
              icon: Icons.edit_note,
              iconColor: const Color(0xFF1565C0),
              title: 'Contribution Rules',
              description:
              'Control how citizens can submit and manage '
                  'News, Events and Complaints.',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ContributionRulesScreen(),
                  ),
                );
              },
            ),

            const SizedBox(height: 12),

            // --------------------------------------------------
            // CONTENT QUALITY
            // --------------------------------------------------

            _SettingsCard(
              icon: Icons.verified_outlined,
              iconColor: const Color(0xFF2E7D32),
              title: 'Content Quality Rules',
              description:
              'Configure the information required for '
                  'high-quality citizen submissions.',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                    const ContentQualityRulesScreen(),
                  ),
                );
              },
            ),

            const SizedBox(height: 12),

            // --------------------------------------------------
            // MODERATION WORKFLOW
            // --------------------------------------------------

            _SettingsCard(
              icon: Icons.rule,
              iconColor: const Color(0xFFEF6C00),
              title: 'Moderation Workflow',
              description:
              'Configure how approval, rejection and '
                  'contributor communication should work.',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        const ModerationWorkflowScreen(),
                  ),
                );
              },
            ),

            const SizedBox(height: 12),

            // --------------------------------------------------
            // CITIZEN EXPERIENCE
            // --------------------------------------------------

            _SettingsCard(
              icon: Icons.people_outline,
              iconColor: const Color(0xFF7B1FA2),
              title: 'Citizen Experience',
              description:
              'Control how citizens see and manage their '
                  'contribution status and feedback.',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                    const CitizenExperienceScreen(),
                  ),
                );
              },
            ),

            const SizedBox(height: 28),

            // --------------------------------------------------
            // INFORMATION CARD
            // --------------------------------------------------

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: const Color(0xFFE4E8EF),
                ),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline,
                    color: Color(0xFF1565C0),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'These settings are designed to improve '
                          'the quality of citizen contributions and '
                          'make administration easier.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF5F6B7A),
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// SETTINGS CARD
// ============================================================

class _SettingsCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String description;
  final VoidCallback onTap;

  const _SettingsCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.description,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(17),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 26,
                ),
              ),

              const SizedBox(width: 15),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF172033),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      description,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF687385),
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              const Icon(
                Icons.chevron_right,
                color: Color(0xFF9AA4B2),
              ),
            ],
          ),
        ),
      ),
    );
  }
  // ============================================================
// CITIZEN EXPERIENCE
// ============================================================


}