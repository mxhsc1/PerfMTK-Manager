import 'package:flutter_test/flutter_test.dart';
import 'package:manager/core/platform/perfmtk_paths.dart';
import 'package:manager/features/network/data/network_tweaks_repository.dart';

import '../../support/fakes.dart';

void main() {
  group('NetworkTweaksRepositoryImpl.parseEnabled', () {
    test('recognises on values', () {
      expect(NetworkTweaksRepositoryImpl.parseEnabled('NETWORK_TWEAKS=on\n'), isTrue);
      expect(NetworkTweaksRepositoryImpl.parseEnabled('NETWORK_TWEAKS=ON'), isTrue);
      expect(NetworkTweaksRepositoryImpl.parseEnabled('NETWORK_TWEAKS="on"\r\n'), isTrue);
      expect(NetworkTweaksRepositoryImpl.parseEnabled('  NETWORK_TWEAKS=1'), isTrue);
    });

    test('everything else is off', () {
      expect(NetworkTweaksRepositoryImpl.parseEnabled(''), isFalse);
      expect(NetworkTweaksRepositoryImpl.parseEnabled('NETWORK_TWEAKS=off'), isFalse);
      expect(NetworkTweaksRepositoryImpl.parseEnabled('NETWORK_TWEAKS='), isFalse);
      expect(NetworkTweaksRepositoryImpl.parseEnabled('banner\nsomething'), isFalse);
    });

    test('last assignment wins', () {
      expect(
        NetworkTweaksRepositoryImpl.parseEnabled('NETWORK_TWEAKS=off\nNETWORK_TWEAKS=on'),
        isTrue,
      );
    });
  });

  group('NetworkTweaksRepositoryImpl', () {
    test('isEnabled reads ext.conf through the shell', () async {
      final shell = FakeShell((_) => 'NETWORK_TWEAKS=on\n');
      final repo = NetworkTweaksRepositoryImpl(gateway: fakeGateway(shell: shell));

      expect(await repo.isEnabled(), isTrue);
      expect(shell.commands.single, contains(PerfMtkPaths.extConf));
    });

    test('isEnabled is false when the shell fails', () async {
      final repo = NetworkTweaksRepositoryImpl(
        gateway: fakeGateway(shell: FailingShell()),
      );
      expect(await repo.isEnabled(), isFalse);
    });

    test('setEnabled writes the requested value', () async {
      final shell = FakeShell();
      final repo = NetworkTweaksRepositoryImpl(gateway: fakeGateway(shell: shell));

      await repo.setEnabled(true);
      await repo.setEnabled(false);

      expect(shell.commands[0], contains('NETWORK_TWEAKS=on'));
      expect(shell.commands[0], contains(PerfMtkPaths.extConf));
      expect(shell.commands[1], contains('NETWORK_TWEAKS=off'));
    });

    test('setEnabled propagates root failures', () async {
      final repo = NetworkTweaksRepositoryImpl(
        gateway: fakeGateway(shell: FailingShell()),
      );
      expect(() => repo.setEnabled(true), throwsException);
    });
  });
}
