import 'package:flutter/material.dart';

import '../../../services/admin_settings_service.dart';

class ContentQualityRulesScreen extends StatefulWidget {
  const ContentQualityRulesScreen({super.key});

  @override
  State<ContentQualityRulesScreen> createState() =>
      _ContentQualityRulesScreenState();
}

class _ContentQualityRulesScreenState
    extends State<ContentQualityRulesScreen> {
  bool _requireTitle = true;
  bool _requireDescription = true;
  bool _requireLocation = true;
  bool _requireImage = true;
  bool _allowExternalLinks = false;

  int _minimumDescriptionLength = 50;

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
      final service = AdminSettingsService.instance;

      final requireTitle =
      await service.getRequireTitle();

      final requireDescription =
      await service.getRequireDescription();

      final minimumDescriptionLength =
      await service.getMinimumDescriptionLength();

      final requireLocation =
      await service.getRequireLocation();

      final requireImage =
      await service.getRequireImage();

      final allowExternalLinks =
      await service.getAllowExternalLinks();

      if (!mounted) return;

      setState(() {
        _requireTitle = requireTitle;
        _requireDescription = requireDescription;
        _minimumDescriptionLength =
            minimumDescriptionLength;
        _requireLocation = requireLocation;
        _requireImage = requireImage;
        _allowExternalLinks = allowExternalLinks;

        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Failed to load content quality settings.',
          ),
        ),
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
      await AdminSettingsService.instance
          .saveContentQualitySettings(
        requireTitle: _requireTitle,
        requireDescription: _requireDescription,
        minimumDescriptionLength:
        _minimumDescriptionLength,
        requireLocation: _requireLocation,
        requireImage: _requireImage,
        allowExternalLinks: _allowExternalLinks,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Content quality rules saved successfully.',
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
        });
      }
    }
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF172033),
        title: const Text(
          'Content Quality Rules',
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
                  Color(0xFF2E7D32),
                  Color(0xFF43A047),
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
                    Icons.verified_outlined,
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
                        'Content Quality',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight:
                          FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Configure the information '
                            'required for high-quality '
                            'citizen submissions.',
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

          const _SectionTitle(
            title: 'Required Information',
            subtitle:
            'Choose which information citizens '
                'must provide when submitting content.',
          ),

          const SizedBox(height: 10),

          // ==================================================
          // REQUIRE TITLE
          // ==================================================

          _SettingSwitch(
            icon: Icons.title,
            iconColor:
            const Color(0xFF1565C0),
            title: 'Require Title',
            description:
            'Citizens must provide a title '
                'for News and Events.',
            value: _requireTitle,
            onChanged: (value) {
              setState(() {
                _requireTitle = value;
              });
            },
          ),

          const SizedBox(height: 10),

          // ==================================================
          // REQUIRE DESCRIPTION
          // ==================================================

          _SettingSwitch(
            icon: Icons.description_outlined,
            iconColor:
            const Color(0xFF7B1FA2),
            title: 'Require Description',
            description:
            'Citizens must provide a description '
                'for News and Events.',
            value: _requireDescription,
            onChanged: (value) {
              setState(() {
                _requireDescription = value;
              });
            },
          ),

          const SizedBox(height: 10),

          // ==================================================
          // REQUIRE LOCATION
          // ==================================================

          _SettingSwitch(
            icon: Icons.location_on_outlined,
            iconColor:
            const Color(0xFFE65100),
            title: 'Require Location',
            description:
            'Citizens must provide a location '
                'for their submission.',
            value: _requireLocation,
            onChanged: (value) {
              setState(() {
                _requireLocation = value;
              });
            },
          ),

          const SizedBox(height: 10),

          // ==================================================
          // REQUIRE IMAGE
          // ==================================================

          _SettingSwitch(
            icon: Icons.image_outlined,
            iconColor:
            const Color(0xFF00838F),
            title: 'Require Image',
            description:
            'Citizens must attach an image '
                'to their submission.',
            value: _requireImage,
            onChanged: (value) {
              setState(() {
                _requireImage = value;
              });
            },
          ),

          const SizedBox(height: 24),

          // ==================================================
          // DESCRIPTION LENGTH
          // ==================================================

          const _SectionTitle(
            title: 'Description Quality',
            subtitle:
            'Set the minimum amount of information '
                'required in descriptions.',
          ),

          const SizedBox(height: 10),

          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius:
              BorderRadius.circular(18),
              border: Border.all(
                color: const Color(0xFFE4E8EF),
              ),
            ),
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: const Color(
                          0xFF1565C0,
                        ).withValues(alpha: 0.10),
                        borderRadius:
                        BorderRadius.circular(15),
                      ),
                      child: const Icon(
                        Icons.text_fields,
                        color:
                        Color(0xFF1565C0),
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 15),
                    const Expanded(
                      child: Text(
                        'Minimum Description Length',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight:
                          FontWeight.w700,
                          color:
                          Color(0xFF172033),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                Text(
                  'Minimum characters: '
                      '$_minimumDescriptionLength',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight:
                    FontWeight.w600,
                    color:
                    Color(0xFF5F6B7A),
                  ),
                ),

                Slider(
                  value:
                  _minimumDescriptionLength
                      .toDouble(),
                  min: 10,
                  max: 500,
                  divisions: 49,
                  label:
                  '$_minimumDescriptionLength',
                  onChanged: (value) {
                    setState(() {
                      _minimumDescriptionLength =
                          value.round();
                    });
                  },
                ),

                const Text(
                  'This rule is used when '
                      'Require Description is enabled.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // ==================================================
          // LINKS
          // ==================================================

          const _SectionTitle(
            title: 'Links',
            subtitle:
            'Control whether citizens can include '
                'external links in submissions.',
          ),

          const SizedBox(height: 10),

          _SettingSwitch(
            icon: Icons.link_outlined,
            iconColor:
            const Color(0xFF455A64),
            title: 'Allow External Links',
            description:
            'Citizens can include external '
                'website links in their submissions.',
            value: _allowExternalLinks,
            onChanged: (value) {
              setState(() {
                _allowExternalLinks = value;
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
              _isSaving ? null : _saveSettings,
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
                    : 'Save Content Quality Rules',
              ),
              style:
              ElevatedButton.styleFrom(
                backgroundColor:
                const Color(0xFF2E7D32),
                foregroundColor: Colors.white,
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
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE4E8EF),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color:
              iconColor.withValues(alpha: 0.10),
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
            fontWeight: FontWeight.w700,
            color: Color(0xFF172033),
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