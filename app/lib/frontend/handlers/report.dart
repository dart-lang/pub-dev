// Copyright (c) 2024, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';

import 'package:_pub_shared/data/account_api.dart';
import 'package:_pub_shared/data/package_api.dart';
import 'package:clock/clock.dart';
import 'package:pub_dev/admin/backend.dart';
import 'package:pub_dev/database/schema.dart';
import 'package:pub_dev/shared/configuration.dart';
import 'package:shelf/shelf.dart' as shelf;

import '../../account/backend.dart';
import '../../admin/models.dart';
import '../../frontend/handlers/cache_control.dart';
import '../../package/backend.dart';
import '../../publisher/backend.dart';
import '../../service/email/email_sender.dart';
import '../../service/email/email_templates.dart';
import '../../shared/datastore.dart';
import '../../shared/exceptions.dart';
import '../../shared/handlers.dart';
import '../request_context.dart';
import '../templates/report.dart';

/// Handles GET /report
Future<shelf.Response> reportPageHandler(shelf.Request request) async {
  final feedback = request.requestedUri.queryParameters['feedback'];
  if (feedback != null) {
    switch (feedback) {
      case 'report-submitted':
        return htmlResponse(
          renderReportFeedback(
            title: 'Report submitted',
            message: 'The report has been submitted successfully.',
          ),
        );
      case 'appeal-submitted':
        return htmlResponse(
          renderReportFeedback(
            title: 'Appeal submitted',
            message: 'The appeal has been submitted successfully.',
          ),
        );
    }
    return notFoundHandler(request);
  }

  final caseId = request.requestedUri.queryParameters['appeal'];
  final mc = await _loadAndVerifyCase(caseId);

  final subjectParam =
      request.requestedUri.queryParameters['subject'] ?? mc?.subject;
  InvalidInputException.checkNotNull(subjectParam, 'subject');
  final subject = ModerationSubject.tryParse(subjectParam!);
  InvalidInputException.check(subject != null, 'Invalid "subject" parameter.');
  await verifyModerationSubjectExists(subject!);
  if (mc != null) {
    await _verifyCaseSubject(mc, subject);
  }

  final url = request.requestedUri.queryParameters['url'];
  _verifyUrl(url);

  final kind = caseId == null ? 'report' : 'appeal';
  final onSuccessGotoUrl = request.requestedUri
      .replace(
        path: '/report',
        queryParameters: {'feedback': '$kind-submitted'},
      )
      .toString();

  return htmlResponse(
    renderReportPage(
      sessionData: requestContext.sessionData,
      subject: subject,
      url: url,
      caseId: caseId,
      onSuccessGotoUrl: onSuccessGotoUrl,
    ),
    headers: CacheControl.explicitlyPrivate.headers,
  );
}

/// Verifies the existence of the subject entity.
Future<void> verifyModerationSubjectExists(ModerationSubject? subject) async {
  final package = subject?.package;
  final version = subject?.version;
  if (package != null) {
    final p = await packageBackend.lookupPackageRow(package);
    if (p == null) {
      throw NotFoundException('Package "$package" does not exist.');
    }
    if (version != null) {
      final pv = await packageBackend.lookupPackageVersion(package, version);
      if (pv == null) {
        throw NotFoundException(
          'Package version "$package/$version" does not exist.',
        );
      }
    }
  }

  final publisherId = subject?.publisherId;
  if (publisherId != null) {
    final p = await publisherBackend.lookupPublisher(publisherId);
    if (p == null) {
      throw NotFoundException('Publisher "$publisherId" does not exist.');
    }
  }

  final email = subject?.email;
  if (email != null) {
    InvalidInputException.check(
      isValidEmail(email),
      '"$email" is not a valid email.',
    );

    // NOTE: We are not going to lookup and reject the requests based on the
    //       email address, as it would leak the existence of user accounts.
  }
}

void _verifyUrl(String? urlParam) {
  if (urlParam != null) {
    InvalidInputException.check(
      urlParam.startsWith(activeConfiguration.primarySiteUri.toString()),
      'Invalid "url" parameter.',
    );
    InvalidInputException.check(
      Uri.tryParse(urlParam) != null,
      'Invalid "url" parameter.',
    );
  }
}

Future<ModerationCaseRow?> _loadAndVerifyCase(String? caseId) async {
  if (caseId == null) {
    return null;
  }

  final mc = await adminBackend.lookupModerationCaseRow(caseId);
  if (mc == null) {
    throw NotFoundException.resource('case_id "$caseId"');
  }
  InvalidInputException.check(
    mc.status != ModerationStatus.pending,
    'The reported case is not closed yet.',
  );
  return mc;
}

