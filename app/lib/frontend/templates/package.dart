// Copyright (c) 2014, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:_pub_shared/data/page_data.dart';
import 'package:_pub_shared/search/tags.dart';
import 'package:collection/collection.dart' show IterableExtension;
import 'package:pana/pana.dart';
import 'package:pub_dev/frontend/request_context.dart';
import 'package:pub_dev/frontend/templates/views/pkg/liked_package_list.dart';

import '../../database/schema.dart';
import '../../package/models.dart';
import '../../package/overrides.dart' show devDependencyPackages;
import '../../shared/handlers.dart';
import '../../shared/urls.dart' as urls;

import '../dom/dom.dart' as d;
import '../static_files.dart';

import '_utils.dart';
import 'detail_page.dart';
import 'layout.dart';
import 'misc.dart';
import 'package_misc.dart';
import 'views/pkg/header.dart';
import 'views/pkg/info_box.dart';
import 'views/pkg/install_tab.dart';
import 'views/pkg/score_tab.dart';
import 'views/pkg/security_tab.dart';
import 'views/pkg/title_content.dart';

/// Renders the right-side info box (quick summary of the package, mostly coming
/// from pubspec.yaml).
d.Node renderPkgInfoBox(PackagePageData data) {
  final package = data.package;
  final packageLinks = data.packageLinks;

  final dartdocsUrl = urls.pkgDocUrl(
    package.name,
    version: data.version.version,
    isLatest: data.isLatestStable,
  );

  final urlProblems = data.scoreCard.panaReport?.urlProblems;
  final metaLinks = <InfoBoxLink>[];
  final docLinks = <InfoBoxLink>[];
  void addLink(
    String? href,
    String label, {
    bool detectServiceProvider = false,
    bool documentation = false,
  }) {
    final uri = urls.parseValidUrl(href);
    if (uri == null) return;

    final problemCode = urlProblems
        ?.firstWhereOrNull((p) => p.url == uri.toString())
        ?.problem;
    if (detectServiceProvider && problemCode == null) {
      final providerName = urls.inferServiceProviderName(href);
      if (providerName != null) {
        label += ' ($providerName)';
      }
    }
    final linkData = InfoBoxLink(
      uri.toString(),
      label,
      rel: problemCode != null
          ? 'nofollow noopener ugc'
          : (uri.shouldIndicateUgc ? 'ugc' : null),
      problemCode: problemCode,
    );
    if (documentation) {
      docLinks.add(linkData);
    } else {
      metaLinks.add(linkData);
    }
  }

  if (packageLinks.repositoryUrl != packageLinks.homepageUrl) {
    addLink(packageLinks.homepageUrl, 'Homepage');
  }
  addLink(
    packageLinks.repositoryUrl,
    'Repository',
    detectServiceProvider: true,
  );
  addLink(packageLinks.issueTrackerUrl, 'View/report issues');
  addLink(packageLinks.contributingUrl, 'Contributing');

  addLink(packageLinks.documentationUrl, 'Documentation', documentation: true);
  if (data.scoreCard.hasApiDocs) {
    addLink(dartdocsUrl, 'API reference', documentation: true);
  }

  final fundingLinks = packageLinks.fundingUris.map((uri) {
    return InfoBoxLink(uri.toString(), uri.host, rel: 'ugc');
  }).toList();

  return packageInfoBoxNode(
    data: data,
    metaLinks: metaLinks,
    docLinks: docLinks,
    fundingLinks: fundingLinks,
    labeledScores: labeledScoresNodeFromPackageView(
      data.toPackageView(),
      version: data.isLatestStable ? null : data.version.version,
    ),
  );
}

