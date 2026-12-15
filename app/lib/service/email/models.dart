// Copyright (c) 2022, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

/// The maximum number of delivery attempts before an outgoing email is
/// considered dead.
///
/// Attempts are spaced 2-6 hours apart, so this keeps retrying transient
/// failures for up to about a day.
const outgoingEmailMaxAttempts = 2;

/// How long a claim is honored before an outgoing email is considered dead,
/// assuming the worker that claimed it died without clearing its claim.
const outgoingEmailClaimExpiration = Duration(hours: 8);
