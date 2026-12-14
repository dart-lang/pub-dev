// Copyright (c) 2021, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:_pub_shared/data/package_api.dart';
import 'package:clock/clock.dart';

import '../../../../database/schema.dart';
import '../../../../package/deletion_request_backend.dart';
import '../../../../shared/urls.dart' as urls;
import '../../../../shared/utils.dart' show shortDateFormat;
import '../../../dom/dom.dart' as d;
import '../../../dom/material.dart' as material;
import '../shared/toc.dart';

/// Creates the package admin page content.
d.Node packageAdminPageNode({
  required PackageRow package,
  required List<String> userPublishers,
  required List<String> uploaderEmails,
  required List<String> retractableVersions,
  required List<String> retractedVersions,
  required List<PackageDeletionVersionOption> deletionVersions,
  required int totalVisibleVersions,
  PendingPackageDeletionRequestView? pendingDeletionRequest,
}) {
  final pkgHasPublisher = package.publisherId != null;
  return d.fragment([
    renderToc([
      TocNode('Ownership', href: '#ownership'),
      TocNode(
        'Options',
        href: '#options',
        children: [
          TocNode('Discontinued', href: '#discontinued'),
          TocNode('Unlisted', href: '#unlisted'),
        ],
      ),
      TocNode(
        'Publishing',
        href: '#publishing',
        children: [
          TocNode('Manual publishing', href: '#manual-publishing'),
          TocNode(
            'Automated publishing',
            href: '#automated-publishing',
            children: [
              TocNode('GitHub Actions', href: '#github-actions'),
              TocNode(
                'Google Cloud Service account',
                href: '#google-cloud-service-account',
              ),
            ],
          ),
          TocNode('Version retraction', href: '#version-retraction'),
        ],
      ),
      TocNode('Request deletion', href: '#request-deletion'),
    ]),
    d.a(name: 'ownership'),
    d.h2(text: 'Package ownership'),
    d.div(
      children: [
        if (!pkgHasPublisher) ...[
          d.markdown(
            'You can transfer this package to a verified publisher if you are a member of the publisher. '
            'Transferring the package removes the current uploaders, so that only the members of the publisher can upload new versions.',
          ),
          d.markdown(
            '**Upgrading to verified publishers is an irreversible operation.** '
            'Packages can be transferred between publishers, but they can\'t be converted back to legacy uploader ownership.',
          ),
        ],
        if (pkgHasPublisher)
          d.markdown(
            'You can transfer your package to a **different publisher** if you’re also a member of the publisher.',
          ),
        if (userPublishers.isNotEmpty) ...[
          material.dropdown(
            id: '-admin-set-publisher-input',
            label: 'Select a publisher',
            classes: ['-admin-dropdown'],
            options: [
              if (!pkgHasPublisher)
                material.option(
                  value: '',
                  text: '',
                  disabled: true,
                  selected: true,
                ),
              ...userPublishers.map(
                (p) => material.option(
                  value: p,
                  text: p,
                  selected: p == package.publisherId,
                ),
              ),
            ],
          ),
          d.p(
            child: material.button(
              id: '-admin-set-publisher-button',
              classes: ['pub-button-danger'],
              raised: true,
              label: 'Transfer to publisher',
            ),
          ),
        ],
        if (userPublishers.isEmpty)
          d.markdown(
            'You have no verified publisher. '
            'Use the [create publisher](${urls.createPublisherUrl()}) page to create one.',
          ),
        if (!pkgHasPublisher) ...[
          d.h3(text: 'Uploaders'),
          if (uploaderEmails.length == 1)
            d.p(
              text:
                  'There is only a single uploader. Consider adding more uploaders to protect against losing control of the package.',
              classes: ['warning'],
            ),
          material.dataTable<String>(
            id: '-pkg-admin-uploaders-table',
            ariaLabel: 'Uploaders of package',
            columns: [
              material.DataTableColumn<String>(
                headerContent: d.text('Email'),
                headerClasses: ['email-header'],
                renderCell: (u) => d.text(u),
              ),
              material.DataTableColumn<String>(
                headerContent: d.text(''),
                headerClasses: ['icons-header'],
                renderCell: (u) => d.a(
                  classes: ['-pub-remove-uploader-button'],
                  title: 'Remove uploader',
                  attributes: {'data-email': u},
                  text: '×',
                ),
              ),
            ],
            entries: uploaderEmails,
          ),
          d.p(
            child: material.button(
              id: '-pkg-admin-invite-uploader-button',
              label: 'Invite uploader',
              raised: true,
            ),
          ),
          d.div(
            id: '-pkg-admin-invite-uploader-content',
            classes: ['modal-content-hidden'],
            children: [
              d.p(
                text:
                    'You can invite new uploader to this package. '
                    'Once new uploaders accept the invitation, they have full administrative rights, '
                    'with the following abilities:',
              ),
              d.ul(
                children: [
                  d.li(text: 'Transfer this package to a publisher'),
                  d.li(text: 'Upload new versions of this package'),
                  d.li(text: 'Invite and remove uploaders of this package'),
                ],
              ),
              d.div(
                classes: ['-pub-form-textfield-row'],
                child: material.textField(
                  id: '-pkg-admin-invite-uploader-input',
                  label: 'Email address',
                ),
              ),
            ],
          ),
        ],
      ],
    ),
    d.a(name: 'options'),
    d.h2(text: 'Package options'),
    d.a(name: 'discontinued'),
    d.h3(text: 'Discontinued'),
    d.markdown(
      'A package can be marked as [discontinued](https://dart.dev/tools/pub/publishing#discontinue) '
      'to inform users that the package is no longer maintained. '
      '*Discontinued packages* remain available to package users, but they don\'t appear '
      'in search results on pub.dev unless the user specifies advanced search options.',
    ),
    d.div(
      classes: ['-pub-form-checkbox-row'],
      child: material.checkbox(
        id: '-admin-is-discontinued-checkbox',
        label: 'Mark "discontinued"',
        checked: package.isDiscontinued,
      ),
    ),
    if (package.isDiscontinued) ...[
      d.h3(text: 'Suggested replacement'),
      d.markdown(
        'When a package is *discontinued* the author may designate a '
        '*suggested replacement package*. Package users will be suggested '
        'to consider using the designated replacement package.',
      ),
      d.p(
        text:
            'Designating a replacement package is optional, '
            'and only serves to guide existing package users.',
      ),
      d.div(
        classes: ['-pub-form-textfield-row'],
        children: [
          material.textField(
            id: '-package-replaced-by',
            label: null,
            value: package.replacedBy,
          ),
          material.button(
            id: '-package-replaced-by-button',
            label: 'Update "suggested replacement"',
            raised: true,
          ),
        ],
      ),
    ],
    if (!package.isDiscontinued) ...[
      d.a(name: 'unlisted'),
      d.h3(text: 'Unlisted'),
      d.markdown(
        'A package that\'s marked as *unlisted* doesn\'t normally appear in search results on pub.dev. '
        'Unlisted packages remain publicly available, and users can search for them using advanced search options.',
      ),
      d.div(
        classes: ['-pub-form-checkbox-row'],
        child: material.checkbox(
          id: '-admin-is-unlisted-checkbox',
          label: 'Mark "unlisted"',
          checked: package.isUnlisted,
        ),
      ),
    ],
    d.a(name: 'publishing'),
    d.h2(text: 'Publishing'),
    _manualPublishing(package),
    _automatedPublishing(package),
    d.a(name: 'version-retraction'),
    d.h2(text: 'Version retraction'),
    d.div(
      children: [
        d.markdown(
          'You can [retract](https://dart.dev/go/package-retraction) a package version up to 7 days after publication.',
        ),
        d.markdown(
          'This will not remove the package version, but warn developers using'
          ' it and stop new applications from taking dependency on it without a dependency override.',
        ),
        d.markdown(
          'You can restore a retracted package version if the version was retracted within the last 7 days.',
        ),
        d.h3(text: 'Retract package version'),
        if (retractableVersions.isNotEmpty) ...[
          material.dropdown(
            id: '-admin-retract-package-version-input',
            label: 'Select a version',
            classes: ['-admin-dropdown'],
            options: [
              material.option(
                value: '',
                text: '',
                disabled: true,
                selected: true,
              ),
              ...retractableVersions.map(
                (v) => material.option(value: v, text: v),
              ),
            ],
          ),
          d.p(
            child: material.button(
              id: '-admin-retract-package-version-button',
              classes: ['pub-button-danger'],
              raised: true,
              label: 'Retract Package Version',
            ),
          ),
        ],
        if (retractableVersions.isEmpty)
          d.markdown('This package has no retractable versions.'),
      ],
    ),
    d.h3(text: 'Restore retracted package version'),
    d.div(
      children: [
        if (retractedVersions.isNotEmpty) ...[
          material.dropdown(
            id: '-admin-restore-retract-package-version-input',
            label: 'Select a version',
            classes: ['-admin-dropdown'],
            options: [
              material.option(
                value: '',
                text: '',
                disabled: true,
                selected: true,
              ),
              ...retractedVersions.map(
                (v) => material.option(value: v, text: v),
              ),
            ],
          ),
          d.p(
            child: material.button(
              id: '-admin-restore-retract-package-version-button',
              classes: ['pub-button-danger'],
              raised: true,
              label: 'Restore Retraced Package Version',
            ),
          ),
        ],
        if (retractedVersions.isEmpty)
          d.markdown(
            'This package has no retracted versions that can be restored.',
          ),
      ],
    ),
    _requestDeletion(
      package: package,
      deletionVersions: deletionVersions,
      totalVisibleVersions: totalVisibleVersions,
      pendingDeletionRequest: pendingDeletionRequest,
    ),
  ]);
}

