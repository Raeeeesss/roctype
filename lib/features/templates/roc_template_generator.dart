import 'package:roc_type/core/constants/roc_constants.dart';
import 'package:roc_type/features/gec_rewriter/deterministic_sgec_engine.dart';
import 'package:roc_type/features/templates/roc_writing_analyzer.dart';

enum RocTemplateCategory {
  email('Emails'),
  work('Work & Business'),
  messages('Messages'),
  social('Social & Posts');

  const RocTemplateCategory(this.label);
  final String label;
}

final class RocTemplateSpec {
  const RocTemplateSpec({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.briefHint,
    required this.sampleBrief,
    required this.isEmail,
  });

  final String id;
  final String title;
  final String subtitle;
  final RocTemplateCategory category;
  final String briefHint;
  final String sampleBrief;
  final bool isEmail;
}

final class RocGeneratedTemplateOutput {
  const RocGeneratedTemplateOutput({
    this.subject,
    required this.body,
    required this.fullCopyText,
  });

  final String? subject;
  final String body;
  final String fullCopyText;
}

/// 12 Production AI Email, Work, Message & Social Templates for **RocType**.
/// Give just a 1-line spoken or typed idea (in English, Malayalam, Hindi, or any
/// language!) and RocType crafts a complete, ready-to-send polished email or note.
abstract final class RocTemplateLibrary {
  static const DeterministicSgecEngine _sgec = DeterministicSgecEngine();

