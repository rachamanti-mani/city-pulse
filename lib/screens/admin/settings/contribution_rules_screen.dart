import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ContributionRulesScreen extends StatefulWidget {
  const ContributionRulesScreen({super.key});

  @override
  State<ContributionRulesScreen> createState() =>
      _ContributionRulesScreenState();
}

class _ContributionRulesScreenState
    extends State<ContributionRulesScreen> {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  bool _allowNewsSubmissions = true;
  bool _allowEventSubmissions = true;
  bool _requireAdminApproval = true;
  bool _allowEditingAfterSubmission = false;
  bool _allowDeletePendingSubmissions = false;

  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  // ============================================================
  // LOAD SETTINGS
  // ============================================================

  Future<void> _loadSettings() async {
    try {
      final doc = await _firestore
          .collection('settings')
          .doc('admin')
          .get();

      if (doc.exists && doc.data() != null) {
        final data = doc.data()!;

        setState(() {
          _allowNewsSubmissions =
              data['allowNewsSubmissions'] ?? true;

          _allowEventSubmissions =
              data['allowEventSubmissions'] ?? true;

          _requireAdminApproval =
              data['requireAdminApproval'] ?? true;

          _allowEditingAfterSubmission =
              data['allowEditingAfterSubmission'] ?? false;

          _allowDeletePendingSubmissions =
              data['allowDeletePendingSubmissions'] ?? false;

          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint(
        'Contribution Rules load error: $e',
      );

      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      _showMessage(
        'Unable to load settings.',
        isError: true,
      );
    }
  }

  // ============================================================
  // SAVE SETTINGS
  // ============================================================

  Future<void> _saveSettings() async {
    setState(() {
      _isSaving = true;
    });

    try {
      await _firestore
          .collection('settings')
          .doc('admin')
          .set(
        {
          'allowNewsSubmissions':
          _allowNewsSubmissions,

          'allowEventSubmissions':
          _allowEventSubmissions,

          'requireAdminApproval':
          _requireAdminApproval,

          'allowEditingAfterSubmission':
          _allowEditingAfterSubmission,

          'allowDeletePendingSubmissions':
          _allowDeletePendingSubmissions,

          'updatedAt':
          FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );

      if (!mounted) return;

      _showMessage(
        'Contribution rules saved successfully.',
      );
    } catch (e) {
      debugPrint(
        'Contribution Rules save error: $e',
      );

      if (!mounted) return;

      _showMessage(
        'Unable to save settings.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  // ============================================================
  // MESSAGE
  // ============================================================

  void _showMessage(
      String message, {
        bool isError = false,
      }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  // ============================================================
  // CONFIRM LEAVE WITHOUT SAVING
  // ============================================================

  Future<bool> _handleBack() async {
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {},
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F7FB),
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF172033),
          title: const Text(
            'Contribution Rules',
            style: TextStyle(
              fontWeight: FontWeight.w700,
            ),
          ),
          actions: [
            if (!_isLoading)
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: _isSaving
                    ? const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12,
                    ),
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    ),
                  ),
                )
                    : IconButton(
                  tooltip: 'Save',
                  onPressed: _saveSettings,
                  icon: const Icon(
                    Icons.save_outlined,
                  ),
                ),
              ),
          ],
        ),
        body: _isLoading
            ? const Center(
          child: CircularProgressIndicator(),
        )
            : ListView(
          padding: const EdgeInsets.fromLTRB(
            20,
            20,
            20,
            30,
          ),
          children: [
            // ------------------------------------------------
            // HEADER
            // ------------------------------------------------

            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius:
                BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFFE4E8EF),
                ),
              ),
              child: const Row(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 25,
                    backgroundColor:
                    Color(0xFFE8F1FC),
                    child: Icon(
                      Icons.edit_note,
                      color: Color(0xFF1565C0),
                      size: 28,
                    ),
                  ),
                  SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Contribution Rules',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight:
                            FontWeight.w700,
                            color:
                            Color(0xFF172033),
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Control how citizens submit and '
                              'manage content in City Pulse.',
                          style: TextStyle(
                            fontSize: 14,
                            color:
                            Color(0xFF687385),
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ------------------------------------------------
            // CONTENT SUBMISSIONS
            // ------------------------------------------------

            const _SectionTitle(
              title: 'Content Submissions',
              subtitle:
              'Control which contribution types '
                  'citizens can submit.',
            ),

            const SizedBox(height: 10),

            _SettingSwitch(
              icon: Icons.article_outlined,
              iconColor: const Color(0xFF1565C0),
              title: 'Allow News Submissions',
              description:
              'Citizens can submit news to City Pulse.',
              value: _allowNewsSubmissions,
              onChanged: (value) {
                setState(() {
                  _allowNewsSubmissions = value;
                });
              },
            ),

            const SizedBox(height: 10),

            _SettingSwitch(
              icon: Icons.event_outlined,
              iconColor: const Color(0xFF7B1FA2),
              title: 'Allow Event Submissions',
              description:
              'Citizens can submit events to City Pulse.',
              value: _allowEventSubmissions,
              onChanged: (value) {
                setState(() {
                  _allowEventSubmissions = value;
                });
              },
            ),

            const SizedBox(height: 24),

            // ------------------------------------------------
            // MODERATION
            // ------------------------------------------------

            const _SectionTitle(
              title: 'Approval',
              subtitle:
              'Control how citizen submissions '
                  'become publicly visible.',
            ),

            const SizedBox(height: 10),

            _SettingSwitch(
              icon: Icons.verified_outlined,
              iconColor: const Color(0xFF2E7D32),
              title: 'Require Admin Approval',
              description:
              'New submissions remain pending until '
                  'an admin approves them.',
              value: _requireAdminApproval,
              onChanged: (value) {
                setState(() {
                  _requireAdminApproval = value;
                });
              },
            ),

            const SizedBox(height: 24),

            // ------------------------------------------------
            // EDITING
            // ------------------------------------------------

            const _SectionTitle(
              title: 'Editing',
              subtitle:
              'Control what citizens can do after '
                  'submitting content.',
            ),

            const SizedBox(height: 10),

            _SettingSwitch(
              icon: Icons.edit_outlined,
              iconColor: const Color(0xFFEF6C00),
              title:
              'Allow Editing After Submission',
              description:
              'Citizens can edit their submission '
                  'after it has been submitted.',
              value:
              _allowEditingAfterSubmission,
              onChanged: (value) {
                setState(() {
                  _allowEditingAfterSubmission =
                      value;
                });
              },
            ),

            const SizedBox(height: 24),

            // ------------------------------------------------
            // DELETION
            // ------------------------------------------------

            const _SectionTitle(
              title: 'Deletion',
              subtitle:
              'Control whether citizens can remove '
                  'their pending contributions.',
            ),

            const SizedBox(height: 10),

            _SettingSwitch(
              icon: Icons.delete_outline,
              iconColor: const Color(0xFFD32F2F),
              title:
              'Allow Delete Pending Submissions',
              description:
              'Citizens can delete their own '
                  'submissions while they are pending.',
              value:
              _allowDeletePendingSubmissions,
              onChanged: (value) {
                setState(() {
                  _allowDeletePendingSubmissions =
                      value;
                });
              },
            ),

            const SizedBox(height: 30),

            // ------------------------------------------------
            // SAVE BUTTON
            // ------------------------------------------------

            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed:
                _isSaving ? null : _saveSettings,
                icon: _isSaving
                    ? const SizedBox(
                  width: 19,
                  height: 19,
                  child:
                  CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )
                    : const Icon(
                  Icons.save_outlined,
                ),
                label: Text(
                  _isSaving
                      ? 'Saving...'
                      : 'Save Contribution Rules',
                ),
                style:
                ElevatedButton.styleFrom(
                  backgroundColor:
                  const Color(0xFF1565C0),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape:
                  RoundedRectangleBorder(
                    borderRadius:
                    BorderRadius.circular(15),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// SECTION TITLE
// ============================================================

class _SectionTitle extends StatelessWidget {
  final String title;
  final String subtitle;

  const _SectionTitle({
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: Color(0xFF172033),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 13,
            color: Color(0xFF687385),
            height: 1.35,
          ),
        ),
      ],
    );
  }
}

// ============================================================
// SETTING SWITCH
// ============================================================

class _SettingSwitch extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String description;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingSwitch({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.description,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE4E8EF),
        ),
      ),
      child: Row(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.10),
              borderRadius:
              BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              color: iconColor,
              size: 24,
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF172033),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFF687385),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          Switch.adaptive(
            value: value,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}