d.Node _requestDeletion({
  required PackageRow package,
  required List<PackageDeletionVersionOption> deletionVersions,
  required int totalVisibleVersions,
  required PendingPackageDeletionRequestView? pendingDeletionRequest,
}) {
  final now = clock.now().toUtc();
  final pkgWithinWindow = isWithinDeletionPolicyWindow(package.createdAt, now);
  final createdDate = shortDateFormat.format(package.createdAt);
  final unlistedItem = package.isDiscontinued
      ? '**Unlist the package** to hide it from default search results while keeping it publicly available.'
      : '[**Unlist the package**](#unlisted) to hide it from default search results while keeping it publicly available.';

  return d.div(
    id: '-pkg-admin-deletion-section',
    classes: ['pkg-admin-deletion-section'],
    children: [
      d.a(name: 'request-deletion'),
      d.h2(text: 'Request deletion'),
      d.div(
        classes: ['pkg-admin-deletion-alternatives'],
        children: [
          d.markdown(
            'Published packages and versions normally cannot be deleted so that '
            'existing dependents do not break (see the [pub.dev policy](/policy)). '
            '**Consider these alternatives before requesting deletion:**',
          ),
          d.ul(
            children: [
              d.li(
                child: d.markdown(
                  '[**Mark as discontinued**](#discontinued) to hide an '
                  'unmaintained package from search results and optionally '
                  'suggest a replacement, without breaking existing users.',
                ),
              ),
              d.li(child: d.markdown(unlistedItem)),
              d.li(
                child: d.markdown(
                  '[**Retract a version**](#version-retraction) (within 7 days '
                  'of publication) to warn developers and stop new dependencies '
                  'on a broken release without breaking existing lockfiles.',
                ),
              ),
            ],
          ),
        ],
      ),
      d.markdown(
        'Deletion requests are reviewed manually by the pub.dev support team. '
        'Exceptions are typically granted for accidental publications reported '
        'within 48 hours with no widespread usage, or for unauthorized or '
        'sensitive content. Submitting this form notifies `support@pub.dev` '
        'and records your authenticated request, so no separate email '
        'verification step is needed.',
      ),
      d.p(
        children: [
          d.text('This package was first published on '),
          d.strong(text: createdDate),
          d.text(
            pkgWithinWindow
                ? ' (within the 48-hour window).'
                : ' (older than 48 hours).',
          ),
        ],
      ),
      d.p(
        classes: ['warning'],
        text:
            'If you accidentally published a secret or credential, revoke and '
            'rotate it immediately. Deletion requests are reviewed manually, '
            'mirrors and caches may hold copies, and deleted archives are '
            'retained for about 2 months before permanent removal. Do not '
            'paste secret values into the reason field.',
      ),
      if (pendingDeletionRequest != null)
        _pendingDeletionRequestNode(pendingDeletionRequest)
      else
        _deletionRequestFormNode(
          deletionVersions: deletionVersions,
          totalVisibleVersions: totalVisibleVersions,
          now: now,
        ),
    ],
  );
}

