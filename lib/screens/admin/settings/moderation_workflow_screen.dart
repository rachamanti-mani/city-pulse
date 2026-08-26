import 'package:flutter/material.dart';
import '../../../services/admin_settings_service.dart';

class ModerationWorkflowScreen extends StatefulWidget {
  const ModerationWorkflowScreen({super.key});

  @override
  State<ModerationWorkflowScreen> createState() =>
      _ModerationWorkflowScreenState();
}

class _ModerationWorkflowScreenState
    extends State<ModerationWorkflowScreen> {
  @override
  void initState() {
    super.initState();
    _loadSettings();
  }
  bool _requireRejectionReason = true;
  bool _notifyOnApproval = true;
  bool _notifyOnRejection = true;

  bool _isSaving = false;
  bool _isLoading = true;

  Future<void> _loadSettings() async {
    try {
      final service = AdminSettingsService.instance;

      final rejectionReason =
      await service.getRequireRejectionReason();

      final notifyApproval =
      await service.getNotifyOnApproval();

      final notifyRejection =
      await service.getNotifyOnRejection();

      if (!mounted) return;

      setState(() {
        _requireRejectionReason = rejectionReason;
        _notifyOnApproval = notifyApproval;
        _notifyOnRejection = notifyRejection;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Failed to load moderation settings: $e',
          ),
        ),
      );
    }
  }

  Future<void> _saveSettings() async {
    setState(() {
      _isSaving = true;
      _isLoading = false;
    });

    try {
      await AdminSettingsService.instance
          .saveModerationWorkflowSettings(

        requireRejectionReason:
        _requireRejectionReason,
        notifyOnApproval:
        _notifyOnApproval,
        notifyOnRejection:
        _notifyOnRejection,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Moderation workflow saved successfully.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Failed to save settings: $e',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF172033),
        title: const Text(
          'Moderation Workflow',
          style: TextStyle(
            fontWeight: FontWeight.w700,
          ),
        ),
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

          // ==================================================
          // HEADER
          // ==================================================

          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFFEF6C00),
                  Color(0xFFF57C00),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius:
              BorderRadius.circular(22),
            ),
            child: const Row(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [

                CircleAvatar(
                  radius: 26,
                  backgroundColor:
                  Colors.white24,
                  child: Icon(
                    Icons.rule,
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
                        'Moderation Workflow',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight:
                          FontWeight.w700,
                        ),
                      ),

                      SizedBox(height: 6),

                      Text(
                        'Configure how submitted content '
                            'is reviewed, rejected and '
                            'communicated.',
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

          // ==================================================
          // REVIEW
          // ==================================================

          const SizedBox(height: 24),

          // ==================================================
          // REJECTION
          // ==================================================

          const _SectionTitle(
            title: 'Rejection',
            subtitle:
            'Control how rejected contributions '
                'are explained to citizens.',
          ),

          const SizedBox(height: 10),

          _SettingSwitch(
            icon: Icons.feedback_outlined,
            iconColor:
            const Color(0xFFD32F2F),
            title:
            'Require Rejection Reason',
            description:
            'Admins must provide a reason '
                'when rejecting a submission.',
            value:
            _requireRejectionReason,
            onChanged: (value) {
              setState(() {
                _requireRejectionReason =
                    value;
                _isLoading = false;
              });
            },
          ),

          const SizedBox(height: 24),

          // ==================================================
          // NOTIFICATIONS
          // ==================================================

          const _SectionTitle(
            title: 'Notifications',
            subtitle:
            'Control whether citizens are '
                'notified about moderation decisions.',
          ),

          const SizedBox(height: 10),

          _SettingSwitch(
            icon:
            Icons.check_circle_outline,
            iconColor:
            const Color(0xFF2E7D32),
            title:
            'Notify on Approval',
            description:
            'Notify citizens when their '
                'submission is approved.',
            value:
            _notifyOnApproval,
            onChanged: (value) {
              setState(() {
                _notifyOnApproval = value;
                _isLoading = false;
              });
            },
          ),

          const SizedBox(height: 10),

          _SettingSwitch(
            icon:
            Icons.cancel_outlined,
            iconColor:
            const Color(0xFFE65100),
            title:
            'Notify on Rejection',
            description:
            'Notify citizens when their '
                'submission is rejected.',
            value:
            _notifyOnRejection,
            onChanged: (value) {
              setState(() {
                _notifyOnRejection = value;
                _isLoading = false;
              });
            },
          ),

          const SizedBox(height: 30),

          // ==================================================
          // SAVE
          // ==================================================

          SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              onPressed:
              _isSaving
                  ? null
                  : _saveSettings,

              icon: _isSaving
                  ? const SizedBox(
                width: 19,
                height: 19,
                child:
                CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
                  : const Icon(
                Icons.save_outlined,
              ),

              label: Text(
                _isSaving
                    ? 'Saving...'
                    : 'Save Moderation Workflow',
              ),

              style:
              ElevatedButton.styleFrom(
                backgroundColor:
                const Color(0xFFEF6C00),
                foregroundColor:
                Colors.white,
                elevation: 0,
                shape:
                RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ================================================================
// SETTING SWITCH
// ================================================================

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
      padding:
      const EdgeInsets.all(17),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
        BorderRadius.circular(18),
        border: Border.all(
          color:
          const Color(0xFFE4E8EF),
        ),
      ),

      child: Row(
        children: [

          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color:
              iconColor.withValues(
                alpha: 0.10,
              ),
              borderRadius:
              BorderRadius.circular(15),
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
                  style:
                  const TextStyle(
                    fontSize: 16,
                    fontWeight:
                    FontWeight.w700,
                    color:
                    Color(0xFF172033),
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  description,
                  style:
                  const TextStyle(
                    fontSize: 13,
                    color:
                    Color(0xFF687385),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          Switch(
            value: value,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

// ================================================================
// SECTION TITLE
// ================================================================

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
            fontSize: 18,
            fontWeight:
            FontWeight.w700,
            color:
            Color(0xFF172033),
          ),
        ),

        const SizedBox(height: 6),

        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.grey,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}