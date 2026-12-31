import 'package:material_ui/material_ui.dart';

/// Detailed educational specification for one of the six official
/// Creative Commons 4.0 International licenses.
class CcLicenseDetail {
  const CcLicenseDetail({
    required this.id,
    required this.code,
    required this.fullName,
    required this.tagline,
    required this.elements,
    required this.color,
    required this.commercialUse,
    required this.derivativesAllowed,
    required this.shareAlikeRequired,
    required this.summary,
    required this.permissions,
    required this.restrictions,
    required this.attributionRequirement,
    required this.attributionExample,
    required this.bestFor,
    required this.avoidWhen,
  });

  final String id;
  final String code;
  final String fullName;
  final String tagline;
  final List<String> elements;
  final Color color;
  final bool commercialUse;
  final bool derivativesAllowed;
  final bool shareAlikeRequired;
  final String summary;
  final List<String> permissions;
  final List<String> restrictions;
  final String attributionRequirement;
  final String attributionExample;
  final List<String> bestFor;
  final List<String> avoidWhen;
}

/// All six standard Creative Commons 4.0 licenses.
abstract final class CcLicenseCatalog {
  static const List<CcLicenseDetail> all = [
    CcLicenseDetail(
      id: 'cc-by',
      code: 'CC BY',
      fullName: 'Attribution 4.0 International',
      tagline: 'Most permissive CC license — share, remix, and build commercially with credit.',
      elements: ['BY'],
      color: Color(0xFF1565C0),
      commercialUse: true,
      derivativesAllowed: true,
      shareAlikeRequired: false,
      summary:
          'CC BY lets others distribute, remix, adapt, and build upon your work in any medium '
          'or format, even commercially, as long as they give you appropriate credit.',
      permissions: [
        'Share — copy and redistribute the material in any medium or format.',
        'Adapt — remix, transform, and build upon the material.',
        'Commercial use — allowed for paid products, ads, and businesses.',
      ],
      restrictions: [
        'Attribution (BY) — you must give appropriate credit, link to the license, and indicate if changes were made.',
        'No additional restrictions — you may not apply legal or technical locks that block others from doing what the license permits.',
      ],
      attributionRequirement:
          'Include Title, Author, Source link, License name (CC BY 4.0) with link, and note whether you modified the work.',
      attributionExample:
          '"Solar Grid Map" by Priya Nair, sourced from OpenEnergy Commons, '
          'is licensed under CC BY 4.0. Cropped and labeled for mobile display.',
      bestFor: [
        'Open educational resources and textbooks',
        'Research papers and public datasets',
        'Icons, templates, and stock photography',
      ],
      avoidWhen: [
        'You want to stop companies from selling your work',
        'You do not want others to alter or remix your message',
      ],
    ),
    CcLicenseDetail(
      id: 'cc-by-sa',
      code: 'CC BY-SA',
      fullName: 'Attribution-ShareAlike 4.0 International',
      tagline: 'Free to remix and use commercially, but remixes must use the same license.',
      elements: ['BY', 'SA'],
      color: Color(0xFF0284C7),
      commercialUse: true,
      derivativesAllowed: true,
      shareAlikeRequired: true,
      summary:
          'CC BY-SA allows sharing, remixing, and commercial reuse, but requires any derivative '
          'work you distribute to be licensed under the identical CC BY-SA terms (like Wikipedia).',
      permissions: [
        'Share — copy and redistribute in any medium or format.',
        'Adapt — remix, translate, and build upon the material.',
        'Commercial use — permitted as long as credit and ShareAlike are honored.',
      ],
      restrictions: [
        'Attribution (BY) — credit the creator, link the license, and indicate changes.',
        'ShareAlike (SA) — if you remix or build upon the work, you must release your version under CC BY-SA 4.0.',
      ],
      attributionRequirement:
          'Provide full TASL credit (Title, Author, Source, License) and clearly license your adapted work under CC BY-SA 4.0.',
      attributionExample:
          '"Traffic Signs Handbook" adapted from OpenRoad Wiki by Arun Kumar (CC BY-SA 4.0). '
          'This adapted guide is also released under CC BY-SA 4.0.',
      bestFor: [
        'Collaborative wikis and community guides',
        'Open-culture projects that want remixes to stay open',
        'Shared educational curricula',
      ],
      avoidWhen: [
        'You need to bundle the remix inside a closed/proprietary product',
      ],
    ),
    CcLicenseDetail(
      id: 'cc-by-nd',
      code: 'CC BY-ND',
      fullName: 'Attribution-NoDerivatives 4.0 International',
      tagline: 'Share verbatim copies (even commercially), but do not distribute edited versions.',
      elements: ['BY', 'ND'],
      color: Color(0xFF0D9488),
      commercialUse: true,
      derivativesAllowed: false,
      shareAlikeRequired: false,
      summary:
          'CC BY-ND allows copying and redistributing the unadapted material in any medium '
          'for any purpose, including commercial use, provided credit is given and no modified copies are shared.',
      permissions: [
        'Share — copy and redistribute the exact, unedited work anywhere.',
        'Commercial use — allowed for the unmodified original work.',
      ],
      restrictions: [
        'Attribution (BY) — give proper credit and link to the license.',
        'NoDerivatives (ND) — you may not share remixed, translated, cropped, or transformed versions.',
      ],
      attributionRequirement:
          'Credit the creator with Title, Author, Source, and CC BY-ND 4.0 link. Confirm the work is shared verbatim without edits.',
      attributionExample:
          '"Digital Rights Poster" by Meera Subramanian, from CivicDesign Hub, '
          'is licensed under CC BY-ND 4.0. Shared unchanged.',
      bestFor: [
        'Official policy documents and safety posters',
        'Editorial essays where exact wording matters',
        'Brand infographics distributed unchanged',
      ],
      avoidWhen: [
        'Others need to translate, remix, or adapt your work',
      ],
    ),
    CcLicenseDetail(
      id: 'cc-by-nc',
      code: 'CC BY-NC',
      fullName: 'Attribution-NonCommercial 4.0 International',
      tagline: 'Share and remix freely for non-commercial projects with proper credit.',
      elements: ['BY', 'NC'],
      color: Color(0xFF4F46E5),
      commercialUse: false,
      derivativesAllowed: true,
      shareAlikeRequired: false,
      summary:
          'CC BY-NC lets others copy, remix, adapt, and build upon your work only for '
          'non-commercial purposes, and always with appropriate attribution.',
      permissions: [
        'Share — redistribute in any medium for non-commercial use.',
        'Adapt — remix, translate, and customize for non-commercial projects.',
      ],
      restrictions: [
        'Attribution (BY) — credit the author, link the license, and note any changes.',
        'NonCommercial (NC) — you may not use the material primarily for commercial advantage or monetary compensation.',
      ],
      attributionRequirement:
          'Include Title, Author, Source, CC BY-NC 4.0 link, and describe modifications. Use only in non-commercial contexts unless separately licensed.',
      attributionExample:
          '"Civic Quiz Pack" by Kavya Rao, via EduCommons, is licensed under CC BY-NC 4.0. '
          'Translated into Tamil for free classroom distribution.',
      bestFor: [
        'Non-profit education and student projects',
        'Artists sharing work freely while reserving commercial licensing',
      ],
      avoidWhen: [
        'You want ad-supported blogs, startups, or commercial apps to reuse your work',
      ],
    ),
    CcLicenseDetail(
      id: 'cc-by-nc-sa',
      code: 'CC BY-NC-SA',
      fullName: 'Attribution-NonCommercial-ShareAlike 4.0 International',
      tagline: 'Remix for non-commercial use with credit, and keep remixes under the same license.',
      elements: ['BY', 'NC', 'SA'],
      color: Color(0xFFD97706),
      commercialUse: false,
      derivativesAllowed: true,
      shareAlikeRequired: true,
      summary:
          'CC BY-NC-SA allows non-commercial sharing and adaptation with attribution, '
          'and requires any adapted work you share to carry the exact same CC BY-NC-SA license.',
      permissions: [
        'Share — copy and redistribute for non-commercial use.',
        'Adapt — remix and build upon the work for non-commercial purposes.',
      ],
      restrictions: [
        'Attribution (BY) — credit the creator, link the license, and mark changes.',
        'NonCommercial (NC) — no commercial use without separate permission.',
        'ShareAlike (SA) — distribute any remix under CC BY-NC-SA 4.0.',
      ],
      attributionRequirement:
          'Give full TASL credit, note all modifications, keep usage non-commercial, and apply CC BY-NC-SA 4.0 to your adapted work.',
      attributionExample:
          '"Open Law Study Notes" adapted from LegalLit Project by Vikram Das (CC BY-NC-SA 4.0). '
          'Remixed version shared non-commercially under CC BY-NC-SA 4.0.',
      bestFor: [
        'Non-commercial collaborative courses and study notes',
        'Community art projects meant to stay non-commercial and open',
      ],
      avoidWhen: [
        'You want compatibility with Wikipedia (CC BY-SA) or commercial educational platforms',
      ],
    ),
    CcLicenseDetail(
      id: 'cc-by-nc-nd',
      code: 'CC BY-NC-ND',
      fullName: 'Attribution-NonCommercial-NoDerivatives 4.0 International',
      tagline: 'Most restrictive CC license — download and share unchanged for non-commercial use only.',
      elements: ['BY', 'NC', 'ND'],
      color: Color(0xFFDC2626),
      commercialUse: false,
      derivativesAllowed: false,
      shareAlikeRequired: false,
      summary:
          'CC BY-NC-ND is the most restrictive of the six main CC licenses. It allows others '
          'to download your work and share it verbatim for non-commercial purposes only, with credit.',
      permissions: [
        'Share — download and redistribute the exact, unaltered work for non-commercial use.',
      ],
      restrictions: [
        'Attribution (BY) — always give appropriate credit and link to the license.',
        'NonCommercial (NC) — cannot be used for commercial purposes.',
        'NoDerivatives (ND) — cannot be edited, translated, remixed, or adapted when redistributed.',
      ],
      attributionRequirement:
          'Include Title, Author, Source, and CC BY-NC-ND 4.0 license link. Do not modify or monetize the shared work.',
      attributionExample:
          '"Consumer Rights Brochure" by Nisha Menon, published on FairCivic.org, '
          'is licensed under CC BY-NC-ND 4.0. Shared verbatim for non-commercial awareness.',
      bestFor: [
        'Free-to-read reports, ebooks, and awareness pamphlets',
        'Showcasing creative portfolios without allowing edits or resale',
      ],
      avoidWhen: [
        'You want others to translate, remix, or adapt the material for new audiences',
      ],
    ),
  ];
}