d.Node _pendingDeletionRequestNode(PendingPackageDeletionRequestView view) {
  final req = view.request;
  final versions = req.versions;
  final scopeText = versions == null
      ? 'Entire package'
      : 'Specific versions: ${versions.join(', ')}';
  final categoryLabel =
      PackageDeletionReasonCategory.labels[req.reasonCategory] ??
      req.reasonCategory;
  final rows = <({String label, d.Node value})>[
    (label: 'Request ID', value: d.code(text: req.id)),
    (label: 'Scope', value: d.text(scopeText)),
    (label: 'Category', value: d.text(categoryLabel)),
    (
      label: 'Requested by',
      value: d.text(view.requestedByEmail ?? '<deleted-user>'),
    ),
    (label: 'Submitted', value: d.text(shortDateFormat.format(req.createdAt))),
  ];

  return d.div(
    id: '-pkg-admin-deletion-pending',
    classes: ['pkg-admin-deletion-pending'],
    children: [
      d.h3(text: 'Pending deletion request'),
      d.p(
        text:
            'A deletion request for this package is awaiting review by the '
            'pub.dev support team. Only one pending request is allowed per '
            'package at a time; withdraw it below to cancel or submit a '
            'different request.',
      ),
      material.dataTable<({String label, d.Node value})>(
        id: '-pkg-admin-deletion-pending-table',
        ariaLabel: 'Pending deletion request details',
        columns: [
          material.DataTableColumn(
            headerContent: d.text('Field'),
            renderCell: (row) => d.strong(text: row.label),
          ),
          material.DataTableColumn(
            headerContent: d.text('Value'),
            renderCell: (row) => row.value,
          ),
        ],
        entries: rows,
      ),
      d.p(
        child: material.button(
          id: '-pkg-admin-deletion-withdraw-button',
          classes: ['pub-button-danger'],
          raised: true,
          attributes: {'data-request-id': req.id},
          label: 'Withdraw deletion request',
        ),
      ),
    ],
  );
}

