import 'package:material_ui/material_ui.dart';

import '../models/cc_license_detail.dart';
import '../widgets/animated_fade_slide.dart';
import '../widgets/licensia_card.dart';
import '../widgets/responsive_layout.dart';
import 'cc_licenses_screen.dart';

/// Interactive comparison table & filterable matrix for all six
/// Creative Commons 4.0 licenses.
class LicenseComparisonScreen extends StatefulWidget {
  const LicenseComparisonScreen({super.key});

  @override
  State<LicenseComparisonScreen> createState() =>
      _LicenseComparisonScreenState();
}

class _LicenseComparisonScreenState extends State<LicenseComparisonScreen> {
  bool _onlyCommercial = false;
  bool _onlyAdaptations = false;
  bool _onlyNoShareAlike = false;
  String? _selectedId;

  List<CcLicenseDetail> get _filteredLicenses {
    return CcLicenseCatalog.all.where((license) {
      if (_onlyCommercial && !license.commercialUse) return false;
      if (_onlyAdaptations && !license.derivativesAllowed) return false;
      if (_onlyNoShareAlike && license.shareAlikeRequired) return false;
      return true;
    }).toList();
  }

  String _sharingConditionLabel(CcLicenseDetail license) {
    if (license.shareAlikeRequired) {
      return 'Credit (BY) + ShareAlike (${license.code})';
    }
    if (!license.derivativesAllowed) {
      return 'Credit (BY) + Unchanged only';
    }
    return 'Credit (BY) only';
  }

  void _openDetail(CcLicenseDetail license) {
    final idx = CcLicenseCatalog.all.indexWhere((l) => l.id == license.id);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CcLicenseDetailScreen(initialIndex: idx < 0 ? 0 : idx),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isWide = !ResponsiveLayout.isMobile(context);
    final licenses = _filteredLicenses;

    return Scaffold(
      appBar: AppBar(
        title: const Text('License Comparison'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: isWide ? 32 : 16,
            vertical: 20,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: AnimatedFadeSlide(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header Banner
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [colors.primary, colors.secondary],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'INTERACTIVE MATRIX',
                            style: TextStyle(
                              color: Colors.white70,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                              fontSize: 12,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Compare All 6 Creative Commons Licenses',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Filter by commercial use, adaptations, or sharing conditions, '
                            'and tap any license to inspect full attribution rules.',
                            style: TextStyle(color: Colors.white, height: 1.4),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Interactive Filter Chips
                    LicensiaCard(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  'Filter Licenses (${licenses.length}/6 shown)',
                                  style: theme.textTheme.titleMedium,
                                ),
                              ),
                              if (_onlyCommercial ||
                                  _onlyAdaptations ||
                                  _onlyNoShareAlike)
                                TextButton(
                                  onPressed: () {
                                    setState(() {
                                      _onlyCommercial = false;
                                      _onlyAdaptations = false;
                                      _onlyNoShareAlike = false;
                                    });
                                  },
                                  child: const Text('Reset'),
                                ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              FilterChip(
                                label: const Text('Commercial Use Allowed'),
                                selected: _onlyCommercial,
                                onSelected: (v) =>
                                    setState(() => _onlyCommercial = v),
                              ),
                              FilterChip(
                                label: const Text('Adaptations Allowed'),
                                selected: _onlyAdaptations,
                                onSelected: (v) =>
                                    setState(() => _onlyAdaptations = v),
                              ),
                              FilterChip(
                                label: const Text('No ShareAlike Required'),
                                selected: _onlyNoShareAlike,
                                onSelected: (v) =>
                                    setState(() => _onlyNoShareAlike = v),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    if (licenses.isEmpty)
                      LicensiaCard(
                        child: Column(
                          children: [
                            Icon(
                              Icons.filter_list_off_rounded,
                              size: 36,
                              color: colors.primary,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'No licenses match all selected filters.',
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Try clearing one of the filter chips above.',
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      )
                    else if (isWide)
                      _buildDesktopTable(theme, colors, licenses)
                    else
                      _buildMobileCards(theme, colors, licenses),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopTable(
    ThemeData theme,
    ColorScheme colors,
    List<CcLicenseDetail> licenses,
  ) {
    return LicensiaCard(
      padding: const EdgeInsets.all(12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          showCheckboxColumn: false,
          headingRowColor: WidgetStatePropertyAll(colors.primaryContainer),
          columns: const [
            DataColumn(label: Text('License')),
            DataColumn(label: Text('Commercial Use')),
            DataColumn(label: Text('Adaptations')),
            DataColumn(label: Text('Redistribution')),
            DataColumn(label: Text('Sharing Conditions')),
            DataColumn(label: Text('Details')),
          ],
          rows: licenses.map((license) {
            final selected = _selectedId == license.id;
            return DataRow(
              selected: selected,
              onSelectChanged: (_) => setState(() => _selectedId = license.id),
              cells: [
                DataCell(
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: license.color,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      license.code,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                DataCell(_StatusPill(allowed: license.commercialUse)),
                DataCell(_StatusPill(allowed: license.derivativesAllowed)),
                const DataCell(
                  _StatusPill(allowed: true, labelOverride: 'Allowed'),
                ),
                DataCell(Text(_sharingConditionLabel(license))),
                DataCell(
                  TextButton.icon(
                    onPressed: () => _openDetail(license),
                    icon: const Icon(Icons.open_in_new_rounded, size: 16),
                    label: const Text('View'),
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildMobileCards(
    ThemeData theme,
    ColorScheme colors,
    List<CcLicenseDetail> licenses,
  ) {
    return Column(
      children: licenses.map((license) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: LicensiaCard(
            onTap: () => _openDetail(license),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: license.color,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        license.code,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Icon(Icons.arrow_forward_rounded, color: license.color),
                  ],
                ),
                const SizedBox(height: 10),
                _ComparisonRow(
                  label: 'Commercial Use',
                  child: _StatusPill(allowed: license.commercialUse),
                ),
                _ComparisonRow(
                  label: 'Adaptations',
                  child: _StatusPill(allowed: license.derivativesAllowed),
                ),
                const _ComparisonRow(
                  label: 'Redistribution',
                  child: _StatusPill(allowed: true, labelOverride: 'Allowed'),
                ),
                _ComparisonRow(
                  label: 'Sharing Conditions',
                  child: Flexible(
                    child: Text(
                      _sharingConditionLabel(license),
                      textAlign: TextAlign.end,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _ComparisonRow extends StatelessWidget {
  const _ComparisonRow({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ),
          const SizedBox(width: 8),
          child,
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.allowed, this.labelOverride});

  final bool allowed;
  final String? labelOverride;

  @override
  Widget build(BuildContext context) {
    final color = allowed ? const Color(0xFF16A34A) : const Color(0xFFDC2626);
    final label = labelOverride ?? (allowed ? 'Allowed' : 'Not Allowed');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            allowed ? Icons.check_circle_rounded : Icons.cancel_rounded,
            size: 14,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
