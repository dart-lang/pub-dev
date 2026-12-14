// Copyright (c) 2018, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:convert';
import 'dart:io';

import '../../shared/urls.dart';

const _invitesAtPubDev = 'invites@pub.dev';
const _noreplyAtPubDev = 'noreply@pub.dev';
const _elementEscape = HtmlEscape(HtmlEscapeMode.element);
const _attributeEscape = HtmlEscape(HtmlEscapeMode.attribute);
final _lenientEmailRegExp = RegExp(r'^\S+@\S+\.\S+$');

/// Strict regular expression used in <input type="email" />
/// https://html.spec.whatwg.org/multipage/input.html#valid-e-mail-address
final _strictEmailRegExp = RegExp(
  r'''[a-zA-Z0-9.!#$%&'*+\/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)*$''',
);

/// Matches the local part of the email's message-id field, with relaxed rules:
/// - checks that only valid characters are present
/// - checks for minimum and maximum length
final _messageIdLocalPartRegExp = RegExp(r'^[0-9a-zA-Z\-]{19,36}$');

final _invitesFrom = EmailAddress(
  _invitesAtPubDev,
  name: 'Dart package site invites',
);

final _notificationsFrom = EmailAddress(
  _noreplyAtPubDev,
  name: 'Dart package site notifications',
);

String _footer(String action) {
  return '''If you have any concerns about this $action, contact support@pub.dev

Thanks for your contributions to the Dart community!

With appreciation, the Dart package site admin''';
}

String _changeLogDiv(String excerpt) =>
    '''
Excerpt of the changelog:<br/>
<div style="background-color: #f6f8fa; border-radius: 0.25rem; padding: 1rem; overflow: auto; border: 1px solid #d0d7de; margin: 1rem 0;">
  <pre style="margin: 0; font-family: 'Courier New', Courier, monospace; line-height: 1.5; color: #24292f;"><code>${htmlEscape.convert(excerpt)}</code></pre>
</div>''';

/// Represents a parsed email address.
class EmailAddress {
  final String email;
  final String? name;

  EmailAddress(this.email, {this.name});

  @override
  String toString() {
    return name == null ? email : '$name <$email>';
  }
}

/// Checks the minimal accepted format for an email.
///
/// This function only disallows the most obvious non-email strings.
/// It still allows strings that aren't legal email  addresses.
///
/// Known use cases:
/// - Parsing e-mail field in `pubspec.yaml`.
/// - Checking that the response from the OAuth provider is not garbage.
/// - Internal integrity check for the most obvious failures.
bool looksLikeEmail(String? email) {
  if (email == null) return false;
  if (email.length < 5) return false;
  if (email.contains('..')) return false;
  final lc = email.toLowerCase();
  if (lc.startsWith('mailto:') ||
      lc.startsWith('http:') ||
      lc.startsWith('https:')) {
    return false;
  }
  return _lenientEmailRegExp.hasMatch(email);
}

/// Checks the email with strict match patterns.
///
/// Known use cases:
/// - Inviting new uploader (before sending out e-mail).
/// - Inviting a new member for the publisher (before sending out e-mail).
/// - Updating the publisher's contact e-mail (before sending out e-mail).
bool isValidEmail(String email) {
  // quick surface check
  if (!looksLikeEmail(email)) return false;

  // strict pattern check
  if (!_strictEmailRegExp.hasMatch(email)) return false;

  // also reject commas
  if (email.contains(',')) return false;

  // checking for IPv4 or IPv6 addresses
  var isInternetAddress = false;
  try {
    InternetAddress(email.split('@').last);
    isInternetAddress = true;
  } catch (_) {
    // ignore
  }
  return !isInternetAddress;
}

/// Represents an email message the site will send.
class EmailMessage {
  /// The local part of the `Message-ID` SMTP header.
  ///
  /// [localMessageId] is not required while in the message construction phase,
  /// but a must have when sending out the actual email. `EmailSender`
  /// implementation must call [verifyLocalMessageIds] before accepting the email
  /// for delivery.
  final String? localMessageId;

  /// The local part of a previous email sent by pub.dev, and to which the current
  /// email is a reply-to. This will become the local part of the `In-Reply-To` and
  /// the `References` SMTP headers.
  final String? inReplyToLocalMessageId;

  final EmailAddress from;
  final List<EmailAddress> recipients;
  final List<EmailAddress> ccRecipients;
  final String subject;
  final String bodyText;
  final String bodyHtml;
  final List<String> replyTos;