  static const List<RocTemplateSpec> templates = <RocTemplateSpec>[
    // --- Email Templates ---
    RocTemplateSpec(
      id: 'email_leave',
      title: 'Leave / Day-Off Email',
      subtitle: 'Polite time-off request without inventing fake excuses',
      category: RocTemplateCategory.email,
      briefHint: 'e.g. "tomorrow leave personal work" or "Friday half day"',
      sampleBrief: 'I need leave tomorrow for personal work',
      isEmail: true,
    ),
    RocTemplateSpec(
      id: 'email_followup',
      title: 'Professional Follow-Up',
      subtitle: 'Check in on a proposal, invoice, or pending reply',
      category: RocTemplateCategory.email,
      briefHint: 'e.g. "follow up on project proposal sent Monday"',
      sampleBrief: 'Follow up on the project proposal we discussed',
      isEmail: true,
    ),
    RocTemplateSpec(
      id: 'email_meeting',
      title: 'Meeting Request / Reschedule',
      subtitle: 'Schedule or move a call smoothly with clear time details',
      category: RocTemplateCategory.email,
      briefHint: 'e.g. "move tomorrow meeting to 4 PM to review design"',
      sampleBrief: 'Schedule a 20 minute call tomorrow at 4 PM to review updates',
      isEmail: true,
    ),
    RocTemplateSpec(
      id: 'email_job',
      title: 'Job Application / Intro',
      subtitle: 'Standout job application or role inquiry email',
      category: RocTemplateCategory.email,
      briefHint: 'e.g. "applying for Senior Flutter Developer, 4 years experience"',
      sampleBrief: 'Applying for Mobile App Developer role with 3 years experience',
      isEmail: true,
    ),
    RocTemplateSpec(
      id: 'email_thankyou',
      title: 'Thank You / Appreciation',
      subtitle: 'Warm post-meeting or gratitude email',
      category: RocTemplateCategory.email,
      briefHint: 'e.g. "thank client for today meeting and helpful feedback"',
      sampleBrief: 'Thank you for taking the time to meet with me today',
      isEmail: true,
    ),
    RocTemplateSpec(
      id: 'email_apology',
      title: 'Delay / Apology Update',
      subtitle: 'Own a delay professionally and share next steps',
      category: RocTemplateCategory.email,
      briefHint: 'e.g. "sorry for delay in sending final report, sharing by 6 PM"',
      sampleBrief: 'Sorry for the delay, will share the updated file this evening',
      isEmail: true,
    ),

    // --- Work & Business ---
    RocTemplateSpec(
      id: 'work_standup',
      title: 'Daily Status / Standup',
      subtitle: 'Structured Completed / In Progress / Next update',
      category: RocTemplateCategory.work,
      briefHint: 'e.g. "finished login screen, working on keyboard today"',
      sampleBrief: 'Completed UI polish, now testing voice recognition and keyboard',
      isEmail: false,
    ),
    RocTemplateSpec(
      id: 'work_proposal',
      title: 'Client Proposal / Quote Intro',
      subtitle: 'Crisp cover message when sending a quote or deck',
      category: RocTemplateCategory.work,
      briefHint: 'e.g. "sending website redesign quote and 3 week timeline"',
      sampleBrief: 'Sharing the updated proposal and timeline for your review',
      isEmail: true,
    ),
    RocTemplateSpec(
      id: 'work_decline',
      title: 'Polite Decline (Say No)',
      subtitle: 'Gracefully decline a request or invitation',
      category: RocTemplateCategory.work,
      briefHint: 'e.g. "cannot join Saturday event due to prior schedule"',
      sampleBrief: 'Unable to take on new work this week due to current commitments',
      isEmail: true,
    ),

    // --- Messages ---
    RocTemplateSpec(
      id: 'msg_greeting',
      title: 'Warm Greeting / Wish',
      subtitle: 'Morning greeting, birthday, or festival message',
      category: RocTemplateCategory.messages,
      briefHint: 'e.g. "hello good morning" or "happy birthday Rahul"',
      sampleBrief: 'Hello good morning',
      isEmail: false,
    ),
    RocTemplateSpec(
      id: 'msg_quick_reply',
      title: 'Polished Chat Reply',
      subtitle: 'Smart WhatsApp, Slack, or Teams response',
      category: RocTemplateCategory.messages,
      briefHint: 'e.g. "got your message will check and update in 10 mins"',
      sampleBrief: 'Received your message, I will check and update you shortly',
      isEmail: false,
    ),

    // --- Social ---
    RocTemplateSpec(
      id: 'social_linkedin',
      title: 'LinkedIn / Announcement Post',
      subtitle: 'Engaging professional announcement with clear structure',
      category: RocTemplateCategory.social,
      briefHint: 'e.g. "excited to launch RocType multilingual voice keyboard"',
      sampleBrief: 'Excited to share our new multilingual voice keyboard RocType',
      isEmail: false,
    ),
  ];

