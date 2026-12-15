// Copyright (c) 2018, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:pub_dev/service/email/email_templates.dart';
import 'package:test/test.dart';

void main() {
  final validUserParts = <String>['a', '1', 'john.doe', "o'hara"];
  final invalidUserParts = <String>['..'];
  final allUserParts = <String>[...validUserParts, ...invalidUserParts];

  final validDomainParts = <String>[
    '1.com',
    'example.com',
    'a-b.cd',
    'a--b.home',
    'a.b.c.d',
  ];
  final invalidDomainParts = <String>[
    '.',
    '..',
    ',',
    '-.com',
    '-example.com',
    'example-.com',
    '"example.com"',
    '"example.com',
    'example.com"',
    "'example.com'",
    "'example.com",
    "example.com'",
    // Technically valid, but we don't want to allow IPv4 or IPv6 addresses.
    '127.0.0.1',
    '::1',
    '2001:0db8:85a3:0000:0000:8a2e:0370:7334',
  ];
  final allDomainParts = <String>[...validDomainParts, ...invalidDomainParts];

  final acceptedEmails = <String>[];
  final rejectedEmails = <String>[];
  for (final user in validUserParts) {
    for (final domain in validDomainParts) {
      acceptedEmails.add('$user@$domain');
      rejectedEmails.add('MAILTO:$user@$domain');
      rejectedEmails.add('$user@@$domain');
      rejectedEmails.add('$user$domain');
    }
    for (final domain in invalidDomainParts) {
      rejectedEmails.add('$user@$domain');
    }
  }
  for (final user in invalidUserParts) {
    for (final domain in validDomainParts) {
      rejectedEmails.add('$user@$domain');
    }
    for (final domain in invalidDomainParts) {
      rejectedEmails.add('$user@$domain');
    }
  }
  for (final user in allUserParts) {
    rejectedEmails.add('$user');
    rejectedEmails.add('$user@');
    rejectedEmails.add('@$user');
  }
  for (final domain in allDomainParts) {
    rejectedEmails.add('$domain');
    rejectedEmails.add('$domain@');
    rejectedEmails.add('@$domain');
  }

  group('isValidEmail', () {
    test('accepted e-mail', () {
      for (final email in acceptedEmails) {
        final isValid = isValidEmail(email);
        // better test failure report with this hack
        expect(isValid ? email : null, email);
      }

      // verify that we have accepted emails
      expect(acceptedEmails, hasLength(20));
    });

    test('rejected e-mail', () {
      for (final email in rejectedEmails) {
        final isValid = isValidEmail(email);
        // better test failure report with this hack
        expect(isValid ? null : email, email);
      }

      // verify that we have rejected emails
      expect(rejectedEmails, hasLength(215));
    });

    test('reject multiple addresses', () {
      expect(isValidEmail('abc@example.com,efg@example.com'), false);
      expect(isValidEmail('abc@example.com;efg@example.com'), false);
      expect(isValidEmail('abc@example.com@efg.example.com'), false);
    });

    test('reject invalid prefixes', () {
      expect(isValidEmail('user:abc@example.com'), false);
      expect(isValidEmail('foo<abc@example.com'), false);
      expect(isValidEmail('foo>abc@example.com'), false);
      expect(isValidEmail('"foo"abc@example.com'), false);
      expect(isValidEmail('éabc@example.com'), false);
    });
  });

  group('EmailAddress format', () {
    test('email only', () {
      expect(
        EmailAddress('john.doe@example.com').toString(),
        'john.doe@example.com',
      );
    });

    test('composite', () {
      expect(
        EmailAddress('john.doe@example.com', name: 'John Doe').toString(),
        'John Doe <john.doe@example.com>',
      );
    });
  });

  group('reflowByteText', () {
    test('small text', () {
      expect(reflowBodyText(''), '');
      expect(reflowBodyText('a'), 'a');
      expect(reflowBodyText('a b c'), 'a b c');
      expect(reflowBodyText('a\nb\nc'), 'a\nb\nc');
    });

    test('empty lines', () {
      expect(
        reflowBodyText('line 1\n\nline 2\n\n\nline 3'),
        'line 1\n\nline 2\n\n\nline 3',
      );
    });

    test('long line', () {
      expect(
        reflowBodyText(
          'line 0\nabc def ghi jkl mno pqr stu vwx yz0 123 456 789 abc def ghi jkl '
          'mno pqr stu vwx yz0 123 456 789 abc def ghi jkl mno pqr stu vwx '
          'yz0 123 456 789 abc def ghi jkl mno pqr stu vwx yz0 123 456 789\nline 2',
        ),
        'line 0\n'
        'abc def ghi jkl mno pqr stu vwx yz0 123 456 789 abc def ghi jkl mno pqr\n'
        'stu vwx yz0 123 456 789 abc def ghi jkl mno pqr stu vwx yz0 123 456 789\n'
        'abc def ghi jkl mno pqr stu vwx yz0 123 456 789\n'
        'line 2',
      );
    });

    test('long word', () {
      expect(
        reflowBodyText(
          'sdhfbdskhfgbdfhgbdgdfgkdhsfvdkhfvddhjfbgkdhjfbgsdkhjfbgksdjhfgbdskfhgb',
        ),
        'sdhfbdskhfgbdfhgbdgdfgkdhsfvdkhfvddhjfbgkdhjfbgsdkhjfbgksdjhfgbdskfhgb',
      );
      expect(
        reflowBodyText(
          'abcdefg sdhfbdskhfgbdfhgbdgdfgkdhsfvdkhfvddhjfbgkdhjfbgsdkhjfbgksdjhfgbdskfhgb',
        ),
        'abcdefg sdhfbdskhfgbdfhgbdgdfgkdhsfvdkhfvddhjfbgkdhjfbgsdkhjfbgksdjhfgbdskfhgb',
      );
      expect(
        reflowBodyText(
          'abcdefg sdhfbdskhfgbdfhgbdgdfgkdhsfvdkhfvddhjfbgkdhjfbgsdkhjfbgksdjhfgbdskfhgb abcdefg',
        ),
        'abcdefg sdhfbdskhfgbdfhgbdgdfgkdhsfvdkhfvddhjfbgkdhjfbgsdkhjfbgksdjhfgbdskfhgb\n'
        'abcdefg',
      );
    });
  });

  group('Package uploaded email', () {
    test('2 uploaders', () {
      final message = createPackageUploadedEmail(
        packageName: 'pkg_foo',
        packageVersion: '1.0.0',
        displayId: 'uploader@example.com',
        authorizedUploaders: [
          EmailAddress(name: 'Joe', 'joe@example.com'),
          EmailAddress('uploader@example.com'),
        ],
        uploadMessages: [],
      );
      expect(message.from.toString(), contains('@pub.dev'));
      expect(message.recipients.map((e) => e.toString()).toList(), [
        'Joe <joe@example.com>',
        'uploader@example.com',
      ]);
      expect(message.subject, contains('pkg_foo'));
      expect(message.subject, contains('1.0.0'));
      expect(message.bodyText, contains('pkg_foo'));
      expect(message.bodyText, contains('1.0.0'));
      expect(message.bodyText, contains('uploader@example.com'));
      expect(
        message.bodyText,
        contains('https://pub.dev/packages/pkg_foo/versions/1.0.0'),
      );
      expect(
        message.bodyHtml,
        contains(
          '<a href="https://pub.dev/packages/pkg_foo/versions/1.0.0">https://pub.dev/packages/pkg_foo/versions/1.0.0</a>',
        ),
      );
    });

    test('with changelog', () {
      final message = createPackageUploadedEmail(
        packageName: 'pkg_foo',
        packageVersion: '1.0.0',
        displayId: 'uploader@example.com',
        authorizedUploaders: [
          EmailAddress(name: 'Joe', 'joe@example.com'),
          EmailAddress('uploader@example.com'),
        ],
        uploadMessages: [],
        changelogExcerpt: 'changelog `<content>`',
      );
      expect(
        message.bodyText,
        contains('Excerpt of the changelog:\n```\nchangelog `<content>`\n```'),
      );
      expect(message.bodyHtml, contains('Excerpt of the changelog:<br/>\n'));

      // Verify correct escaping of content
      expect(
        message.bodyHtml,
        contains('<code>changelog `&lt;content&gt;`</code>'),
      );

      // Verify no block elements inside paragraph tags (e.g. <p><div>)
      expect(message.bodyHtml, isNot(contains('<p><div')));
      expect(message.bodyHtml, isNot(matches(RegExp(r'<p>\s*<div'))));
    });

    test('with GitHub Actions details', () {
      final message = createPackageUploadedEmail(
        packageName: 'pkg_foo',
        packageVersion: '1.0.0',
        displayId: 'service:github-actions',
        authorizedUploaders: [EmailAddress('uploader@example.com')],
        uploadMessages: [],
        githubRepository: 'dart-lang/browser_launcher',
        githubCommitSha: 'a1b2c3d4e5f67890123456789012345678901234',
        githubRunId: '123456789',
        githubRef: 'refs/tags/1.0.0',
        githubActor: 'octocat',
      );
      expect(
        message.bodyText,
        contains(
          'GitHub Actions details:\n'
          '- Repository: https://github.com/dart-lang/browser_launcher\n'
          '- Tag: https://github.com/dart-lang/browser_launcher/releases/tag/1.0.0\n'
          '- Commit: https://github.com/dart-lang/browser_launcher/commit/a1b2c3d4e5f67890123456789012345678901234\n'
          '- Action run: https://github.com/dart-lang/browser_launcher/actions/runs/123456789\n'
          '- Triggered by: https://github.com/octocat',
        ),
      );
      expect(
        message.bodyHtml,
        contains(
          'GitHub Actions details:<br/>\n'
          '- Repository: <a href="https://github.com/dart-lang/browser_launcher">dart-lang&#47;browser_launcher</a><br/>\n'
          '- Tag: <a href="https://github.com/dart-lang/browser_launcher/releases/tag/1.0.0"><code>1.0.0</code></a><br/>\n'
          '- Commit: <a href="https://github.com/dart-lang/browser_launcher/commit/a1b2c3d4e5f67890123456789012345678901234"><code>a1b2c3d4e5f67890123456789012345678901234</code></a><br/>\n'
          '- Action run: <a href="https://github.com/dart-lang/browser_launcher/actions/runs/123456789">#123456789</a><br/>\n'
          '- Triggered by: <a href="https://github.com/octocat">@octocat</a>',
        ),
      );
    });

    test('with GitHub Actions details on branch', () {
      final message = createPackageUploadedEmail(
        packageName: 'pkg_foo',
        packageVersion: '1.0.0',
        displayId: 'service:github-actions',
        authorizedUploaders: [EmailAddress('uploader@example.com')],
        uploadMessages: [],
        githubRepository: 'dart-lang/browser_launcher',
        githubCommitSha: 'a1b2c3d4e5f67890123456789012345678901234',
        githubRunId: '123456789',
        githubRef: 'refs/heads/main',
      );
      expect(
        message.bodyText,
        contains(
          'GitHub Actions details:\n'
          '- Repository: https://github.com/dart-lang/browser_launcher\n'
          '- Branch: https://github.com/dart-lang/browser_launcher/tree/main\n'
          '- Commit: https://github.com/dart-lang/browser_launcher/commit/a1b2c3d4e5f67890123456789012345678901234\n'
          '- Action run: https://github.com/dart-lang/browser_launcher/actions/runs/123456789',
        ),
      );
      expect(
        message.bodyHtml,
        contains(
          'GitHub Actions details:<br/>\n'
          '- Repository: <a href="https://github.com/dart-lang/browser_launcher">dart-lang&#47;browser_launcher</a><br/>\n'
          '- Branch: <a href="https://github.com/dart-lang/browser_launcher/tree/main"><code>main</code></a><br/>\n'
          '- Commit: <a href="https://github.com/dart-lang/browser_launcher/commit/a1b2c3d4e5f67890123456789012345678901234"><code>a1b2c3d4e5f67890123456789012345678901234</code></a><br/>\n'
          '- Action run: <a href="https://github.com/dart-lang/browser_launcher/actions/runs/123456789">#123456789</a>',
        ),
      );
    });

    test('with GitHub Actions details (without commit sha)', () {
      final message = createPackageUploadedEmail(
        packageName: 'pkg_foo',
        packageVersion: '1.0.0',
        displayId: 'service:github-actions',
        authorizedUploaders: [EmailAddress('uploader@example.com')],
        uploadMessages: [],
        githubRepository: 'dart-lang/browser_launcher',
        githubRunId: '123456789',
      );
      expect(
        message.bodyText,
        contains(
          'GitHub Actions details:\n'
          '- Repository: https://github.com/dart-lang/browser_launcher\n'
          '- Action run: https://github.com/dart-lang/browser_launcher/actions/runs/123456789',
        ),
      );
      expect(message.bodyText, isNot(contains('- Commit:')));
      expect(
        message.bodyHtml,
        contains(
          'GitHub Actions details:<br/>\n'
          '- Repository: <a href="https://github.com/dart-lang/browser_launcher">dart-lang&#47;browser_launcher</a><br/>\n'
          '- Action run: <a href="https://github.com/dart-lang/browser_launcher/actions/runs/123456789">#123456789</a>',
        ),
      );
      expect(message.bodyHtml, isNot(contains('- Commit:')));
    });

    test('with GitHub Actions details (bot actor)', () {
      final message = createPackageUploadedEmail(
        packageName: 'pkg_foo',
        packageVersion: '1.0.0',
        displayId: 'service:github-actions',
        authorizedUploaders: [EmailAddress('uploader@example.com')],
        uploadMessages: [],
        githubRepository: 'dart-lang/browser_launcher',
        githubCommitSha: 'a1b2c3d4e5f67890123456789012345678901234',
        githubRunId: '123456789',
        githubRef: 'refs/tags/1.0.0',
        githubActor: 'github-actions[bot]',
      );
      expect(
        message.bodyText,
        contains(
          'GitHub Actions details:\n'
          '- Repository: https://github.com/dart-lang/browser_launcher\n'
          '- Tag: https://github.com/dart-lang/browser_launcher/releases/tag/1.0.0\n'
          '- Commit: https://github.com/dart-lang/browser_launcher/commit/a1b2c3d4e5f67890123456789012345678901234\n'
          '- Action run: https://github.com/dart-lang/browser_launcher/actions/runs/123456789\n'
          '- Triggered by: @github-actions[bot]',
        ),
      );
      expect(
        message.bodyHtml,
        contains(
          'GitHub Actions details:<br/>\n'
          '- Repository: <a href="https://github.com/dart-lang/browser_launcher">dart-lang&#47;browser_launcher</a><br/>\n'
          '- Tag: <a href="https://github.com/dart-lang/browser_launcher/releases/tag/1.0.0"><code>1.0.0</code></a><br/>\n'
          '- Commit: <a href="https://github.com/dart-lang/browser_launcher/commit/a1b2c3d4e5f67890123456789012345678901234"><code>a1b2c3d4e5f67890123456789012345678901234</code></a><br/>\n'
          '- Action run: <a href="https://github.com/dart-lang/browser_launcher/actions/runs/123456789">#123456789</a><br/>\n'
          '- Triggered by: @github-actions[bot]',
        ),
      );
    });

    test('escapes interpolated HTML and href attributes', () {
      final message = createPackageUploadedEmail(
        packageName: 'pkg_foo',
        packageVersion: '1.0.0',
        displayId: 'user<b>@example.com',
        authorizedUploaders: [EmailAddress('uploader@example.com')],
        uploadMessages: ['Note: <tag> & "quoted"'],
        githubRepository: 'dart-lang/browser_launcher',
        githubRef: 'refs/heads/a&b',
      );
      expect(message.bodyHtml, contains('user&lt;b&gt;@example.com'));
      expect(
        message.bodyHtml,
        contains('<p>Note: &lt;tag&gt; &amp; "quoted"</p>'),
      );
      expect(
        message.bodyHtml,
        contains(
          '<a href="https://github.com/dart-lang/browser_launcher/tree/a&amp;b">',
        ),
      );
    });
  });

  group('Default bodyHtml escaping', () {
    test('escapes HTML markup in default bodyHtml and preserves URLs', () {
      final message = EmailMessage(
        EmailAddress('noreply@pub.dev'),
        [EmailAddress('recipient@example.com')],
        'Subject',
        'Hello <a href="https://example.com">click</a> & "quote"\n'
            'See https://pub.dev/consent?id=abc',
      );
      expect(
        message.bodyText,
        'Hello <a href="https://example.com">click</a> & "quote"\n'
        'See https://pub.dev/consent?id=abc',
      );
      expect(
        message.bodyHtml,
        'Hello &lt;a href="https://example.com"&gt;click&lt;/a&gt; &amp; "quote"<br/>'
        'See https://pub.dev/consent?id=abc',
      );
    });

    test('createReportPageAdminEmail escapes report body in bodyHtml', () {
      final message = createReportPageAdminEmail(
        caseId: '20261214-000000000000',
        kindLabel: 'content policy violation',
        userEmail: 'reporter@example.com',
        bodyText: 'Message:\n<img src="https://example.com/x"> & <b>bold</b>',
      );
      expect(
        message.bodyHtml,
        'Message:<br/>'
        '&lt;img src="https://example.com/x"&gt; &amp; &lt;b&gt;bold&lt;/b&gt;',
      );
    });
  });
}