d.Node _deletionRequestFormNode({
  required List<PackageDeletionVersionOption> deletionVersions,
  required int totalVisibleVersions,
  required DateTime now,
}) {
  final canSelectVersions = totalVisibleVersions > 1;
  final hasMoreVersions = totalVisibleVersions > deletionVersions.length;
  return d.div(
    id: '-pkg-admin-deletion-form',
    attributes: {'data-total-visible-versions': '$totalVisibleVersions'},
    children: [
      if (canSelectVersions) ...[
        material.radioButtons(
          name: 'deletion-scope',
          leadingText: 'Scope',
          classes: ['pkg-admin-deletion-scope'],
          initialValue: PackageDeletionScope.package,
          radios: [
            (
              id: '-pkg-admin-deletion-scope-package',
              label: 'Entire package ($totalVisibleVersions visible versions)',
              value: PackageDeletionScope.package,
            ),
            (
              id: '-pkg-admin-deletion-scope-versions',
              label: 'Specific versions',
              value: PackageDeletionScope.versions,
            ),
          ],
        ),
        d.div(
          id: '-pkg-admin-deletion-versions-block',
          classes: [
            '-pub-form-checkbox-indent',
            '-pub-form-block-hidden',
            'pkg-admin-deletion-versions-block',
          ],
          children: [
            d.p(
              text:
                  'Select the versions to delete. At least one visible version '
                  'must be kept; choose "Entire package" to delete them all.',
            ),
            if (hasMoreVersions)
              d.p(
                text:
                    'Showing the ${deletionVersions.length} most recently '
                    'published of $totalVisibleVersions visible versions.',
              ),
            d.div(
              classes: ['pkg-admin-deletion-version-list'],
              children: [
                for (var i = 0; i < deletionVersions.length; i++)
                  _deletionVersionCheckbox(i, deletionVersions[i], now),
              ],
            ),
            if (hasMoreVersions)
              d.div(
                classes: ['-pub-form-textfield-row'],
                child: material.textField(
                  id: '-pkg-admin-deletion-extra-versions',
                  label: 'Additional older versions (comma-separated)',
                ),
              ),
          ],
        ),
      ] else
        d.p(
          text:
              'This package has only one visible version, so a deletion '
              'request applies to the entire package.',
        ),
      d.div(
        classes: ['-pub-form-textfield-row'],
        child: material.dropdown(
          id: '-pkg-admin-deletion-category',
          label: 'Reason category',
          classes: ['-admin-dropdown'],
          options: [
            material.option(
              value: '',
              text: 'Select a category...',
              disabled: true,
              selected: true,
            ),
            for (final category in PackageDeletionReasonCategory.values)
              material.option(
                value: category,
                text: PackageDeletionReasonCategory.labels[category]!,
              ),
          ],
        ),
      ),
      d.div(
        classes: ['-pub-form-textfield-row'],
        child: material.textArea(
          id: '-pkg-admin-deletion-reason',
          label:
              'Reason (required, at least $minDeletionReasonLength characters)',
          rows: 5,
          cols: 60,
          maxLength: maxDeletionReasonLength,
        ),
      ),
      d.div(
        classes: ['-pub-form-checkbox-row'],
        child: material.checkbox(
          id: '-pkg-admin-deletion-acknowledge',
          label:
              'I understand that deleted package names and version numbers are '
              'permanently blocked and cannot be reused, and that other '
              'administrators of this package will be notified.',
          checked: false,
        ),
      ),
      d.p(
        child: material.button(
          id: '-pkg-admin-deletion-submit-button',
          classes: ['pub-button-danger'],
          raised: true,
          label: 'Request deletion',
        ),
      ),
    ],
  );
}