  /// Generates a complete, polished email or message from a 1-line user brief
  /// (even rough telegraphic notes like `"tomorrow leave personal work"` or
  /// `"move tomorrow meeting to 4 pm"`).
  static RocGeneratedTemplateOutput generate({
    required RocTemplateSpec template,
    required String rawBrief,
    String recipientName = '',
    String senderName = '',
    RocEnhanceStyle style = RocEnhanceStyle.professional,
  }) {
    final brief = rawBrief.trim().isEmpty ? template.sampleBrief : rawBrief.trim();
    final cleanedBrief = _synthesizeFluentBriefSentence(
      templateId: template.id,
      rawBrief: brief,
      style: style,
    );
    final embeddedClause = _asEmbeddedThatClause(cleanedBrief);

    final greeting = recipientName.trim().isNotEmpty
        ? 'Dear ${recipientName.trim()},'
        : (style == RocEnhanceStyle.friendly ? 'Hi there,' : 'Hello,');
    final signOff = style == RocEnhanceStyle.friendly
        ? 'Warm regards,'
        : 'Best regards,';
    final signature = senderName.trim().isNotEmpty
        ? '$signOff\n${senderName.trim()}'
        : signOff;

    String? subject;
    String body;

    switch (template.id) {
      case 'email_leave':
        subject = 'Leave Request';
        body =
            '$greeting\n\nI hope you are doing well. I am writing to let you know that $embeddedClause\n\nI will ensure my urgent tasks are taken care of and will stay reachable if anything critical comes up. Thank you for your understanding and support.\n\n$signature';

      case 'email_followup':
        subject = 'Quick Follow-Up';
        body =
            '$greeting\n\nI hope your week is going smoothly. I wanted to follow up briefly regarding the following:\n\n$cleanedBrief\n\nPlease let me know if you need any additional information from my side. Looking forward to your response.\n\n$signature';

      case 'email_meeting':
        subject = 'Meeting Schedule Update';
        body =
            '$greeting\n\nI hope you are having a great day. $cleanedBrief\n\nPlease let me know if this works well with your schedule, or feel free to suggest another time that is more convenient for you.\n\n$signature';

      case 'email_job':
        subject = 'Application & Introduction';
        body =
            '$greeting\n\nI hope this message finds you well. $cleanedBrief\n\nI am genuinely excited about the opportunity to contribute to your team and would welcome the chance to discuss how my skills align with your goals. Please find my details ready for your review.\n\nThank you for your time and consideration.\n\n$signature';

      case 'email_thankyou':
        subject = 'Thank You';
        body =
            '$greeting\n\n$cleanedBrief\n\nI truly appreciate your time, thoughtful insights, and support. Looking forward to staying in touch and working closely together.\n\n$signature';

      case 'email_apology':
        subject = 'Update & Apologies for the Delay';
        body =
            '$greeting\n\nThank you for your patience. $cleanedBrief\n\nI sincerely apologize for any inconvenience caused and appreciate your understanding.\n\n$signature';

      case 'work_proposal':
        subject = 'Proposal & Next Steps';
        body =
            '$greeting\n\nThank you for the opportunity to collaborate. $cleanedBrief\n\nPlease take a look at your convenience, and let me know if you would like to walk through any details together.\n\n$signature';

      case 'work_decline':
        subject = 'Thank You for Reaching Out';
        body =
            '$greeting\n\nThank you so much for thinking of me and reaching out. Unfortunately, $embeddedClause\n\nI truly appreciate the opportunity and hope we can connect again at a better time.\n\n$signature';

      case 'work_standup':
        subject = null;
        body =
            'Status Update:\n• Update: $cleanedBrief\n• Next Step: Continuing execution and keeping progress on track.\n• Blockers: None at the moment.';

      case 'msg_greeting':
        subject = null;
        final upgraded = RocWritingAnalyzer.enhance(
          text: cleanedBrief,
          style: RocEnhanceStyle.smartAi,
        );
        body = recipientName.trim().isNotEmpty
            ? 'Hi ${recipientName.trim()}! $upgraded'
            : upgraded;

      case 'msg_quick_reply':
        subject = null;
        body = style == RocEnhanceStyle.concise
            ? cleanedBrief
            : '$cleanedBrief Thank you for reaching out!';

      case 'social_linkedin':
        subject = null;
        body =
            '$cleanedBrief\n\nBuilding things that genuinely save time and make everyday communication effortless is always worth celebrating. Would love to hear your thoughts and feedback!';

      default:
        subject = template.isEmail ? template.title : null;
        body = '$greeting\n\n$cleanedBrief\n\n$signature';
    }

    final fullCopy = subject != null ? 'Subject: $subject\n\n$body' : body;
    return RocGeneratedTemplateOutput(
      subject: subject,
      body: body,
      fullCopyText: fullCopy,
    );
  }

