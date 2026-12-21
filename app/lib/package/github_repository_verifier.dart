// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:_pub_shared/utils/http.dart';
import 'package:gcloud/service_scope.dart' as ss;
import 'package:http/http.dart' as http;
import 'package:logging/logging.dart';

final _logger = Logger('github_repository_verifier');

/// Sets the [GitHubRepositoryVerifier] service.
void registerGitHubRepositoryVerifier(GitHubRepositoryVerifier verifier) =>
    ss.register(#_gitHubRepositoryVerifier, verifier);

/// The active [GitHubRepositoryVerifier] service.
GitHubRepositoryVerifier get gitHubRepositoryVerifier =>
    ss.lookup(#_gitHubRepositoryVerifier) as GitHubRepositoryVerifier;

/// Service that can verify whether a repository exists on GitHub.
///
/// Please obtain instances of this from [gitHubRepositoryVerifier], as this
/// allows for dependency injection during testing.
class GitHubRepositoryVerifier {
  final http.Client? _client;

  /// When [client] is not specified, a new one is created for each request.
  GitHubRepositoryVerifier({http.Client? client}) : _client = client;

  /// Returns `false` if GitHub responds that the [repository] (in the
  /// `<owner>/<repository>` format) does not exist.
  ///
  /// GitHub responds the same way for private repositories, these can't be
  /// told apart from the non-existing ones.
  ///
  /// Returns `true` when GitHub is not available or the response is
  /// inconclusive, an outage must not block the update of the settings.
  Future<bool> mayExist(String repository) async {
    final uri = Uri.https('github.com', '/$repository');
    try {
      return await withRetryHttpClient(
        client: _client,
        maxAttempts: 2,
        maxDelay: Duration(milliseconds: 500),
        (client) async {
          final rs = await client.head(uri).timeout(Duration(seconds: 5));
          if (rs.statusCode == 404) return false;
          if (rs.statusCode != 200) {
            throw UnexpectedStatusException(rs.statusCode, uri);
          }
          return true;
        },
      );
    } on Exception catch (e, st) {
      _logger.warning('Unable to verify GitHub repository.', e, st);
      return true;
    }
  }
}