d.Node _deletionVersionCheckbox(
  int index,
  PackageDeletionVersionOption option,
  DateTime now,
) {
  final id = '-pkg-admin-deletion-version-$index';
  final window = isWithinDeletionPolicyWindow(option.createdAt, now)
      ? 'within 48h'
      : 'older than 48h';
  final retracted = option.isRetracted ? ', retracted' : '';
  return d.div(
    classes: ['pub-checkbox'],
    children: [
      d.input(
        type: 'checkbox',
        id: id,
        classes: ['pub-checkbox-input', '-pkg-admin-deletion-version-checkbox'],
        value: option.version,
      ),
      d.label(
        classes: ['pub-checkbox-label'],
        attributes: {'for': id},
        children: [
          d.code(text: option.version),
          d.text(
            ' (published ${shortDateFormat.format(option.createdAt)}, '
            '$window$retracted)',
          ),
        ],
      ),
    ],
  );
}

d.Node _automatedPublishing(PackageRow package) {
  final github = package.publishingConfig?.githubConfig;
  final gcp = package.publishingConfig?.gcpConfig;
  final isGitHubEnabled = github?.isEnabled ?? false;
  return d.fragment([
    d.a(name: 'automated-publishing'),
    d.h3(text: 'Automated publishing'),
    d.markdown(
      'You can automate publishing from the supported automated deployment environments. '
      'Instead of creating long-lived secrets, you may use temporary OpenID-Connect tokens '
      'signed by either GitHub Actions or Google Cloud IAM. '
      'See the [pub automated publishing guide](https://dart.dev/tools/pub/automated-publishing) for further details.',
    ),
    d.a(name: 'github-actions'),
    d.h3(text: 'Publishing from GitHub Actions'),
    d.div(
      classes: [
        '-pub-form-checkbox-row',
        '-pub-form-checkbox-toggle-next-sibling',
      ],
      child: material.checkbox(
        id: '-pkg-admin-automated-github-enabled',
        label: 'Enable publishing from GitHub Actions',
        checked: isGitHubEnabled,
      ),
    ),
    d.div(
      classes: [
        '-pub-form-checkbox-indent',
        if (!isGitHubEnabled) '-pub-form-block-hidden',
      ],
      children: [
        d.div(
          classes: ['-pub-form-textfield-row'],
          child: material.textField(
            id: '-pkg-admin-automated-github-repository',
            label: 'Repository (<owner>/<repository>)',
            value: github?.repository,
          ),
        ),
        d.div(
          classes: ['-pub-form-textfield-row'],
          children: [
            material.textField(
              id: '-pkg-admin-automated-github-tagpattern',
              label: 'Tag pattern',
              value: github?.tagPattern ?? 'v{{version}}',
            ),
            d.markdown(
              '`{{version}}` will be substituted for the version number of the package. '
              'For example, for tags like `v1.2.3` use `v{{version}}`, '
              'and for `mypackage-1.2.3` use `mypackage-{{version}}`.',
            ),
          ],
        ),
        // events
        d.div(
          classes: ['-pub-form-checkbox-row'],
          child: material.checkbox(
            id: '-pkg-admin-automated-github-push-events',
            label: 'Enable publishing from `push` events',
            checked: github?.isPushEventEnabled ?? true,
            labelNodeContent: (_) => d.fragment([
              d.text('Enable publishing from '),
              d.code(text: 'push'),
              d.text(' events'),
            ]),
          ),
        ),
        d.div(
          classes: ['-pub-form-checkbox-row'],
          child: material.checkbox(
            id: '-pkg-admin-automated-github-workflowdispatch-events',
            label: 'Enable publishing from `workflow_dispatch` events',
            checked: github?.isWorkflowDispatchEventEnabled ?? false,
            labelNodeContent: (_) => d.fragment([
              d.text('Enable publishing from '),
              d.code(text: 'workflow_dispatch'),
              d.text(' events'),
            ]),
          ),
        ),
        // enviroment
        d.div(
          classes: [
            '-pub-form-checkbox-row',
            '-pub-form-checkbox-toggle-next-sibling',
          ],
          child: material.checkbox(
            id: '-pkg-admin-automated-github-requireenv',
            label: 'Require GitHub Actions environment',
            checked: github?.requireEnvironment ?? false,
          ),
        ),
        d.div(
          classes: [
            '-pub-form-checkbox-indent',
            '-pub-form-textfield-row',
            if (!(github?.requireEnvironment ?? false))
              '-pub-form-block-hidden',
          ],
          child: material.textField(
            id: '-pkg-admin-automated-github-environment',
            label: 'Environment',
            value: github?.environment,
          ),
        ),
        if (isGitHubEnabled) _exampleGitHubWorkflow(github!),
      ],
    ),
    d.a(name: 'google-cloud-service-account'),
    d.h3(text: 'Publishing with Google Cloud Service account'),
    d.markdown(
      'When publishing with a GCP _service account_ is enabled, the service account configured here '
      'will be able to create temporary tokens that allows publishing of this package. '
      'To learn more about publishing using a _service account_, see '
      '[dart.dev/go/automated-publishing](https://dart.dev/go/automated-publishing)',
    ),
    d.div(
      classes: [
        '-pub-form-checkbox-row',
        '-pub-form-checkbox-toggle-next-sibling',
      ],
      child: material.checkbox(
        id: '-pkg-admin-automated-gcp-enabled',
        label: 'Enable publishing with Google Cloud Service account',
        checked: gcp?.isEnabled ?? false,
      ),
    ),
    d.div(
      classes: [
        '-pub-form-checkbox-indent',
        if (!(gcp?.isEnabled ?? false)) '-pub-form-block-hidden',
      ],
      children: [
        d.div(
          classes: ['-pub-form-textfield-row'],
          child: material.textField(
            id: '-pkg-admin-automated-gcp-serviceaccountemail',
            label: 'Service account email',
            value: gcp?.serviceAccountEmail,
          ),
        ),
      ],
    ),
    d.p(
      child: material.button(
        id: '-pkg-admin-automated-button',
        label: 'Update',
        raised: true,
      ),
    ),
  ]);
}