  /// Synthesizes rough telegraphic 2–6 word briefs into natural complete sentences.
  static String _synthesizeFluentBriefSentence({
    required String templateId,
    required String rawBrief,
    required RocEnhanceStyle style,
  }) {
    final base = _sgec.rewrite(
      rawSpoken: rawBrief,
      tone: style == RocEnhanceStyle.concise ? RocTone.concise : RocTone.executive,
    );
    if (DeterministicSgecEngine.containsNativeNonLatinScript(base)) {
      return base;
    }

    final bare = base.replaceAll(RegExp(r'[.!?]+$'), '').trim();
    final lower = bare.toLowerCase();

    if (templateId == 'email_leave') {
      // e.g. "tomorrow leave personal work" -> "I will need to take leave tomorrow for personal work."
      final m1 = RegExp(
        r'^(today|tomorrow|monday|tuesday|wednesday|thursday|friday)\s+(half[- ]?day\s+)?leave(?:\s+(?:for|due\s+to)?\s*(.+))?$',
        caseSensitive: false,
      ).firstMatch(bare);
      if (m1 != null) {
        final when = m1.group(1)!;
        final half = m1.group(2) != null ? 'a half-day ' : '';
        final reason = (m1.group(3) ?? '').trim();
        final reasonPart = reason.isNotEmpty ? ' due to $reason' : '';
        final onPrep = RegExp(r'^(?:today|tomorrow)$', caseSensitive: false).hasMatch(when)
            ? when.toLowerCase()
            : 'on $when';
        return 'I will need to take ${half}leave $onPrep$reasonPart.';
      }
      if (!RegExp(r'^(?:i|we|my)\b', caseSensitive: false).hasMatch(lower)) {
        return 'I would like to request $lower.';
      }
    } else if (templateId == 'email_followup') {
      if (RegExp(r'^follow(?:ing)?\s+up\b', caseSensitive: false).hasMatch(bare)) {
        final rest = bare.replaceFirst(
          RegExp(r'^follow(?:ing)?\s+up\s*', caseSensitive: false),
          '',
        );
        return 'I am following up $rest.';
      }
    } else if (templateId == 'email_meeting') {
      if (RegExp(r'^(?:schedule|move|reschedule)\b', caseSensitive: false)
          .hasMatch(bare)) {
        final lowerFirst = bare[0].toLowerCase() + bare.substring(1);
        return 'I would like to $lowerFirst.';
      }
    } else if (templateId == 'email_job') {
      if (RegExp(r'^applying\s+for\b', caseSensitive: false).hasMatch(bare)) {
        return 'I am ${bare[0].toLowerCase()}${bare.substring(1)}.';
      }
    } else if (templateId == 'work_decline') {
      if (RegExp(r'^(?:unable|cannot|can\x27t|won\x27t)\b', caseSensitive: false)
          .hasMatch(bare)) {
        final lowerFirst = bare[0].toLowerCase() + bare.substring(1);
        return lowerFirst.startsWith('unable')
            ? 'I am $lowerFirst.'
            : 'I $lowerFirst.';
      }
    } else if (templateId == 'work_proposal') {
      if (RegExp(r'^(?:sharing|sending|attached)\b', caseSensitive: false)
          .hasMatch(bare)) {
        final lowerFirst = bare[0].toLowerCase() + bare.substring(1);
        return lowerFirst.startsWith('attached')
            ? 'Please find $lowerFirst.'
            : 'I am $lowerFirst.';
      }
    }

    return base;
  }

  /// Safely formats a sentence to follow `"let you know that "` or `"Unfortunately, "`
  /// without awkward mid-sentence capital letters (while preserving `"I"`, weekdays, and acronyms).
  static String _asEmbeddedThatClause(String sentence) {
    final s = sentence.trim();
    if (s.isEmpty) return s;
    final firstWord = s.split(RegExp(r'\s+')).first;
    final keepUpper = firstWord == 'I' ||
        firstWord.startsWith("I'") ||
        (firstWord.length >= 2 && firstWord == firstWord.toUpperCase()) ||
        RegExp(
          r'^(?:Monday|Tuesday|Wednesday|Thursday|Friday|Saturday|Sunday|January|February|March|April|May|June|July|August|September|October|November|December)\b',
        ).hasMatch(firstWord);
    if (keepUpper) return s;
    return s[0].toLowerCase() + s.substring(1);
  }
}
