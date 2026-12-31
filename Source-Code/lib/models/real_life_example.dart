import 'package:material_ui/material_ui.dart';

/// Practical real-world Creative Commons licensing and attribution example.
class RealLifeExample {
  const RealLifeExample({
    required this.id,
    required this.category,
    required this.title,
    required this.licenseCode,
    required this.icon,
    required this.accent,
    required this.scenario,
    required this.requirements,
    required this.correctAttribution,
    required this.incorrectAttribution,
    required this.taslTitle,
    required this.taslAuthor,
    required this.taslSource,
    required this.taslLicense,
    required this.commonMistake,
  });

  final String id;
  final String category;
  final String title;
  final String licenseCode;
  final IconData icon;
  final Color accent;
  final String scenario;
  final List<String> requirements;
  final String correctAttribution;
  final String incorrectAttribution;
  final String taslTitle;
  final String taslAuthor;
  final String taslSource;
  final String taslLicense;
  final String commonMistake;
}

/// Curated practical examples covering Photographs, Videos, Music,
/// Educational Resources, Research Papers, Social Media, and Digital Artwork.
abstract final class RealLifeExamplesCatalog {
  static const List<String> categories = [
    'All',
    'Photographs',
    'Videos',
    'Music',
    'Educational Resources',
    'Research Papers',
    'Social Media',
    'Digital Artwork',
  ];

