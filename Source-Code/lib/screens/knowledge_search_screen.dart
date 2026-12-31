import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/knowledge_entry.dart';
import '../models/user_profile.dart';
import '../services/profile_service.dart';
import '../widgets/animated_fade_slide.dart';
import '../widgets/licensia_card.dart';
import '../widgets/responsive_layout.dart';
import '../widgets/speak_button.dart';

/// Searchable Knowledge Centre assistant for legal terms, Creative Commons
/// license rules, and educational questions with clear legal-advice escalation.
class KnowledgeSearchScreen extends StatefulWidget {
  const KnowledgeSearchScreen({super.key});

  @override
  State<KnowledgeSearchScreen> createState() => _KnowledgeSearchScreenState();
}

class _KnowledgeSearchScreenState extends State<KnowledgeSearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  KnowledgeCategory? _selectedCategory;
  final Set<String> _bookmarkedIds = <String>{};

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applyQuery(String value) {
    _searchController.text = value;
    _searchController.selection = TextSelection.fromPosition(
      TextPosition(offset: value.length),
    );
    setState(() => _query = value);
  }

  Future<void> _copyAnswer(KnowledgeEntry entry) async {
    final text =
        '${entry.title}\n\n${entry.simpleAnswer}\n\nSource: ${entry.verifiedSource}\n'
        '(Educational information via LICENSIA — not formal legal advice.)';
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Verified answer copied to clipboard')),
    );
  }

  Future<void> _bookmarkEntry(KnowledgeEntry entry) async {
    await ProfileService.instance.addBookmark(
      BookmarkItem(
        id: entry.id,
        title: entry.title,
        category: 'Knowledge Centre',
        savedAt: DateTime.now(),
      ),
    );
    if (!mounted) return;
    setState(() => _bookmarkedIds.add(entry.id));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Saved "${entry.title}" to bookmarks')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isWide = !ResponsiveLayout.isMobile(context);

    final results = KnowledgeBase.search(
      _query,
      category: _selectedCategory,
    );
    final showEscalationAlert =
        KnowledgeBase.needsProfessionalLegalAdvice(_query);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Knowledge Search Assistant'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: isWide ? 32 : 16,
            vertical: 20,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1080),
              child: AnimatedFadeSlide(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Hero Search Banner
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'VERIFIED KNOWLEDGE CENTRE',
                            style: TextStyle(
                              color: Colors.white70,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Ask About Legal Terms & Licenses',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Search plain-language answers verified against Creative Commons 4.0 '
                            'and international copyright principles.',
                            style: TextStyle(color: Colors.white, height: 1.4),
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: _searchController,
                            onChanged: (value) =>
                                setState(() => _query = value),
                            decoration: InputDecoration(
                              hintText:
                                  'Search e.g. "TASL", "fair use", "CC BY-NC", "DMCA"...',
                              prefixIcon: const Icon(Icons.search_rounded),
                              suffixIcon: _query.isNotEmpty
                                  ? IconButton(
                                      tooltip: 'Clear search',
                                      icon: const Icon(Icons.close_rounded),
                                      onPressed: () => _applyQuery(''),
                                    )
                                  : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Suggested Quick-Ask Chips
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          'Try asking:',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        ...KnowledgeBase.suggestedQueries.map(
                          (suggestion) => ActionChip(
                            label: Text(suggestion),
                            onPressed: () => _applyQuery(suggestion),
                            visualDensity: VisualDensity.compact,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Educational Notice / Legal Escalation Callout
                    _LegalGuidanceBanner(highPriority: showEscalationAlert),
                    const SizedBox(height: 16),

                    // Category Filter Chips
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ChoiceChip(
                          label: Text('All (${KnowledgeBase.entries.length})'),
                          selected: _selectedCategory == null,
                          onSelected: (_) =>
                              setState(() => _selectedCategory = null),
                        ),
                        ...KnowledgeCategory.values.map(
                          (cat) => ChoiceChip(
                            avatar: Icon(cat.icon, size: 16, color: cat.color),
                            label: Text(cat.label),
                            selected: _selectedCategory == cat,
                            onSelected: (_) =>
                                setState(() => _selectedCategory = cat),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Results Header
                    Text(
                      _query.trim().isEmpty
                          ? 'Verified Knowledge Topics (${results.length})'
                          : 'Search Results for "${_query.trim()}" (${results.length})',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 10),

                    if (results.isEmpty)
                      LicensiaCard(
                        child: Column(
                          children: [
                            Icon(
                              Icons.search_off_rounded,
                              size: 40,
                              color: colors.primary,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'No direct match found in our verified knowledge base.',
                              style: theme.textTheme.titleMedium,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Try shorter keywords like "copyright", "TASL", "CC BY", or "commercial". '
                              'For case-specific disputes or contracts, consult a qualified legal professional.',
                              style: theme.textTheme.bodyMedium,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton(
                              onPressed: () {
                                setState(() => _selectedCategory = null);
                                _applyQuery('');
                              },
                              child: const Text('Show All Verified Topics'),
                            ),
                          ],
                        ),
                      )
                    else
                      ...results.map(
                        (entry) => Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: _KnowledgeCard(
                            entry: entry,
                            isBookmarked: _bookmarkedIds.contains(entry.id),
                            onCopy: () => _copyAnswer(entry),
                            onBookmark: () => _bookmarkEntry(entry),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LegalGuidanceBanner extends StatelessWidget {
  const _LegalGuidanceBanner({required this.highPriority});

  final bool highPriority;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent =
        highPriority ? const Color(0xFFDC2626) : const Color(0xFF1565C0);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            highPriority
                ? Icons.warning_amber_rounded
                : Icons.info_outline_rounded,
            color: accent,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  highPriority
                      ? 'Professional Legal Advice Recommended'
                      : 'Educational Information — Not Formal Legal Advice',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  highPriority
                      ? 'Your search mentions a dispute, contract, takedown, or commercial legal risk. '
                          'LICENSIA provides general educational guidance only—please consult a licensed '
                          'intellectual property attorney before taking legal action or signing contracts.'
                      : 'Answers below summarize verified educational resources. Always consult a qualified '
                          'legal professional for lawsuits, DMCA notices, commercial contracts, or binding opinions.',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _KnowledgeCard extends StatelessWidget {
  const _KnowledgeCard({
    required this.entry,
    required this.isBookmarked,
    required this.onCopy,
    required this.onBookmark,
  });

  final KnowledgeEntry entry;
  final bool isBookmarked;
  final VoidCallback onCopy;
  final VoidCallback onBookmark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return LicensiaCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: entry.category.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  entry.category.icon,
                  color: entry.category.color,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.category.label.toUpperCase(),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: entry.category.color,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(entry.title, style: theme.textTheme.titleMedium),
                  ],
                ),
              ),
              SpeakButton(
                id: 'kb-tts-${entry.id}',
                text: '${entry.title}. ${entry.simpleAnswer}',
                compact: true,
              ),
              IconButton(
                tooltip: isBookmarked ? 'Bookmarked' : 'Bookmark answer',
                onPressed: onBookmark,
                icon: Icon(
                  isBookmarked
                      ? Icons.bookmark_added_rounded
                      : Icons.bookmark_add_outlined,
                  color: colors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(entry.simpleAnswer, style: theme.textTheme.bodyLarge),
          const SizedBox(height: 12),
          ...entry.keyFacts.map(
            (fact) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.check_circle_outline_rounded,
                    size: 16,
                    color: entry.category.color,
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(fact, style: theme.textTheme.bodyMedium)),
                ],
              ),
            ),
          ),
          if (entry.requiresLegalAdvice && entry.legalAdviceNote != null) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFD97706).withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: const Color(0xFFD97706).withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.balance_rounded,
                    color: Color(0xFFD97706),
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'When to consult a lawyer: ${entry.legalAdviceNote!}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(
                      Icons.verified_outlined,
                      size: 16,
                      color: Color(0xFF16A34A),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Verified: ${entry.verifiedSource}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: const Color(0xFF16A34A),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: onCopy,
                icon: const Icon(Icons.copy_rounded, size: 16),
                label: const Text('Copy'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
