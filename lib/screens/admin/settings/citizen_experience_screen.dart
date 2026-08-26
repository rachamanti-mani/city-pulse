import 'package:flutter/material.dart';
import '../../../services/admin_settings_service.dart';

class CitizenExperienceScreen extends StatefulWidget {
  const CitizenExperienceScreen({super.key});

  @override
  State<CitizenExperienceScreen> createState() =>
      _CitizenExperienceScreenState();
}

class _CitizenExperienceScreenState
    extends State<CitizenExperienceScreen> {

  bool _showRejectedContributions = true;
  bool _showRejectionReason = true;
  bool _allowSaveContent = true;
  bool _allowShareContent = true;
  bool _allowReportContent = true;

  bool _isSaving = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Widget _sectionTitle(
      String title,
      String subtitle,
      ) {
    return Padding(
      padding: const EdgeInsets.only(
        top: 20,
        bottom: 10,
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _settingTile({
    required IconData icon,
    required String title,
    required String description,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: SwitchListTile(
        secondary: Icon(
          icon,
          color: Colors.blue,
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(description),
        ),
        value: value,
        onChanged: onChanged,
      ),
    );
  }

  Future<void> _saveSettings() async {
    setState(() {
      _isSaving = true;
      bool _isLoading = true;
    });

    try {
      await AdminSettingsService.instance
          .saveCitizenExperienceSettings(
        showRejectedContributions:
        _showRejectedContributions,
        showRejectionReason:
        _showRejectionReason,
        allowSaveContent:
        _allowSaveContent,
        allowShareContent:
        _allowShareContent,
        allowReportContent:
        _allowReportContent,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Citizen Experience settings saved.',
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
      if (!mounted) return;

      setState(() {
        _isSaving = false;
      });
    }
  }
  Future<void> _loadSettings() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final service = AdminSettingsService.instance;

      final showRejected =
      await service.getShowRejectedContributions();

      final showReason =
      await service.getShowRejectionReason();

      final allowSave =
      await service.getAllowSaveContent();

      final allowShare =
      await service.getAllowShareContent();

      final allowReport =
      await service.getAllowReportContent();

      debugPrint(
        'Citizen Experience loaded: '
            'rejected=$showRejected, '
            'reason=$showReason, '
            'save=$allowSave, '
            'share=$allowShare, '
            'report=$allowReport',
      );

      if (!mounted) return;

      setState(() {
        _showRejectedContributions = showRejected;
        _showRejectionReason = showReason;
        _allowSaveContent = allowSave;
        _allowShareContent = allowShare;
        _allowReportContent = allowReport;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint(
        'Citizen Experience load error: $e',
      );

      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Citizen Experience',
        ),
        centerTitle: true,
      ),

      body: _isLoading
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : ListView(
        padding: const EdgeInsets.fromLTRB(
          20,
          10,
          20,
          30,
        ),
        children: [

          const Text(
            'Control how citizens interact with '
                'community content and their submissions.',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),

          // ====================================================
          // TRANSPARENCY
          // ====================================================

          _sectionTitle(
            'Transparency',
            'Control what citizens can see about '
                'their rejected contributions.',
          ),

          _settingTile(
            icon: Icons.visibility,
            title: 'Show Rejected Contributions',
            description:
            'Allow citizens to see their rejected '
                'News and Events in their contributions.',
            value: _showRejectedContributions,
            onChanged: (value) {
              setState(() {
                _showRejectedContributions = value;
              });
            },
          ),

          _settingTile(
            icon: Icons.info_outline,
            title: 'Show Rejection Reason',
            description:
            'Allow citizens to see why their '
                'submission was rejected.',
            value: _showRejectionReason,
            onChanged: (value) {
              setState(() {
                _showRejectionReason = value;
              });
            },
          ),

          // ====================================================
          // ENGAGEMENT
          // ====================================================

          _sectionTitle(
            'Engagement',
            'Control how citizens interact with '
                'approved community content.',
          ),

          _settingTile(
            icon: Icons.bookmark_outline,
            title: 'Allow Citizens to Save Content',
            description:
            'Allow citizens to save useful News '
                'and Events for later.',
            value: _allowSaveContent,
            onChanged: (value) {
              setState(() {
                _allowSaveContent = value;
              });
            },
          ),

          _settingTile(
            icon: Icons.share,
            title: 'Allow Citizens to Share Content',
            description:
            'Allow citizens to share approved '
                'News and Events outside the app.',
            value: _allowShareContent,
            onChanged: (value) {
              setState(() {
                _allowShareContent = value;
              });
            },
          ),

          // ====================================================
          // COMMUNITY SAFETY
          // ====================================================

          _sectionTitle(
            'Community Safety',
            'Give citizens a way to report '
                'inappropriate or incorrect content.',
          ),

          _settingTile(
            icon: Icons.flag_outlined,
            title: 'Allow Citizens to Report Content',
            description:
            'Allow citizens to report false, spam, '
                'offensive, or outdated content.',
            value: _allowReportContent,
            onChanged: (value) {
              setState(() {
                _allowReportContent = value;
              });
            },
          ),

          const SizedBox(height: 25),

          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed:
              _isSaving ? null : _saveSettings,
              icon: _isSaving
                  ? const SizedBox(
                width: 20,
                height: 20,
                child:
                CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
                  : const Icon(Icons.save),
              label: Text(
                _isSaving
                    ? 'Saving...'
                    : 'Save Citizen Experience',
              ),
            ),
          ),
        ],
      ),
    );
  }
}