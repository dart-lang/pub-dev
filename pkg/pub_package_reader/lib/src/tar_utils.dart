// Copyright (c) 2019, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:tar/tar.dart';

/// The assumed default file mode on Linux and macOS
const _defaultMode = 420; // 644₈

/// Mask for executable bits in file modes.
const _executableMask = 0x49; // 001 001 001

/// Abstract interface that once separated process-based tar and package:tar.
final class TarArchive {
  final String _path;

  /// Maps the normalized names to their original value;
  final Map<String, String> _normalizedNames;

  TarArchive._(this._path, this._normalizedNames);

  TarArchive._normalize(String path, List<String> names)
    : this._(path, _normalizeNames(names));

  /// The list of normalized file names.
  late final fileNames = (_normalizedNames.keys.toList()..sort()).toSet();

  /// Scans the tar archive and reads the content of the files identified by [names].
  ///
  /// For each file, if [maxLength] is reached, the content is returned up-to the
  /// current byte buffer.
  Future<Map<String, Uint8List>> scanAndReadFiles(
    List<String> names, {
    required int maxLength,
  }) async {
    if (names.isEmpty) return <String, Uint8List>{};
    final mappedNames = names
        .map((name) => _normalizedNames[name] ?? name)
        .toList();
    final reader = TarReader(
      File(_path).openRead().transform(gzip.decoder),
      disallowTrailingData: true,
    );
    final results = <String, Uint8List>{};
    try {
      while (await reader.moveNext() && results.length < names.length) {
        final currentName = reader.current.name;
        final indexOfMapped = mappedNames.indexOf(currentName);
        if (indexOfMapped < 0) continue;
        final builder = BytesBuilder();
        await for (final chunk in reader.current.contents) {
          // We need to read all content chunks before proceeding with
          // the next file, however, if the buffer is over the maximum
          // length, we can drop the chunks.
          if (maxLength == 0 || builder.length <= maxLength) {
            builder.add(chunk);
          }
        }
        results[names[indexOfMapped]] = builder.toBytes();
      }
    } finally {
      await reader.cancel();
    }
    if (results.length != mappedNames.length) {
      final missing = {...mappedNames}..removeAll(results.keys);
      throw AssertionError('Unable to read ${missing.join(' ')} from $_path.');
    }
    return results;
  }

  /// Reads file content as String.
  Future<String> readContentAsString(String name, {int maxLength = 0}) async {
    final contents = await scanAndReadFiles([name], maxLength: maxLength);
    String content = utf8.decode(contents.values.single);
    if (maxLength > 0 && content.length > maxLength) {
      content = content.substring(0, maxLength) + '[...]\n\n';
    }
    return content;
  }

  /// Returns the first matching file name from [names], preserving the case.
  ///
  /// Returns `null` if there was no matching file.
  String? firstMatchingFileNameOrNull(Iterable<String> names) {
    for (final name in names) {
      if (fileNames.contains(name)) {
        return name;
      }
    }
    return null;
  }

  /// Creates a new instance by scanning the archive at [path].
  ///
  /// Throws [TarException] if the archive contains invalid entry names,
  /// non-normalized paths, duplicate entries, symlinks, hard links, unsupported
  /// entry types, entries pointing outside of the archive, entries exceeding
  /// limits, or entries with invalid mode bits.
  static Future<TarArchive> scan(
    String path, {
    int? maxFileCount,
    int? maxTotalLengthBytes,
  }) async {
    final names = <String>{};
    final normalizedNames = <String>{};
    final reader = TarReader(
      File(path).openRead().transform(gzip.decoder),
      disallowTrailingData: true,
    );
    int fileCount = 0;
    int totalLengthBytes = 0;
    try {
      while (await reader.moveNext()) {
        final entry = reader.current;
        if (entry.type == TypeFlag.dir) {
          final maskBits = entry.header.mode & _executableMask;
          if (maskBits != _executableMask) {
            throw TarException(
              'Directory "${entry.name}" has no executable mode bit.',
            );
          }
        }

        if (entry.type == TypeFlag.dir || entry.header.hasContent) {
          final maskBits = entry.header.mode & _defaultMode;
          if (maskBits != _defaultMode) {
            throw TarException(
              'Entry "${entry.name}" has no default mode bits (644).',
            );
          }
        }

        fileCount++;
        if (maxFileCount != null && fileCount > maxFileCount) {
          throw TarException('Maximum file count reached: $maxFileCount.');
        }

        totalLengthBytes += entry.size;
        if (maxTotalLengthBytes != null &&
            totalLengthBytes > maxTotalLengthBytes) {
          throw TarException(
            'Maximum total length reached: $maxTotalLengthBytes.',
          );
        }

        final normalizedName = _normalize(entry.name);
        if (p.posix.isAbsolute(normalizedName)) {
          throw TarException('Tar entry has absolute name: `${entry.name}`.');
        }
        if (p.posix.split(normalizedName).contains('..')) {
          throw TarException(
            'Tar entry points outside of the archive: `${entry.name}`.',
          );
        }

        // In POSIX tar archives, directory entries conventionally end with a
        // trailing slash, which `p.posix.normalize` strips. We accept directory
        // entries both with and without a trailing slash, while `normalizedNames`
        // prevents collisions between the two.
        final expectedName =
            entry.type == TypeFlag.dir && entry.name.endsWith('/')
            ? '$normalizedName/'
            : normalizedName;
        if (normalizedName == '.' || entry.name != expectedName) {
          throw TarException(
            'Tar entry name is not normalized: `${entry.name}`.',
          );
        }

        if (!normalizedNames.add(normalizedName)) {
          throw TarException('Duplicate tar entry: `${entry.name}`.');
        }
        switch (entry.type) {
          case TypeFlag.reg:
          case TypeFlag.regA:
          case TypeFlag.dir:
            if (entry.header.linkName != null) {
              throw TarException('Symlinks not allowed: `${entry.name}`.');
            }
          case TypeFlag.symlink:
            throw TarException('Symlinks not allowed: `${entry.name}`.');
          case TypeFlag.link:
            throw TarException('Hard links not allowed: `${entry.name}`.');
          default:
            throw TarException(
              'Unsupported tar entry type (${entry.type.name}): `${entry.name}`.',
            );
        }
        names.add(entry.name);
      }
    } finally {
      await reader.cancel();
    }
    return TarArchive._normalize(path, names.toList());
  }
}

Map<String, String> _normalizeNames(List<String> names) {
  final files = <String, String>{};
  for (final name in names) {
    files[_normalize(name)] = name;
  }
  return files;
}

String _normalize(String path) => p.posix.normalize(path).trim();

final class TarException implements Exception {
  final String message;

  TarException(this.message);

  @override
  String toString() => message;
}