Future<void> _verifyCaseSubject(
  ModerationCaseRow mc,
  ModerationSubject subject,
) async {
  final hasSubject =
      mc.subject == subject.fqn ||
      (await adminBackend.fetchModerationActionLogs(
        mc.caseId,
      )).any((e) => e.subject == subject.fqn);
  InvalidInputException.check(
    hasSubject,
    'The reported case has no resolution on subject "${subject.fqn}".',
  );
}

/// Handles POST /api/report
Future<Message> processReportPageHandler(
  shelf.Request request,
  ReportForm form,
) async {
  final now = clock.now().toUtc();
  final caseId = ModerationCase.generateCaseId(now: now);

  final isAuthenticated = requestContext.sessionData?.isAuthenticated ?? false;
  final user = isAuthenticated ? await requireAuthenticatedWebUser() : null;
  final userEmail = user?.email ?? form.email;

  if (!isAuthenticated) {
    InvalidInputException.check(
      userEmail != null && isValidEmail(userEmail),
      'Email is invalid or missing.',
    );
  } else {
    InvalidInputException.checkNull(form.email, 'email');
  }

  InvalidInputException.checkNotNull(form.subject, 'subject');
  final subject = ModerationSubject.tryParse(form.subject!);
  InvalidInputException.check(subject != null, 'Invalid subject.');
  await verifyModerationSubjectExists(subject!);

  _verifyUrl(form.url);
  final mc = await _loadAndVerifyCase(form.caseId);
  if (mc != null) {
    await _verifyCaseSubject(mc, subject);
  }

  InvalidInputException.checkStringLength(
    form.message,
    'message',
    minimum: 20,
    maximum: 8192,
  );

  final isAppeal = form.caseId != null;

  if (isAppeal) {
    final appealExists = await adminBackend.isModerationCaseAppealedByEmail(
      caseId: form.caseId!,
      email: userEmail!,
    );
    if (appealExists) {
      throw InvalidInputException(
        'You have previously appealed this incident, we are unable to accept another appeal.',
      );
    }
  }

  bool isSubjectOwner = false;
  if (user != null) {
    if (subject.isPackage) {
      final pkg = await packageBackend.lookupPackageRow(subject.package!);
      isSubjectOwner = await packageBackend.isPackageRowAdmin(
        pkg!,
        user.userId,
      );
    } else if (subject.isPublisher) {
      final p = await publisherBackend.lookupPublisher(subject.publisherId!);
      isSubjectOwner = await publisherBackend.isMemberAdmin(p!, user.userId);
    }
  }

  // If the email sending fails, we may have pending [ModerationCase] entities
  // in the datastore. These would be reviewed and processed manually.
  final newCase = await withRetryTransaction(dbService, (tx) async {
    final mc = ModerationCase.init(
      caseId: caseId,
      reporterEmail: userEmail!,
      source: ModerationSource.externalNotification,
      kind: isAppeal ? ModerationKind.appeal : ModerationKind.notification,
      status: ModerationStatus.pending,
      subject: subject.fqn,
      isSubjectOwner: isSubjectOwner,
      url: form.url,
      appealedCaseId: form.caseId,
    );
    tx.insert(mc);
    return mc;
  });
  await adminBackend.mirrorModerationCaseToSql(newCase);

  final kind = isAppeal ? 'appeal' : 'report';
  final kindLabel = isAppeal ? 'moderation appeal' : 'content policy violation';
  final bodyText = <String>[
    'New $kind received on ${now.toIso8601String().split('T').first}: $caseId',
    if (form.url != null) 'URL: ${form.url}',
    if (isAppeal) 'Appealed case ID: ${form.caseId}',
    if (!isAppeal) 'Violated policy: https://pub.dev/policy',
    'Subject: ${subject.fqn}',
    'Message:\n---\n${form.message}\n---',
    'This $kind will be processed by the moderation team.',
    // Tags matched by support_issue_greeter in Buganizer.
    isAppeal ? '[content-moderation-appeal]' : '[content-moderation-request]',
  ].join('\n\n');

  // Only thread appeals onto the original report ticket when the appellant is
  // the original reporter. Third-party content-owner appeals open a separate
  // Moderation ticket so Buganizer Expanded Access never exposes the original
  // reporter's identity or report to the reported content owner.
  final isReporterAppeal =
      mc != null && mc.reporterEmail.toLowerCase() == userEmail!.toLowerCase();
  await emailSender.sendMessage(
    createReportPageAdminEmail(
      caseId: caseId,
      kindLabel: kindLabel,
      userEmail: userEmail!,
      bodyText: bodyText,
      inReplyToLocalMessageId: isReporterAppeal ? mc.caseId : null,
    ),
  );

  return Message(message: 'The $kind was submitted successfully.');
}