  static const List<RealLifeExample> all = [
    RealLifeExample(
      id: 'ex-photo',
      category: 'Photographs',
      title: 'Using a Wildlife Photo in a Travel Blog',
      licenseCode: 'CC BY 4.0',
      icon: Icons.photo_camera_outlined,
      accent: Color(0xFF1565C0),
      scenario:
          'You run a monetized travel blog and want to crop a high-resolution '
          'sunset photograph found on Wikimedia Commons for your article header.',
      requirements: [
        'Commercial use is permitted because CC BY allows commercial projects.',
        'Cropping and color adjustments are allowed, but you must state that changes were made.',
        'Provide visible credit near the image or in the article credits with a license link.',
      ],
      correctAttribution:
          '"Nilgiri Mist at Dawn" by Arjun Velayudhan, via Wikimedia Commons, '
          'licensed under CC BY 4.0 (https://creativecommons.org/licenses/by/4.0/). '
          'Cropped to 16:9 banner format.',
      incorrectAttribution: 'Photo credit: Internet / Wikimedia Commons.',
      taslTitle: 'Nilgiri Mist at Dawn',
      taslAuthor: 'Arjun Velayudhan',
      taslSource: 'Wikimedia Commons',
      taslLicense: 'CC BY 4.0',
      commonMistake:
          'Crediting only the hosting platform ("Photo from Flickr/Google") instead of naming the photographer and license.',
    ),
    RealLifeExample(
      id: 'ex-video',
      category: 'Videos',
      title: 'Adding Drone Footage to a Documentary Video',
      licenseCode: 'CC BY-SA 4.0',
      icon: Icons.videocam_outlined,
      accent: Color(0xFF0284C7),
      scenario:
          'A student filmmaker edits a 30-second aerial city clip into a short '
          'documentary uploaded to YouTube and screened at a local festival.',
      requirements: [
        'Include full attribution in the video description and end credits.',
        'Because the clip is CC BY-SA, any adapted/remixed video built upon it must also be shared under CC BY-SA 4.0.',
        'Clearly note that the original footage was trimmed and color-graded.',
      ],
      correctAttribution:
          'Aerial footage: "Chennai Coastline Flyover" by Karthik R. (OpenFilm Archive), '
          'used under CC BY-SA 4.0 (https://creativecommons.org/licenses/by-sa/4.0/). '
          'Trimmed and color-graded. This documentary is licensed under CC BY-SA 4.0.',
      incorrectAttribution: 'Drone clip used with permission under Creative Commons.',
      taslTitle: 'Chennai Coastline Flyover',
      taslAuthor: 'Karthik R.',
      taslSource: 'OpenFilm Archive',
      taslLicense: 'CC BY-SA 4.0',
      commonMistake:
          'Forgetting the ShareAlike (SA) rule and releasing the remixed video under a standard "All Rights Reserved" license.',
    ),
    RealLifeExample(
      id: 'ex-music',
      category: 'Music',
      title: 'Background Track for a Non-Profit Podcast',
      licenseCode: 'CC BY-NC 4.0',
      icon: Icons.music_note_outlined,
      accent: Color(0xFF4F46E5),
      scenario:
          'A college community radio club uses an acoustic guitar track as intro '
          'and outro music for a free, non-monetized weekly student podcast.',
      requirements: [
        'Non-commercial use only—do not run paid sponsorships or monetized ads on the episode without separate permission.',
        'Fade-ins and trimming to 15 seconds are permitted adaptations.',
        'Credit the musician in the podcast show notes and optionally mention them in the outro.',
      ],
      correctAttribution:
          'Music: "Morning Monsoon" by Ananya Sharma (FreeMusicCommons.org), '
          'licensed under CC BY-NC 4.0 (https://creativecommons.org/licenses/by-nc/4.0/). '
          'Excerpted and faded for podcast intro.',
      incorrectAttribution: 'Music by Ananya Sharma (No copyright intended).',
      taslTitle: 'Morning Monsoon',
      taslAuthor: 'Ananya Sharma',
      taslSource: 'FreeMusicCommons.org',
      taslLicense: 'CC BY-NC 4.0',
      commonMistake:
          'Writing "No copyright intended" (which has zero legal effect) or enabling YouTube/Spotify ad monetization on a CC BY-NC track.',
    ),
    RealLifeExample(
      id: 'ex-edu',
      category: 'Educational Resources',
      title: 'Translating Open Textbook Chapters for a Class',
      licenseCode: 'CC BY-SA 4.0',
      icon: Icons.school_outlined,
      accent: Color(0xFF0D9488),
      scenario:
          'A lecturer translates two chapters of an open-access Civics textbook '
          'into Tamil and adds local case studies for undergraduate students.',
      requirements: [
        'Translations and added case studies are derivatives—permitted under CC BY-SA.',
        'The translated booklet must also be released under CC BY-SA 4.0 so other educators can reuse it.',
        'State clearly that the work is a translation and adaptation of the original textbook.',
      ],
      correctAttribution:
          'Adapted and translated from "Foundations of Digital Citizenship" by '
          'Dr. Meera Krishnan (OpenEdu Press), licensed under CC BY-SA 4.0 '
          '(https://creativecommons.org/licenses/by-sa/4.0/). Tamil translation and local examples added.',
      incorrectAttribution: 'Based on an open textbook found online.',
      taslTitle: 'Foundations of Digital Citizenship',
      taslAuthor: 'Dr. Meera Krishnan',
      taslSource: 'OpenEdu Press',
      taslLicense: 'CC BY-SA 4.0',
      commonMistake:
          'Omitting what was changed (translation + new examples) or locking the translated PDF with restrictive copyright terms.',
    ),
    RealLifeExample(
      id: 'ex-research',
      category: 'Research Papers',
      title: 'Reproducing a Chart from an Open-Access Paper',
      licenseCode: 'CC BY 4.0',
      icon: Icons.science_outlined,
      accent: Color(0xFF0369A1),
      scenario:
          'A graduate researcher includes a statistical chart from an open-access '
          'journal article inside their thesis and conference presentation slides.',
      requirements: [
        'CC BY allows reproducing figures in academic theses, journals, and commercial books without asking permission.',
        'Include the figure title, authors, journal DOI/source link, and CC BY 4.0 license directly in the figure caption.',
        'If you re-plotted or simplified the chart data, note "Adapted from..." in the caption.',
      ],
      correctAttribution:
          'Figure 2: "Regional Water Harvesting Efficiency (2025)" by S. Patel & R. Iyer, '
          'Journal of Sustainable Civic Systems, DOI: 10.1234/jscs.2025.042, '
          'licensed under CC BY 4.0 (https://creativecommons.org/licenses/by/4.0/).',
      incorrectAttribution: 'Source: Patel et al. (2025).',
      taslTitle: 'Regional Water Harvesting Efficiency (2025)',
      taslAuthor: 'S. Patel & R. Iyer',
      taslSource: 'Journal of Sustainable Civic Systems (DOI)',
      taslLicense: 'CC BY 4.0',
      commonMistake:
          'Giving only a standard academic citation without mentioning the Creative Commons license and link.',
    ),
    RealLifeExample(
      id: 'ex-social',
      category: 'Social Media',
      title: 'Reposting a Legal Awareness Infographic on Instagram',
      licenseCode: 'CC BY-ND 4.0',
      icon: Icons.share_outlined,
      accent: Color(0xFFD97706),
      scenario:
          'A civic awareness page wants to reshare a public-interest infographic '
          'about consumer rights on Instagram and LinkedIn.',
      requirements: [
        'Because the license has NoDerivatives (ND), you must post the infographic completely unchanged—do not crop out logos, add watermarks, or reword text.',
        'Credit the original creator in the post caption with the license name and source URL.',
        'Commercial or institutional accounts may still repost it verbatim under CC BY-ND.',
      ],
      correctAttribution:
          'Infographic: "Know Your Digital Privacy Rights" by CivicDesign Collective '
          '(civicdesign.org/privacy-poster), shared verbatim under CC BY-ND 4.0 '
          '(https://creativecommons.org/licenses/by-nd/4.0/).',
      incorrectAttribution: 'Reposted with our page watermark! DM for credit.',
      taslTitle: 'Know Your Digital Privacy Rights',
      taslAuthor: 'CivicDesign Collective',
      taslSource: 'civicdesign.org/privacy-poster',
      taslLicense: 'CC BY-ND 4.0',
      commonMistake:
          'Adding your own brand watermark or cropping an infographic licensed under ND, which creates an unauthorized derivative.',
    ),
    RealLifeExample(
      id: 'ex-art',
      category: 'Digital Artwork',
      title: 'Sharing an Illustration in a Student Portfolio & Poster',
      licenseCode: 'CC BY-NC-ND 4.0',
      icon: Icons.brush_outlined,
      accent: Color(0xFFDC2626),
      scenario:
          'A university club prints a free campus awareness flyer featuring a '
          'digital illustration shared by an independent artist online.',
      requirements: [
        'NonCommercial (NC) means the flyer must be distributed for free—no selling posters, stickers, or paid tickets promoted with it.',
        'NoDerivatives (ND) means the artwork must remain completely unaltered (no recoloring, overlaying text on the art, or AI remixing).',
        'Print the artist credit and CC BY-NC-ND 4.0 notice neatly beneath the artwork.',
      ],
      correctAttribution:
          'Artwork: "Justice in Balance" by Divya Sundaram (artcommons.example/divya), '
          'used unaltered for non-commercial campus awareness under CC BY-NC-ND 4.0 '
          '(https://creativecommons.org/licenses/by-nc-nd/4.0/).',
      incorrectAttribution: 'Art found on Pinterest — modified colors to match our theme.',
      taslTitle: 'Justice in Balance',
      taslAuthor: 'Divya Sundaram',
      taslSource: 'artcommons.example/divya',
      taslLicense: 'CC BY-NC-ND 4.0',
      commonMistake:
          'Recoloring or putting event text directly over a CC BY-NC-ND illustration, or printing it on paid club merchandise.',
    ),
  ];
}