/// Renders the package header template for header metadata and
/// wraps it with content-header.
d.Node renderPkgHeader(PackagePageData data) {
  final package = data.package;
  final showPrereleaseVersion = data.latestReleases.showPrerelease;
  final showPreviewVersion = data.latestReleases.showPreview;
  final bool showReleases =
      !data.isLatestStable || showPrereleaseVersion || showPreviewVersion;

  final pkgView = data.toPackageView();
  final metadataNode = packageHeaderNode(
    packageName: package.name,
    publisherId: package.publisherId,
    published: data.version.createdAt,
    isDart3Incompatible: pkgView.tags.contains(
      PackageVersionTags.isDart3Incompatible,
    ),
    releases: showReleases ? data.latestReleases : null,
  );

  return renderDetailHeader(
    titleNode: titleContentNode(
      package: package.name,
      version: data.version.version,
      slsaLevel: data.version.slsaLevel,
    ),
    likeNode: renderLikeButtonAndLabel(
      package: package.name,
      likeCount: data.likesCount,
      isLiked: data.isLiked,
    ),
    isFlutterFavorite: package.assignedTags.contains(
      PackageTags.isFlutterFavorite,
    ),
    metadataNode: metadataNode,
    tagsNode: tagsNodeFromPackageView(
      package: pkgView,
      version: data.isLatestStable ? null : data.version.version,
      isRetracted: data.version.isRetracted,
    ),
    isLoose: true,
  );
}

/// Renders the package detail page.
String renderPkgShowPage(PackagePageData data) {
  return _renderPkgPage(data: data, tab: .readme, tabContent: _readmeTab(data));
}

/// Renders the package changelog page.
String renderPkgChangelogPage(PackagePageData data) {
  return _renderPkgPage(
    data: data,
    tab: .changelog,
    tabContent: _changelogTab(data),
  );
}

/// Renders the package example page.
String renderPkgExamplePage(PackagePageData data) {
  return _renderPkgPage(
    data: data,
    tab: .example,
    tabContent: _exampleTab(data),
  );
}

/// Renders the package install page.
String renderPkgInstallPage(PackagePageData data) {
  return _renderPkgPage(
    data: data,
    tab: .install,
    tabContent: _installTab(data),
  );
}

/// Renders the package license page.
String renderPkgLicensePage(PackagePageData data) {
  return _renderPkgPage(
    data: data,
    tab: .license,
    tabContent: _licenseTab(data),
  );
}

/// Renders the package pubspec page.
String renderPkgPubspecPage(PackagePageData data) {
  return _renderPkgPage(
    data: data,
    tab: .pubspec,
    tabContent: _pubspecTab(data),
  );
}

/// Renders the package score page.
String renderPkgScorePage(PackagePageData data) {
  return _renderPkgPage(data: data, tab: .score, tabContent: _scoreTab(data));
}

/// Renders the package security page.
String renderPkgSecurityPage(PackagePageData data) {
  return _renderPkgPage(
    data: data,
    tab: .security,
    tabContent: _securityTab(data),
  );
}

final _pageTitleTabIdentifiers = <urls.PkgPageTab, String>{
  urls.PkgPageTab.changelog: 'changelog',
  urls.PkgPageTab.example: 'example',
  urls.PkgPageTab.install: 'install',
  urls.PkgPageTab.license: 'license',
  urls.PkgPageTab.score: 'score',
  urls.PkgPageTab.pubspec: 'pubspec',
  urls.PkgPageTab.admin: 'admin',
  urls.PkgPageTab.activityLog: 'activity log',
  urls.PkgPageTab.versions: 'versions',
  urls.PkgPageTab.security: 'security',
};