d.Node _manualPublishing(PackageRow package) {
  final manual = package.publishingConfig?.manualConfig;
  return d.fragment([
    d.a(name: 'manual-publishing'),
    d.h3(text: 'Manual publishing'),
    d.markdown('''
Manual publishing, using personal credentials for the `pub` client (`pub login`) .

Disable to prevent accidental publication from the command line.

It is recommended to disable when automated publishing is enabled.'''),
    d.div(
      classes: ['-pub-form-checkbox-row'],
      child: material.checkbox(
        id: '-pkg-admin-manual-publishing-enabled',
        label: 'Enable manual publishing',
        checked: manual?.isEnabled ?? true,
      ),
    ),
  ]);
}

d.Node _exampleGitHubWorkflow(GitHubPublishingConfig github) {
  final expandedTagPattern = (github.tagPattern ?? '{{version}}').replaceAll(
    '{{version}}',
    '[0-9]+.[0-9]+.[0-9]+*',
  );
  final requireEnvironment = github.requireEnvironment;
  final hasWithParameter = requireEnvironment;
  final code = [
    'name: Publish to pub.dev',
    '',
    'on:',
    '  push:',
    '    tags:',
    '      - \'$expandedTagPattern\'',
    '',
    'jobs:',
    '  publish:',
    '    permissions:',
    '      id-token: write # Required for authentication using OIDC',
    '    uses: dart-lang/setup-dart/.github/workflows/publish.yml@v1',
    if (hasWithParameter) ...[
      '    with:',
      '      environment: \'${github.environment}\'',
      '      # working-directory: path/to/package/within/repository',
    ] else ...[
      '    # with:',
      '    #   working-directory: path/to/package/within/repository',
    ],
  ].join('\n');
  return d.div(
    classes: ['markdown-body'],
    children: [
      d.br(),
      d.details(
        summary: [d.b(text: 'Example workflow')],
        children: [
          d.p(
            children: [
              d.text('In repository '),
              d.code(text: '${github.repository}'),
              d.text(' create a file '),
              d.code(text: '.github/workflows/publish.yml'),
              d.text(' with:'),
            ],
          ),
          d.codeSnippet(language: 'yaml', text: code),
        ],
      ),
    ],
  );
}