  EmailMessage(
    this.from,
    this.recipients,
    this.subject,
    String bodyText, {
    String? bodyHtml,
    this.inReplyToLocalMessageId,
    this.localMessageId,
    this.ccRecipients = const <EmailAddress>[],
    this.replyTos = const <String>[],
  }) : bodyText = reflowBodyText(bodyText),
       bodyHtml =
           bodyHtml ??
           _elementEscape
               .convert(reflowBodyText(bodyText))
               .replaceAll('\n', '<br/>');

  /// Throws [ArgumentError] if the [localMessageId] or the
  /// [inReplyToLocalMessageId] field doesn't look like an approved ID.
  ///
  /// TODO: double-check that we follow https://www.jwz.org/doc/mid.html
  void verifyLocalMessageIds() {
    void verifyId(String? id) {
      if (id != null && !_messageIdLocalPartRegExp.hasMatch(id)) {
        throw ArgumentError('Invalid message-id local part: `$id`');
      }
    }

    if (localMessageId == null) {
      throw ArgumentError('`localMessageId` must be initialized.');
    }
    verifyId(localMessageId);
    verifyId(inReplyToLocalMessageId);
  }

  Map<String, Object?> toJson() {
    return {
      if (localMessageId != null) 'localMessageId': localMessageId,
      'from': from.email,
      'recipients': recipients.map((e) => e.email).toList(),
      'ccRecipients': ccRecipients.map((e) => e.email).toList(),
      'subject': subject,
      'bodyText': bodyText,
      'bodyHtml': bodyHtml,
      if (replyTos.isNotEmpty) 'replyTos': replyTos,
    };
  }

  late final debugInfo = [
    'Message-ID:$localMessageId@pub.dev',
    '($subject)',
    'from $from',
    'to ${recipients.join(', ')}',
    if (ccRecipients.isNotEmpty) 'cc ${ccRecipients.join(', ')}',
  ].join(' ');
}

/// Parses the body text and splits the [input] paragraphs to [lineLength]
/// character long lines.
String reflowBodyText(String input, {int lineLength = 72}) {
  Iterable<String> reflowLine(String line) sync* {
    if (line.isEmpty) {
      yield line;
      return;
    }
    while (line.length > lineLength) {
      int firstSpace = line.lastIndexOf(' ', lineLength);
      if (firstSpace < 20) {
        firstSpace = line.indexOf(' ', lineLength);
      }
      if (firstSpace != -1) {
        yield line.substring(0, firstSpace);
        line = line.substring(firstSpace).trim();
      } else {
        yield line;
        return;
      }
    }
    if (line.isNotEmpty) {
      yield line;
    }
  }

  return input.split('\n').expand(reflowLine).join('\n');
}

