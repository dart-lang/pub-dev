import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:pub_semver/pub_semver.dart';
import 'package:pub_worker/src/utils.dart';
import 'package:test/test.dart';

void main() {
  test('streamToBuffer', () async {
    final s = () async* {
      yield [1, 2, 3, 4];
      yield [5, 6, 7];
      yield [8];
    }();

    final buf = await streamToBuffer(s);
    expect(buf, [1, 2, 3, 4, 5, 6, 7, 8]);
  });

  test('stripTrailingSlashes', () {
    expect(stripTrailingSlashes('test'), 'test');
    expect(stripTrailingSlashes('test/'), 'test');
    expect(stripTrailingSlashes('test//'), 'test');
  });

  test('needs newer SDK', () {
    expect(sdkMatchesConstraint(sdkVersion: null, constraint: null), true);

    expect(
      sdkMatchesConstraint(
        sdkVersion: null,
        constraint: VersionConstraint.parse('^3.0.0'),
      ),
      true,
    );

    expect(
      sdkMatchesConstraint(
        sdkVersion: Version.parse('3.0.0'),
        constraint: null,
      ),
      true,
    );

    expect(
      sdkMatchesConstraint(
        sdkVersion: Version.parse('3.0.0'),
        constraint: VersionConstraint.parse('^3.0.0'),
      ),
      true,
    );

    expect(
      sdkMatchesConstraint(
        sdkVersion: Version.parse('3.0.0'),
        constraint: VersionConstraint.parse('^2.12.0'),
      ),
      true,
    );

    expect(
      sdkMatchesConstraint(
        sdkVersion: Version.parse('3.0.0'),
        constraint: VersionConstraint.parse('^1.0.0'),
      ),
      true,
    );

    expect(
      sdkMatchesConstraint(
        sdkVersion: Version.parse('3.0.0'),
        constraint: VersionConstraint.parse('>=0.0.0 <1.0.0'),
      ),
      true,
    );

    expect(
      sdkMatchesConstraint(
        sdkVersion: Version.parse('3.0.0'),
        constraint: VersionConstraint.parse('>=0.0.0 <4.0.0'),
      ),
      true,
    );

    expect(
      sdkMatchesConstraint(
        sdkVersion: Version.parse('3.0.0'),
        constraint: VersionConstraint.any,
      ),
      true,
    );

    // requires newer SDK
    expect(
      sdkMatchesConstraint(
        sdkVersion: Version.parse('3.0.0'),
        constraint: VersionConstraint.parse('^3.0.1'),
      ),
      false,
    );
  });

  group('parseSandboxOutput', () {
    test('handles null and empty input', () {
      expect(parseSandboxOutput(), isEmpty);
      expect(
        parseSandboxOutput(sandboxOutput: '', sandboxOutputJson: ''),
        isEmpty,
      );
    });

    test('parses legacy colon-separated SANDBOX_OUTPUT', () {
      expect(parseSandboxOutput(sandboxOutput: '/tmp/a:/tmp/b::/tmp/c'), [
        '/tmp/a',
        '/tmp/b',
        '/tmp/c',
      ]);
    });

    test('parses JSON array in SANDBOX_OUTPUT_JSON including colons', () {
      expect(
        parseSandboxOutput(
          sandboxOutputJson:
              r'["/tmp/a","/tmp/with:colon","C:\\Users\\test\\out"]',
        ),
        ['/tmp/a', '/tmp/with:colon', r'C:\Users\test\out'],
      );
    });

    test('prefers SANDBOX_OUTPUT_JSON when both are configured', () {
      expect(
        parseSandboxOutput(
          sandboxOutput: '/tmp/a',
          sandboxOutputJson: '["/tmp/b"]',
        ),
        ['/tmp/b'],
      );
    });

    test('throws FormatException on invalid JSON or non-string list', () {
      expect(
        () => parseSandboxOutput(sandboxOutputJson: '[invalid'),
        throwsFormatException,
      );
      expect(
        () => parseSandboxOutput(sandboxOutputJson: '[123]'),
        throwsFormatException,
      );
    });
  });

  group('ensureOnlyRegularFilesAndDirectories', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('pub-worker-utils-');
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('accepts empty and nested regular files and directories', () async {
      final root = Directory(p.join(tempDir.path, 'root'));
      await root.create();
      await ensureOnlyRegularFilesAndDirectories(root);

      final nested = Directory(p.join(root.path, 'a', 'b'));
      await nested.create(recursive: true);
      await File(p.join(root.path, 'pubspec.yaml')).writeAsString('name: x\n');
      await File(p.join(nested.path, 'file.dart')).writeAsString('');
      await ensureOnlyRegularFilesAndDirectories(root);
      await ensureOnlyRegularFilesAndDirectories(Directory('${root.path}/'));
      await ensureOnlyRegularFilesAndDirectories(Directory('${root.path}/.'));

      if (!Platform.isWindows) {
        final trailingDot = Directory(p.join(tempDir.path, 'root.'));
        await trailingDot.create();
        await ensureOnlyRegularFilesAndDirectories(trailingDot);
      }
    });

    test('rejects missing, file, and symlink root paths', () async {
      await expectLater(
        ensureOnlyRegularFilesAndDirectories(Directory('')),
        throwsA(isA<FileSystemException>()),
      );

      final missing = Directory(p.join(tempDir.path, 'missing'));
      await expectLater(
        ensureOnlyRegularFilesAndDirectories(missing),
        throwsA(isA<FileSystemException>()),
      );

      final file = File(p.join(tempDir.path, 'file'));
      await file.writeAsString('hello');
      await expectLater(
        ensureOnlyRegularFilesAndDirectories(Directory(file.path)),
        throwsA(isA<FileSystemException>()),
      );

      final target = Directory(p.join(tempDir.path, 'target'));
      await target.create();
      final link = Link(p.join(tempDir.path, 'link'));
      await link.create(target.path);
      for (final path in [
        link.path,
        '${link.path}/',
        '${link.path}//',
        '${link.path}/.',
        '${link.path}/./',
      ]) {
        await expectLater(
          ensureOnlyRegularFilesAndDirectories(Directory(path)),
          throwsA(
            isA<FileSystemException>().having(
              (e) => e.message,
              'message',
              contains('found link'),
            ),
          ),
          reason: path,
        );
      }

      final dangling = Link(p.join(tempDir.path, 'dangling'));
      await dangling.create(p.join(tempDir.path, 'does-not-exist'));
      await expectLater(
        ensureOnlyRegularFilesAndDirectories(Directory('${dangling.path}/')),
        throwsA(
          isA<FileSystemException>().having(
            (e) => e.message,
            'message',
            contains('found link'),
          ),
        ),
      );
    });

    test('rejects file, directory, and dangling symlinks', () async {
      final outsideFile = File(p.join(tempDir.path, 'outside.txt'));
      await outsideFile.writeAsString('keep');
      final outsideDir = Directory(p.join(tempDir.path, 'outside-dir'));
      await outsideDir.create();

      for (final (name, target) in [
        ('file-link', outsideFile.path),
        ('dir-link', outsideDir.path),
        ('dangling-link', p.join(tempDir.path, 'does-not-exist')),
      ]) {
        final root = Directory(p.join(tempDir.path, 'root-$name'));
        final nested = Directory(p.join(root.path, 'sub'));
        await nested.create(recursive: true);
        await Link(p.join(nested.path, 'entry')).create(target);

        await expectLater(
          ensureOnlyRegularFilesAndDirectories(root),
          throwsA(
            isA<FileSystemException>().having(
              (e) => e.path,
              'path',
              p.join(nested.path, 'entry'),
            ),
          ),
          reason: name,
        );
      }
    });

    test('rejects named pipes', () async {
      final root = Directory(p.join(tempDir.path, 'root'));
      await root.create();
      final fifoPath = p.join(root.path, 'pipe');
      final result = await Process.run('mkfifo', [fifoPath]);
      expect(result.exitCode, 0, reason: '${result.stderr}');

      await expectLater(
        ensureOnlyRegularFilesAndDirectories(root),
        throwsA(
          isA<FileSystemException>().having((e) => e.path, 'path', fifoPath),
        ),
      );
    }, skip: Platform.isWindows ? 'mkfifo is not available on Windows' : false);
  });
}
