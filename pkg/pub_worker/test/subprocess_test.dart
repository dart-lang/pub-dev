// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  group(
    'pub_worker_subprocess unpack isolation',
    () {
      late Directory tempDir;
      late Directory isolatedTmp;
      late Directory outDir;
      late Directory pubCacheDir;
      late File recordFile;

      setUp(() async {
        tempDir = await Directory.systemTemp.createTemp('pub-worker-subproc-');
        tempDir = Directory(await tempDir.resolveSymbolicLinks());
        isolatedTmp = await Directory(p.join(tempDir.path, 'tmp')).create();
        outDir = await Directory(p.join(tempDir.path, 'out')).create();
        pubCacheDir = await Directory(
          p.join(tempDir.path, 'pub-cache'),
        ).create();
        recordFile = File(p.join(tempDir.path, 'record.txt'));
      });

      tearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      Future<File> writeFakeSandboxRunner(String body) async {
        final script = File(p.join(tempDir.path, 'fake_sandbox.sh'));
        await script.writeAsString('#!/bin/sh\nset -eu\n$body\n');
        final chmod = await Process.run('chmod', ['0755', script.path]);
        expect(chmod.exitCode, 0, reason: '${chmod.stderr}');
        return script;
      }

      Future<ProcessResult> runSubprocess(
        File sandboxRunner, {
        Directory? tmpDir,
      }) {
        return Process.run(
          Platform.resolvedExecutable,
          [
            p.absolute('bin/pub_worker_subprocess.dart'),
            outDir.path,
            'sample',
            '1.0.0',
          ],
          environment: {
            'TMPDIR': (tmpDir ?? isolatedTmp).path,
            'PUB_CACHE': pubCacheDir.path,
            'PUB_HOSTED_URL': 'http://127.0.0.1:0',
            'SANDBOX_RUNNER': sandboxRunner.path,
            'RECORD_FILE': recordFile.path,
          },
        );
      }

      test(
        'scopes unpack writable mounts, omits raw-dartdoc, and rejects symlinks',
        () async {
          final outsideFile = File(p.join(tempDir.path, 'outside.txt'));
          await outsideFile.writeAsString('untouched');
          final outsideDir = await Directory(
            p.join(tempDir.path, 'outside-dir'),
          ).create();
          final outsideNested = File(p.join(outsideDir.path, 'keep.txt'));
          await outsideNested.writeAsString('keep');

          final runner = await writeFakeSandboxRunner('''
{
  printf 'PWD=%s\\n' "\$(pwd -P)"
  printf 'SANDBOX_OUTPUT=%s\\n' "\${SANDBOX_OUTPUT:-}"
  printf 'SANDBOX_OUTPUT_JSON=%s\\n' "\${SANDBOX_OUTPUT_JSON:-}"
  printf 'PUB_CACHE=%s\\n' "\${PUB_CACHE:-}"
  if [ -e ../raw-dartdoc ] || [ -L ../raw-dartdoc ]; then
    printf 'RAW_DARTDOC_EXISTS=true\\n'
  else
    printf 'RAW_DARTDOC_EXISTS=false\\n'
  fi
} > "\$RECORD_FILE"
mkdir -p sample-1.0.0
printf 'name: sample\\nversion: 1.0.0\\nenvironment:\\n  sdk: ">=3.0.0 <4.0.0"\\n' > sample-1.0.0/pubspec.yaml
ln -s '${outsideFile.path}' sample-1.0.0/file_link
ln -s '${outsideDir.path}' sample-1.0.0/dir_link
''');

          final result = await runSubprocess(runner);
          expect(result.exitCode, isNot(0));
          expect(
            '${result.stdout}\n${result.stderr}',
            contains('Symlinks and special files are not allowed'),
          );

          final recorded = <String, String>{};
          for (final line in await recordFile.readAsLines()) {
            final index = line.indexOf('=');
            recorded[line.substring(0, index)] = line.substring(index + 1);
          }
          final cwd = recorded['PWD']!;
          final workTempDir = p.dirname(cwd);
          final expectedCache = p.join(workTempDir, 'unpack-pub-cache');
          expect(p.basename(cwd), 'sample');
          expect(recorded['PUB_CACHE'], expectedCache);
          expect(recorded['SANDBOX_OUTPUT'], '$cwd:$expectedCache');
          expect(json.decode(recorded['SANDBOX_OUTPUT_JSON']!), [
            cwd,
            expectedCache,
          ]);
          expect(recorded['RAW_DARTDOC_EXISTS'], 'false');

          expect(
            await File(p.join(outDir.path, 'summary.json')).exists(),
            isFalse,
          );
          expect(await Directory(workTempDir).exists(), isFalse);
          expect(await outsideFile.readAsString(), 'untouched');
          expect(await outsideNested.readAsString(), 'keep');
        },
      );

      test('omits SANDBOX_OUTPUT when output paths contain a colon', () async {
        final colonTmp = await Directory(
          p.join(tempDir.path, 'tmp:colon'),
        ).create();
        final outsideFile = File(p.join(tempDir.path, 'outside.txt'));
        await outsideFile.writeAsString('untouched');

        final runner = await writeFakeSandboxRunner('''
{
  printf 'PWD=%s\\n' "\$(pwd -P)"
  printf 'SANDBOX_OUTPUT_SET=%s\\n' "\${SANDBOX_OUTPUT+yes}"
  printf 'SANDBOX_OUTPUT_JSON=%s\\n' "\${SANDBOX_OUTPUT_JSON:-}"
} > "\$RECORD_FILE"
mkdir -p sample-1.0.0
ln -s '${outsideFile.path}' sample-1.0.0/file_link
''');

        final result = await runSubprocess(runner, tmpDir: colonTmp);
        expect(result.exitCode, isNot(0));
        expect(
          '${result.stdout}\n${result.stderr}',
          contains('Symlinks and special files are not allowed'),
        );

        final recorded = <String, String>{};
        for (final line in await recordFile.readAsLines()) {
          final index = line.indexOf('=');
          recorded[line.substring(0, index)] = line.substring(index + 1);
        }
        final cwd = recorded['PWD']!;
        final workTempDir = p.dirname(cwd);
        final expectedCache = p.join(workTempDir, 'unpack-pub-cache');
        expect(cwd, contains(':'));
        expect(recorded['SANDBOX_OUTPUT_SET'], isEmpty);
        expect(json.decode(recorded['SANDBOX_OUTPUT_JSON']!), [
          cwd,
          expectedCache,
        ]);
        expect(await Directory(workTempDir).exists(), isFalse);
      });

      test('rejects symlinked pubspec.yaml and cleans up temp dir', () async {
        final outsidePubspec = File(p.join(tempDir.path, 'outside.yaml'));
        await outsidePubspec.writeAsString(
          'name: sample\nversion: 1.0.0\nenvironment:\n  sdk: ">=3.0.0 <4.0.0"\n',
        );
        final runner = await writeFakeSandboxRunner('''
printf '%s\\n' "\$(pwd -P)" > "\$RECORD_FILE"
mkdir -p sample-1.0.0
ln -s '${outsidePubspec.path}' sample-1.0.0/pubspec.yaml
''');

        final result = await runSubprocess(runner);
        expect(result.exitCode, isNot(0));
        expect(
          '${result.stdout}\n${result.stderr}',
          contains('Symlinks and special files are not allowed'),
        );
        final workTempDir = p.dirname((await recordFile.readAsString()).trim());
        expect(await Directory(workTempDir).exists(), isFalse);
        expect(await outsidePubspec.exists(), isTrue);
      });

      test('rejects pre-existing raw-dartdoc entry after unpack', () async {
        final outsideDir = await Directory(
          p.join(tempDir.path, 'outside-doc'),
        ).create();
        final runner = await writeFakeSandboxRunner('''
printf '%s\\n' "\$(pwd -P)" > "\$RECORD_FILE"
mkdir -p sample-1.0.0
printf 'name: sample\\nversion: 1.0.0\\nenvironment:\\n  sdk: ">=3.0.0 <4.0.0"\\n' > sample-1.0.0/pubspec.yaml
ln -s '${outsideDir.path}' ../raw-dartdoc
''');

        final result = await runSubprocess(runner);
        expect(result.exitCode, isNot(0));
        expect(
          '${result.stdout}\n${result.stderr}',
          contains('Dartdoc output directory already exists'),
        );
        final workTempDir = p.dirname((await recordFile.readAsString()).trim());
        expect(await Directory(workTempDir).exists(), isFalse);
        expect(await outsideDir.list().toList(), isEmpty);
      });
    },
    skip: Platform.isWindows ? 'Requires POSIX shell and symlinks' : false,
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