/// Creates the [EmailMessage] that we be sent on new package upload.
EmailMessage createPackageUploadedEmail({
  required String packageName,
  required String packageVersion,
  required String displayId,
  required List<EmailAddress> authorizedUploaders,
  required List<String> uploadMessages,
  String? changelogExcerpt,
  String? githubRepository,
  String? githubCommitSha,
  String? githubRunId,
  String? githubRef,
  String? githubRefType,
  String? githubActor,
}) {
  final url = pkgPageUrl(
    packageName,
    version: packageVersion,
    includeHost: true,
  );
  final subject = 'Package uploaded: $packageName $packageVersion';

  String? githubInfoText;
  String? githubInfoHtml;
  if (githubRepository != null) {
    final commitSha = githubCommitSha;
    final runId = githubRunId;
    final repoUri = githubRepositoryUrl(githubRepository);
    final commitUri = commitSha != null
        ? githubCommitUrl(repository: githubRepository, commit: commitSha)
        : null;
    final runUri = runId != null
        ? githubWorkflowRunUrl(repository: githubRepository, runId: runId)
        : null;
    final ref = githubRef;
    String? refLabel;
    String? refValue;
    Uri? refUri;
    if (ref != null) {
      if (ref.startsWith('refs/tags/')) {
        refLabel = 'Tag';
        refValue = ref.substring('refs/tags/'.length);
      } else if (ref.startsWith('refs/heads/')) {
        refLabel = 'Branch';
        refValue = ref.substring('refs/heads/'.length);
      } else if (githubRefType == 'tag') {
        refLabel = 'Tag';
        refValue = ref;
      } else if (githubRefType == 'branch') {
        refLabel = 'Branch';
        refValue = ref;
      } else {
        refLabel = 'Ref';
        refValue = ref;
      }
      refUri = githubRefUrl(
        repository: githubRepository,
        ref: ref,
        refType: githubRefType,
      );
    }
    final actor = githubActor;
    final actorUri = actor != null ? githubUserUrl(actor) : null;

    final textLines = <String>[
      'GitHub Actions details:',
      '- Repository: $repoUri',
      if (refLabel != null && refUri != null) '- $refLabel: $refUri',
      if (commitUri != null) '- Commit: $commitUri',
      if (runUri != null) '- Action run: $runUri',
      if (actor != null)
        actorUri != null
            ? '- Triggered by: $actorUri'
            : '- Triggered by: @$actor',
    ];
    githubInfoText = textLines.join('\n');

    final htmlLines = <String>[
      'GitHub Actions details:',
      '- Repository: <a href="${_attributeEscape.convert(repoUri.toString())}">${htmlEscape.convert(githubRepository)}</a>',
      if (refLabel != null && refValue != null && refUri != null)
        '- $refLabel: <a href="${_attributeEscape.convert(refUri.toString())}"><code>${htmlEscape.convert(refValue)}</code></a>',
      if (commitUri != null && commitSha != null)
        '- Commit: <a href="${_attributeEscape.convert(commitUri.toString())}"><code>${htmlEscape.convert(commitSha)}</code></a>',
      if (runUri != null && runId != null)
        '- Action run: <a href="${_attributeEscape.convert(runUri.toString())}">#${htmlEscape.convert(runId)}</a>',
      if (actor != null)
        actorUri != null
            ? '- Triggered by: <a href="${_attributeEscape.convert(actorUri.toString())}">@${htmlEscape.convert(actor)}</a>'
            : '- Triggered by: @${htmlEscape.convert(actor)}',
    ];
    githubInfoHtml = htmlLines.join('<br/>\n');
  }

  final paragraphs = [
    'Dear package maintainer,',
    '$displayId has published a new version ($packageVersion) of the $packageName package to the Dart package site ($primaryHost).',
    if (githubInfoText != null) githubInfoText,
    'For details, go to $url',
    ...uploadMessages,
    if (changelogExcerpt != null)
      'Excerpt of the changelog:\n```\n$changelogExcerpt\n```',
    _footer('package'),
  ];

  final htmlParagraphs = [
    'Dear package maintainer,',
    '${_elementEscape.convert(displayId)} has published a new version '
        '(${_elementEscape.convert(packageVersion)}) of the '
        '${_elementEscape.convert(packageName)} package to the Dart package '
        'site (${_elementEscape.convert(primaryHost)}).',
    if (githubInfoHtml != null) githubInfoHtml,
    'For details, go to <a href="${_attributeEscape.convert(url)}">${_elementEscape.convert(url)}</a>',
    ...uploadMessages.map(_elementEscape.convert),
  ];

  final bodyHtmlBuffer = StringBuffer();
  for (final p in htmlParagraphs) {
    bodyHtmlBuffer.writeln('<p>$p</p>');
  }
  if (changelogExcerpt != null) {
    bodyHtmlBuffer.writeln(_changeLogDiv(changelogExcerpt));
  }
  bodyHtmlBuffer.writeln(
    '<p>${_footer('package').replaceAll('\n', '<br/>\n')}</p>',
  );

  return EmailMessage(
    _notificationsFrom,
    authorizedUploaders,
    subject,
    paragraphs.join('\n\n'),
    bodyHtml: bodyHtmlBuffer.toString(),
  );
}

/// Creates the [EmailMessage] that will be sent to users about new invitations
/// they need to confirm.
EmailMessage createInviteEmail({
  required String invitedEmail,
  required String subject,
  required String inviteText,
  required String consentUrl,
}) {
  final bodyText =
      '''Dear Dart developer,

$inviteText

To accept this invitation, visit the following URL:
$consentUrl

If you don’t want to accept it, simply ignore this email.

${_footer('invitation')}
''';
  return EmailMessage(
    _invitesFrom,
    [EmailAddress(invitedEmail)],
    subject,
    bodyText,
  );
}

