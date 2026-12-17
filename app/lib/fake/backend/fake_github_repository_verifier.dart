// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import '../../package/github_repository_verifier.dart';

/// Fake implementation of [GitHubRepositoryVerifier] for testing.
///
/// Every repository exists, except the ones of the `non-existing` owner.
class FakeGitHubRepositoryVerifier implements GitHubRepositoryVerifier {
  @override
  Future<bool> mayExist(String repository) async =>
      !repository.startsWith('non-existing/');
}
