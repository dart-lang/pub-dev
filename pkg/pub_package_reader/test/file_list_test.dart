// Copyright (c) 2021, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:pub_package_reader/pub_package_reader.dart';
import 'package:pub_package_reader/src/tar_utils.dart';
import 'package:tar/tar.dart' hide TarException;
import 'package:test/test.dart';

import '_tar_writer.dart';

void main() {
  final minimalTextFiles = {
    'pubspec.yaml':
        'name: abc\n'
        'version: 1.0.0\n'
        'description: abc is awesome\n'
        'environment:\n  sdk: \'>=2.10.0 <3.0.0\'\n',
    'LICENSE': 'Copyright (c) 2021',
    'README.md': 'Example content',
    'CHANGELOG.md': 'Changes',
  };

  group('Symlink', () {
    final archiveFile = File(
      '${Directory.systemTemp.path}/${DateTime.now().microsecondsSinceEpoch}.tar.gz',
    );

    tearDownAll(() async {
      if (!await archiveFile.exists()) {
        await archiveFile.delete();
      }
    });

    void testBrokenLink(String from, String to) {
      test('`$from` -> `$to`', () async {
        await writeTarGzFile(
          archiveFile,
          textFiles: minimalTextFiles,
          symlinks: {from: to},
        );

        final summary = await summarizePackageArchive(archiveFile.path);
        expect(
          summary.issues.single.message,
          'Failed to scan tar archive. (Symlinks not allowed: `$from`.)',
        );
      });
    }

    testBrokenLink('README.txt', 'README.md');
    testBrokenLink('README.txt', 'README.txt');
    testBrokenLink('README.txt', 'not-a-file.txt');
    testBrokenLink('README.txt', '../README.txt');
    testBrokenLink('README.txt', '/README.txt');

    test('symlink with empty linkName', () async {
      await _withTempDir((tempDir) async {
        final file = File(p.join(tempDir, 'x.tar.gz'));
        await writeTarGzFile(
          file,
          textFiles: minimalTextFiles,
          rawEntries: [
            TarEntry.data(
              TarHeader(
                name: 'README.txt',
                typeFlag: TypeFlag.symlink,
                mode: 420,
              ),
              Uint8List(0),
            ),
          ],
        );

        final summary = await summarizePackageArchive(file.path);
        expect(
          summary.issues.single.message,
          'Failed to scan tar archive. (Symlinks not allowed: `README.txt`.)',
        );
      });
    });

    test('hard link', () async {
      await _withTempDir((tempDir) async {
        final file = File(p.join(tempDir, 'x.tar.gz'));
        await writeTarGzFile(
          file,
          textFiles: minimalTextFiles,
          rawEntries: [
            TarEntry.data(
              TarHeader(
                name: 'README.txt',
                linkName: 'README.md',
                typeFlag: TypeFlag.link,
                mode: 420,
              ),
              Uint8List(0),
            ),
          ],
        );

        final summary = await summarizePackageArchive(file.path);
        expect(
          summary.issues.single.message,
          'Failed to scan tar archive. (Hard links not allowed: `README.txt`.)',
        );
      });
    });

    test('regular file or directory with linkName', () async {
      for (final (type, mode) in [(TypeFlag.reg, 420), (TypeFlag.dir, 493)]) {
        await _withTempDir((tempDir) async {
          final file = File(p.join(tempDir, 'x.tar.gz'));
          await writeTarGzFile(
            file,
            rawEntries: [
              TarEntry.data(
                TarHeader(
                  name: 'entry',
                  linkName: 'README.md',
                  typeFlag: type,
                  mode: mode,
                ),
                Uint8List(0),
              ),
            ],
          );

          await expectLater(
            TarArchive.scan(file.path),
            throwsA(
              isA<TarException>().having(
                (e) => e.message,
                'message',
                'Symlinks not allowed: `entry`.',
              ),
            ),
          );
        });
      }
    });

    for (final type in [
      TypeFlag.char,
      TypeFlag.block,
      TypeFlag.fifo,
      TypeFlag.reserved,
    ]) {
      test('unsupported entry type ${type.name}', () async {
        await _withTempDir((tempDir) async {
          final file = File(p.join(tempDir, 'x.tar.gz'));
          await writeTarGzFile(
            file,
            rawEntries: [
              TarEntry.data(
                TarHeader(name: 'special', typeFlag: type, mode: 420),
                Uint8List(0),
              ),
            ],
          );

          await expectLater(
            TarArchive.scan(file.path),
            throwsA(
              isA<TarException>().having(
                (e) => e.message,
                'message',
                'Unsupported tar entry type (${type.name}): `special`.',
              ),
            ),
          );
        });
      });
    }

    test('unsupported gnuSparse entry type', () async {
      await _withTempDir((tempDir) async {
        final file = File(p.join(tempDir, 'x.tar.gz'));
        final bytes = Uint8List(512 * 3)
          ..setAll(
            0,
            _rawTarHeader(
              'special',
              typeByte: 0x53, // 'S'
              mode: 420,
              magic: 'ustar  \x00',
            ),
          );
        await file.writeAsBytes(gzip.encode(bytes));

        await expectLater(
          TarArchive.scan(file.path),
          throwsA(
            isA<TarException>().having(
              (e) => e.message,
              'message',
              'Unsupported tar entry type (gnuSparse): `special`.',
            ),
          ),
        );
      });
    });

    test('unsupported vendor entry type', () async {
      await _withTempDir((tempDir) async {
        final file = File(p.join(tempDir, 'x.tar.gz'));
        final bytes = Uint8List(512 * 3)
          ..setAll(0, _rawTarHeader('special', typeByte: 0x41, mode: 420));
        await file.writeAsBytes(gzip.encode(bytes));

        await expectLater(
          TarArchive.scan(file.path),
          throwsA(
            isA<TarException>().having(
              (e) => e.message,
              'message',
              'Unsupported tar entry type (vendor): `special`.',
            ),
          ),
        );
      });
    });

    test('legacy regA file and directory entries are allowed', () async {
      await _withTempDir((tempDir) async {
        final file = File(p.join(tempDir, 'x.tar.gz'));
        final bytes = Uint8List(512 * 4)
          ..setAll(0, _rawTarHeader('dir/', typeByte: 0, mode: 493))
          ..setAll(512, _rawTarHeader('dir/file.txt', typeByte: 0, mode: 420));
        await file.writeAsBytes(gzip.encode(bytes));

        final archive = await TarArchive.scan(file.path);
        expect(archive.fileNames, {'dir', 'dir/file.txt'});
      });
    });
  });

  group('Duplicate entries', () {
    final archiveFile = File(
      '${Directory.systemTemp.path}/${DateTime.now().microsecondsSinceEpoch}.tar.gz',
    );

    tearDownAll(() async {
      if (!await archiveFile.exists()) {
        await archiveFile.delete();
      }
    });

    test('duplicate files', () async {
      await writeTarGzFile(
        archiveFile,
        textFiles: minimalTextFiles,
        symlinks: {'README.md': 'CHANGELOG.md'},
      );

      final summary = await summarizePackageArchive(archiveFile.path);
      expect(
        summary.issues.single.message,
        'Failed to scan tar archive. (Duplicate tar entry: `README.md`.)',
      );
    });

    test('duplicate directory with and without trailing slash', () async {
      await _withTempDir((tempDir) async {
        final file = File(p.join(tempDir, 'x.tar.gz'));
        await writeTarGzFile(
          file,
          directories: ['dir', 'dir/'],
          textFiles: {'dir/file.txt': 'content'},
        );
        await expectLater(
          TarArchive.scan(file.path),
          throwsA(
            isA<TarException>().having(
              (e) => e.message,
              'message',
              contains('Duplicate tar entry: `dir/`.'),
            ),
          ),
        );
      });
    });
  });

  group('tar entry test', () {
    test('absolue path in the tar entry', () async {
      final alternatives = [
        '/abc/def',
        '/abc/../../def',
        '/abc/./abc/../../def',
      ];
      for (final path in alternatives) {
        await _withTempDir((tempDir) async {
          final file = File(p.join(tempDir, 'x.tar.gz'));
          await writeTarGzFile(file, textFiles: {path: 'content'});
          await expectLater(
            TarArchive.scan(file.path),
            throwsA(
              isA<TarException>().having(
                (e) => e.message,
                'message',
                contains('absolute name'),
              ),
            ),
          );
        });
      }
    });

    test('pointing outside of the archive', () async {
      final alternatives = [
        '../abc',
        'abc/../..',
        'abc/../def/../../ghi',
        './abc/.../../../..',
      ];
      for (final path in alternatives) {
        await _withTempDir((tempDir) async {
          final file = File(p.join(tempDir, 'x.tar.gz'));
          await writeTarGzFile(file, textFiles: {path: 'content'});
          await expectLater(
            TarArchive.scan(file.path),
            throwsA(
              isA<TarException>().having(
                (e) => e.message,
                'message',
                contains('points outside'),
              ),
            ),
          );
        });
      }
    });

    test('non-normalized path in the tar entry', () async {
      final alternatives = [
        './abc',
        './pubspec.yaml',
        'abc/./def',
        'abc//def',
        'abc/def/',
        'abc/../abc/def',
        'abc/def ',
        ' abc/def',
        '.',
        './',
      ];
      for (final path in alternatives) {
        await _withTempDir((tempDir) async {
          final file = File(p.join(tempDir, 'x.tar.gz'));
          await writeTarGzFile(file, textFiles: {path: 'content'});
          await expectLater(
            TarArchive.scan(file.path),
            throwsA(
              isA<TarException>().having(
                (e) => e.message,
                'message',
                contains('Tar entry name is not normalized: `$path`.'),
              ),
            ),
          );
        });
      }
    });

    test('valid normalized paths and directories', () async {
      await _withTempDir((tempDir) async {
        final file = File(p.join(tempDir, 'x.tar.gz'));
        await writeTarGzFile(
          file,
          directories: ['dir1/', 'dir2'],
          textFiles: {
            'pubspec.yaml': 'name: abc',
            'lib/foo.dart': 'void main() {}',
            '.gitignore': 'build/',
          },
        );
        final archive = await TarArchive.scan(file.path);
        expect(
          archive.fileNames,
          containsAll([
            'dir1',
            'dir2',
            'pubspec.yaml',
            'lib/foo.dart',
            '.gitignore',
          ]),
        );
      });
    });

    test('non-normalized entry in summarizePackageArchive', () async {
      await _withTempDir((tempDir) async {
        final file = File(p.join(tempDir, 'x.tar.gz'));
        await writeTarGzFile(
          file,
          textFiles: {'./pubspec.yaml': minimalTextFiles['pubspec.yaml']!},
        );
        final summary = await summarizePackageArchive(file.path);
        expect(
          summary.issues.single.message,
          'Failed to scan tar archive. (Tar entry name is not normalized: `./pubspec.yaml`.)',
        );
      });
    });

    test('closes archive file descriptor when scan throws', () async {
      await _withTempDir((tempDir) async {
        final file = File(p.join(tempDir, 'large-invalid.tar.gz'));
        // Use incompressible trailing data larger than File.openRead's 64 KiB
        // chunk size so the file is still open when the first entry fails.
        final random = Random(42);
        final payload = Uint8List.fromList(
          List.generate(256 * 1024, (_) => random.nextInt(256)),
        );
        await writeTarGzFile(
          file,
          rawEntries: [
            TarEntry.data(
              TarHeader(
                name: 'link.txt',
                linkName: 'target.txt',
                typeFlag: TypeFlag.symlink,
                mode: 420,
              ),
              Uint8List(0),
            ),
            TarEntry.data(
              TarHeader(name: 'payload.bin', typeFlag: TypeFlag.reg, mode: 420),
              payload,
            ),
          ],
        );
        final resolvedPath = await file.resolveSymbolicLinks();
        await expectLater(
          TarArchive.scan(file.path),
          throwsA(isA<TarException>()),
        );

        final openTargets = <String>[];
        await for (final entry in Directory(
          '/proc/self/fd',
        ).list(followLinks: false)) {
          if (entry is Link) {
            try {
              openTargets.add(await entry.target());
            } on FileSystemException {
              // Ignore descriptors closed concurrently (such as the dir fd).
            }
          }
        }
        expect(openTargets, isNot(contains(resolvedPath)));
      });
    }, testOn: 'linux');
  });
}

Uint8List _rawTarHeader(
  String name, {
  required int typeByte,
  required int mode,
  String magic = 'ustar\x0000',
}) {
  final header = Uint8List(512);
  void writeAscii(int offset, String value) {
    header.setAll(offset, ascii.encode(value));
  }

  writeAscii(0, name);
  writeAscii(100, '${mode.toRadixString(8).padLeft(7, '0')}\x00');
  writeAscii(108, '0000000\x00');
  writeAscii(116, '0000000\x00');
  writeAscii(124, '00000000000\x00');
  writeAscii(136, '00000000000\x00');
  writeAscii(148, '        ');
  header[156] = typeByte;
  writeAscii(257, magic);
  final checksum = header.fold<int>(0, (sum, byte) => sum + byte);
  writeAscii(148, '${checksum.toRadixString(8).padLeft(6, '0')}\x00 ');
  return header;
}

Future<K> _withTempDir<K>(Future<K> Function(String tempDir) fn) async {
  final dir = await Directory.systemTemp.createTemp();
  try {
    return await fn(dir.path);
  } finally {
    await dir.delete(recursive: true);
  }
}