/// Creates the [EmailMessage] that we be sent on package transfer to a new publisher.
EmailMessage createPackageTransferEmail({
  required String packageName,
  required String activeUserEmail,
  required String? oldPublisherId,
  required String newPublisherId,
  required List<EmailAddress> authorizedAdmins,
}) {
  final url = pkgPageUrl(packageName, includeHost: true);
  final subject = 'Package transferred: $packageName to $newPublisherId';
  final actionLine = [
    activeUserEmail,
    'has transferred the $packageName package',
    if (oldPublisherId != null) 'from the publisher $oldPublisherId',
    'to the publisher $newPublisherId.',
  ].join(' ');
  final bodyText =
      '''Dear package maintainer,  

$actionLine

For details, go to $url

${_footer('transfer')}
''';

  return EmailMessage(_notificationsFrom, authorizedAdmins, subject, bodyText);
}

/// Creates the report page [EmailMessage] that we be sent to pub dev admins.
EmailMessage createReportPageAdminEmail({
  required String caseId,

  /// `content report` or `moderation appeal`
  required String kindLabel,
  required String userEmail,
  required String bodyText,
}) {
  return EmailMessage(
    _notificationsFrom,
    [EmailAddress('support@pub.dev')],
    'pub.dev $kindLabel: $caseId',
    bodyText,
    localMessageId: caseId,
    ccRecipients: [EmailAddress(userEmail)],
  );
}

String _plainTextToEscapedHtml(String bodyText) => const HtmlEscape(
  HtmlEscapeMode.element,
).convert(reflowBodyText(bodyText)).replaceAll('\n', '<br/>');

/// Creates the [EmailMessage] sent to `support@pub.dev` (CCing the requester)
/// when a package administrator submits a deletion request.
EmailMessage createPackageDeletionRequestSupportEmail({
  required String requestId,
  required String packageName,
  required String requesterEmail,
  required String bodyText,
}) {
  return EmailMessage(
    _notificationsFrom,
    [EmailAddress('support@pub.dev')],
    'pub.dev package deletion request: $packageName ($requestId)',
    bodyText,
    bodyHtml: _plainTextToEscapedHtml(bodyText),
    localMessageId: requestId,
    ccRecipients: [EmailAddress(requesterEmail)],
    replyTos: const ['support@pub.dev'],
  );
}

/// Creates the notification [EmailMessage] sent to other administrators of
/// [packageName] when a deletion request is submitted.
///
/// Omits the requester's free-text reason to avoid echoing potentially
/// sensitive details such as leaked credentials.
EmailMessage createPackageDeletionRequestAdminNoticeEmail({
  required String requestId,
  required String packageName,
  required List<String>? versions,
  required String requesterEmail,
  required String reasonCategoryLabel,
  required List<EmailAddress> otherAdmins,
}) {
  final adminUrl =
      '${pkgAdminUrl(packageName, includeHost: true)}#request-deletion';
  final target = versions == null
      ? 'the entire $packageName package'
      : 'the following version(s) of $packageName: ${versions.join(', ')}';
  final bodyText =
      '''Dear package maintainer,

$requesterEmail has submitted a deletion request ($requestId) for $target.

Category: $reasonCategoryLabel

This request is pending review by the pub.dev support team. Any administrator of $packageName can review or withdraw the request before it is processed:
$adminUrl

If you did not expect this request, withdraw it at the link above and contact support@pub.dev.

${_footer('deletion request')}
''';
  return EmailMessage(
    _notificationsFrom,
    otherAdmins,
    'Deletion requested for package $packageName',
    bodyText,
    bodyHtml: _plainTextToEscapedHtml(bodyText),
  );
}

/// Creates the threaded reply [EmailMessage] sent to `support@pub.dev` when a
/// pending package deletion request is withdrawn.
EmailMessage createPackageDeletionRequestWithdrawnEmail({
  required String messageId,
  required String requestId,
  required String packageName,
  required List<String>? versions,
  required String withdrawnByEmail,
}) {
  final target = versions == null
      ? 'the entire package'
      : 'version(s): ${versions.join(', ')}';
  final bodyText =
      '''Deletion request $requestId for package $packageName ($target) was withdrawn by $withdrawnByEmail.

No deletion action should be taken for this request.

[package-deletion-request]
''';
  return EmailMessage(
    _notificationsFrom,
    [EmailAddress('support@pub.dev')],
    'Re: pub.dev package deletion request: $packageName ($requestId)',
    bodyText,
    bodyHtml: _plainTextToEscapedHtml(bodyText),
    localMessageId: messageId,
    inReplyToLocalMessageId: requestId,
    ccRecipients: [EmailAddress(withdrawnByEmail)],
    replyTos: const ['support@pub.dev'],
  );
}