String _renderPkgPage({
  required PackagePageData data,
  required urls.PkgPageTab tab,
  required Tab tabContent,
}) {
  final card = data.scoreCard;

  final pageContent = renderDetailPage(
    headerNode: renderPkgHeader(data),
    tabs: buildPackageTabs(data: data, tab: tab, content: tabContent),
    infoBoxLead: data.version.ellipsizedDescription,
    infoBoxNode: renderPkgInfoBox(data),
    footerNode: renderPackageSchemaOrgHtml(data),
  );

  final isFlutterPackage = data.version.pubspec.usesFlutter;
  final packageAndVersion = data.isLatestStable
      ? data.package.name
      : '${data.package.name} ${data.version.version}';
  final pageTitleTabIdentifier = _pageTitleTabIdentifiers[tab];
  final pageTitle = <String>[
    packageAndVersion,
    if (pageTitleTabIdentifier != null) pageTitleTabIdentifier,
    '|',
    isFlutterPackage ? 'Flutter' : 'Dart',
    'package',
  ].join(' ');
  final canonicalUrl = urls.pkgPageUrl(
    data.package.name,
    version: data.isLatestStable ? null : data.version.version,
    includeHost: true,
    pkgPageTab: tab,
  );
  final noIndex =
      tab == urls.PkgPageTab.install ||
      tab == urls.PkgPageTab.score ||
      card.hasNoTaskStatus ||
      (card.grantedPubPoints == 0) ||
      data.package.isExcludedInRobots;
  return renderLayoutPage(
    PageType.package,
    pageContent,
    title: pageTitle,
    pageDescription: data.version.ellipsizedDescription,
    faviconUrl: isFlutterPackage ? staticUrls.flutterLogo32x32 : null,
    canonicalUrl: canonicalUrl,
    noIndex: noIndex,
    pageData: pkgPageData(
      data.package,
      data.version,
      editable: tab == urls.PkgPageTab.admin,
    ),
    versionsFeedUrl: urls.pkgFeedUrl(data.package.name),
    versionsFeedTitle:
        'Recently published versions of package ${data.package.name} on pub.dev',
  );
}

PageData pkgPageData(
  PackageRow package,
  PackageVersionRow selectedVersion, {
  bool? editable,
}) {
  return PageData(
    pkgData: PkgData(
      package: package.name,
      version: selectedVersion.version,
      publisherId: package.publisherId,
      isDiscontinued: package.isDiscontinued,
      isLatest: package.latestVersion == selectedVersion.version,
    ),
    sessionAware: editable,
  );
}

Tab _readmeTab(PackagePageData data) {
  final content =
      data.hasReadme &&
          data.asset != null &&
          data.asset!.kind == AssetKind.readme
      ? renderFile(data.asset!, urlResolverFn: data.urlResolverFn)
      : d.text('');
  return Tab.withContent(
    id: 'readme',
    title: 'Readme',
    contentNode: content,
    isMarkdown: true,
  );
}

Tab _changelogTab(PackagePageData data) {
  if (!data.hasChangelog || data.asset?.kind != AssetKind.changelog) {
    throw AssertionError('Invalid changelog tab rendering.');
  }
  final content = renderFile(
    data.asset!,
    urlResolverFn: data.urlResolverFn,
    isChangelog: true,
  );
  return Tab.withContent(
    id: 'changelog',
    title: 'Changelog',
    contentNode: content,
    isMarkdown: true,
  );
}

Tab _exampleTab(PackagePageData data) {
  if (!data.hasExample || data.asset?.kind != AssetKind.example) {
    throw AssertionError('Invalid example tab rendering.');
  }

  final exampleFilename = data.asset!.path;
  final renderedExample = renderFile(
    data.asset!,
    urlResolverFn: data.urlResolverFn,
  );
  final url = data.urlResolverFn?.call(exampleFilename);
  return Tab.withContent(
    id: 'example',
    title: 'Example',
    contentNode: d.fragment([
      d.p(
        classes: ['-monospace'],
        child: d.b(
          child: url == null
              ? d.text(exampleFilename)
              : d.a(
                  href: url,
                  target: '_blank',
                  rel: 'noopener noreferrer nofollow',
                  text: exampleFilename,
                ),
        ),
      ),
      renderedExample,
    ]),
    isMarkdown: true,
  );
}

