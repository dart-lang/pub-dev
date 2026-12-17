import 'dart:convert' show json;
import 'dart:io'
    show Directory, FileSystemEntity, FileSystemEntityType, FileSystemException;
import 'dart:typed_data' show Uint8List, BytesBuilder;

import 'package:path/path.dart' as p;
import 'package:pub_semver/pub_semver.dart';

/// Parses writable directory paths from the `SANDBOX_OUTPUT` or
/// `SANDBOX_OUTPUT_JSON` environment variables.
///
/// If [sandboxOutputJson] is non-empty, parses it as a JSON-encoded list of
/// strings. Otherwise falls back to [sandboxOutput] (legacy colon-separated
/// paths).
///
/// Throws a [FormatException] if [sandboxOutputJson] is non-empty and not a
/// valid JSON list of strings.
List<String> parseSandboxOutput({
  String? sandboxOutput,
  String? sandboxOutputJson,
}) {
  final hasLegacy = sandboxOutput != null && sandboxOutput.isNotEmpty;
  final hasJson = sandboxOutputJson != null && sandboxOutputJson.isNotEmpty;
  if (hasJson) {
    final decoded = json.decode(sandboxOutputJson);
    if (decoded is List && decoded.every((e) => e is String)) {
      return decoded.cast<String>();
    }
    throw FormatException(
      'Expected a JSON list of strings in SANDBOX_OUTPUT_JSON',
      sandboxOutputJson,
    );
  }
  if (hasLegacy) {
    return sandboxOutput.split(':').where((e) => e.isNotEmpty).toList();
  }
  return const <String>[];
}

/// Convert chunked [stream] to [Uint8List].
Future<Uint8List> streamToBuffer(Stream<List<int>> stream) async {
  final b = BytesBuilder();
  await for (final chunk in stream) {
    b.add(chunk);
  }
  return b.takeBytes();
}

/// Remove trailing slashes from [u].
String stripTrailingSlashes(String u) {
  while (u.endsWith('/')) {
    u = u.substring(0, u.length - 1);
  }
  return u;
}

bool sdkMatchesConstraint({
  required Version? sdkVersion,
  required VersionConstraint? constraint,
}) {
  // SDK version is missing
  if (sdkVersion == null) {
    return true;
  }
  // any SDK will do
  if (constraint == null) {
    return true;
  }
  // SDK matches constraint
  if (!constraint.intersect(sdkVersion).isEmpty) {
    return true;
  }
  if (constraint is VersionRange) {
    final minVersion = constraint.min;
    // SDK version < minVersion
    if (minVersion != null && minVersion.compareTo(sdkVersion) >= 0) {
      return false;
    }
  }
  // Otherwise keep the current stable SDK.
  return true;
}

/// Verifies that [directory] is a directory (not a symlink) and contains only
/// regular files and directories.
///
/// Throws a [FileSystemException] if [directory] is not a directory or if any
/// visited entry is a symlink or non-regular file.
Future<void> ensureOnlyRegularFilesAndDirectories(Directory directory) async {
  // Strip trailing separators and `.` segments so POSIX `lstat`/`fstatat` does
  // not dereference a symlinked root directory (such as `link/` or `link/.`),
  // while preserving the root prefix and avoiding lexical `..` collapsing.
  final rootPath = _stripTrailingSeparatorsAndDots(directory.path);
  final rootType = await FileSystemEntity.type(rootPath, followLinks: false);
  if (rootType != FileSystemEntityType.directory) {
    throw FileSystemException(
      'Expected a directory, found $rootType.',
      directory.path,
    );
  }
  await for (final entity in Directory(
    rootPath,
  ).list(recursive: true, followLinks: false)) {
    final type = await FileSystemEntity.type(entity.path, followLinks: false);
    if (type != FileSystemEntityType.file &&
        type != FileSystemEntityType.directory) {
      throw FileSystemException(
        'Symlinks and special files are not allowed (found $type).',
        entity.path,
      );
    }
  }
}

String _stripTrailingSeparatorsAndDots(String path) {
  final rootLength = p.rootPrefix(path).length;
  var end = path.length;
  bool isSeparator(int index) {
    final char = path[index];
    return char == '/' || char == p.separator;
  }

  while (end > rootLength) {
    if (isSeparator(end - 1)) {
      end--;
    } else if (path[end - 1] == '.' && end >= 2 && isSeparator(end - 2)) {
      end--;
    } else {
      break;
    }
  }
  return path.substring(0, end);
}