Tab _installTab(PackagePageData data) {
  final content = installTabNode(
    version: data.version,
    tags: data.scoreCard.panaReport?.derivedTags,
    isDevDependency: devDependencyPackages.contains(data.version.package),
  );
  return Tab.withContent(
    id: 'installing',
    title: 'Installing',
    contentNode: content,
    isMarkdown: true,
  );
}

Tab _licenseTab(PackagePageData data) {
  final licenses = data.scoreCard.panaReport?.licenses;
  final hasEditOpData =
      licenses != null &&
      licenses.isNotEmpty &&
      licenses.any((l) => l.operations?.isNotEmpty ?? false);
  late d.Node content;
  if (!data.hasLicense) {
    content = d.text('No license file found.');
  } else if (hasEditOpData &&
      requestContext.experimentalFlags.isExposeLicenseDiffEnabled) {
    final text = data.asset!.textContent;
    final opAndLicensePairs =
        licenses
            .expand((l) => (l.operations ?? []).map((op) => (op, l)))
            .toList()
          ..sort((a, b) => a.$1.start.compareTo(b.$1.start));
    final nodes = <d.Node>[];
    var offset = 0;
    for (final (op, _) in opAndLicensePairs) {
      if (offset < op.start) {
        nodes.add(
          d.span(
            classes: ['license-op-insert'],
            text: text.substring(offset, op.start),
            attributes: {'title': 'inserted content'},
          ),
        );
        offset = op.start;
      }
      switch (op.type) {
        case TextOpType.delete:
          nodes.add(
            d.span(
              classes: ['license-op-delete', 'license-op-delete-hidden'],
              children: [
                d.span(
                  classes: ['license-op-delete-icon'],
                  text: '✄',
                  attributes: {'tabindex': '-1'},
                ),
                d.span(
                  classes: ['license-op-delete-content'],
                  text: op.content,
                ),
              ],
              attributes: {'title': 'deleted content'},
            ),
          );
          break;
        case TextOpType.insert:
          final end = op.start + op.length;
          nodes.add(
            d.span(
              classes: ['license-op-insert'],
              text: text.substring(op.start, end),
              attributes: {'title': 'inserted content'},
            ),
          );
          offset = end;
          break;
        case TextOpType.match:
          final end = op.start + op.length;
          nodes.add(
            d.span(
              classes: ['license-op-match'],
              text: text.substring(op.start, end),
              attributes: {'title': 'matched content'},
            ),
          );
          offset = end;
          break;
      }
    }
    if (offset < text.length) {
      nodes.add(
        d.span(
          classes: ['license-op-insert'],
          text: text.substring(offset),
          attributes: {'title': 'inserted content'},
        ),
      );
    }
    content = d.div(
      classes: ['highlight'],
      child: d.pre(children: nodes),
    );
  } else {
    content = renderFile(data.asset!, urlResolverFn: data.urlResolverFn);
  }
  return Tab.withContent(
    id: 'license',
    title: 'License',
    contentNode: d.fragment([d.h2(text: 'License'), content]),
    isMarkdown: true,
  );
}

Tab _pubspecTab(PackagePageData data) {
  final content = data.hasPubspec
      ? renderFile(data.asset!, urlResolverFn: data.urlResolverFn)
      : d.text('No pubspec file found.');
  return Tab.withContent(id: 'pubspec', title: 'Pubspec', contentNode: content);
}

Tab _scoreTab(PackagePageData data) {
  return Tab.withContent(
    id: 'analysis',
    title: 'Scores',
    contentNode: scoreTabNode(
      package: data.package.name,
      version: data.version.version,
      card: data.scoreCard,
      likeCount: data.likesCount,
      usesFlutter: data.version.pubspec.usesFlutter,
      isLatestStable: data.isLatestStable,
    ),
  );
}

Tab _securityTab(PackagePageData data) {
  return Tab.withContent(
    id: 'security',
    title: 'Security',
    contentNode: securityTabNode(data),
  );
}

d.Node renderPackageSchemaOrgHtml(PackagePageData data) {
  final p = data.package;
  final pv = data.version;
  final map = <String, dynamic>{
    '@context': 'http://schema.org',
    '@type': 'SoftwareSourceCode',
    'name': p.name,
    'version': pv.version,
    'description': '${p.name} - ${pv.pubspec.description}',
    'url': urls.pkgPageUrl(p.name, includeHost: true),
    'dateCreated': p.createdAt.toIso8601String(),
    'dateModified': pv.createdAt.toIso8601String(),
    'programmingLanguage': 'Dart',
    'image': '${urls.siteRoot}/static/img/pub-dev-icon-cover-image.png',
  };
  if (data.hasLicense) {
    map['license'] = urls.pkgLicenseUrl(
      data.package.name,
      version: data.isLatestStable ? null : data.version.version,
      includeHost: true,
    );
  }
  // TODO: add http://schema.org/codeRepository for github and gitlab links
  return d.ldJson(map);
}

/// Build package tabs.
///
/// Unspecified tab content will be filled with links to the corresponding page.
List<Tab> buildPackageTabs({
  required PackagePageData data,
  required urls.PkgPageTab tab,
  required Tab content,
}) {
  Tab? contentIf(urls.PkgPageTab active) => active == tab ? content : null;

  final package = data.package;
  final linkVersion = data.isLatestStable ? null : data.version.version;
  final readmeTab =
      contentIf(.readme) ??
      Tab.withLink(
        id: 'readme',
        title: 'Readme',
        href: urls.pkgReadmeUrl(package.name, version: linkVersion),
      );
  final changelogTab =
      contentIf(.changelog) ??
      Tab.withLink(
        id: 'changelog',
        title: 'Changelog',
        href: urls.pkgChangelogUrl(package.name, version: linkVersion),
      );
  final exampleTab =
      contentIf(.example) ??
      Tab.withLink(
        id: 'example',
        title: 'Example',
        href: urls.pkgExampleUrl(package.name, version: linkVersion),
      );
  final installingTab =
      contentIf(.install) ??
      Tab.withLink(
        id: 'installing',
        title: 'Installing',
        href: urls.pkgInstallUrl(package.name, version: linkVersion),
      );
  final versionsTab =
      contentIf(.versions) ??
      Tab.withLink(
        id: 'versions',
        title: 'Versions',
        href: urls.pkgVersionsUrl(package.name),
      );
  final scoreTab =
      contentIf(.score) ??
      Tab.withLink(
        id: 'analysis',
        title: 'Scores',
        href: urls.pkgScoreUrl(package.name, version: linkVersion),
      );
  final hasSecurity = data.version.slsaLevel != null || data.hasAttestation;
  final securityTab =
      contentIf(.security) ??
      Tab.withLink(
        id: 'security',
        title: 'Security',
        href: urls.pkgSecurityUrl(package.name!, version: linkVersion),
      );
  final adminTab =
      contentIf(.admin) ??
      Tab.withLink(
        id: 'admin',
        title: 'Admin',
        href: urls.pkgAdminUrl(package.name),
      );
  final activityLogTab =
      contentIf(.activityLog) ??
      Tab.withLink(
        id: 'activity-log',
        title: 'Activity log',
        href: urls.pkgActivityLogUrl(package.name),
      );
  return <Tab>[
    readmeTab,
    if (data.hasChangelog) changelogTab,
    if (data.hasExample) exampleTab,
    installingTab,
    if (tab == .license) content,
    if (tab == .pubspec) content,
    versionsTab,
    scoreTab,
    if (hasSecurity || tab == .security) securityTab,
    if (data.isAdmin) adminTab,
    if (data.isAdmin) activityLogTab,
  ];
}

/// Renders the package page when the package has been moderated.
String renderModeratedPackagePage(String packageName) {
  final message = 'The package `$packageName` has been moderated.';
  return renderErrorPage(default404NotFound, message);
}
