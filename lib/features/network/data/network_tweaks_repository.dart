import 'package:manager/core/logging/app_logger.dart';
import 'package:manager/core/platform/daemon_gateway.dart';
import 'package:manager/core/platform/perfmtk_paths.dart';

/// Reads and writes the network optimisation switch used by `perfmtk-ext.sh`
/// (`NETWORK_TWEAKS=on|off` in the module's `config/ext.conf`).
abstract class NetworkTweaksRepository {
  /// Whether network optimisations are switched on (false when unset).
  Future<bool> isEnabled();

  /// Persists the switch; throws when the root shell fails.
  Future<void> setEnabled(bool enabled);
}

class NetworkTweaksRepositoryImpl implements NetworkTweaksRepository {
  static const String _tag = 'NetworkTweaksRepository';
  static const String _key = 'NETWORK_TWEAKS';

  final DaemonGateway _gateway;

  const NetworkTweaksRepositoryImpl({required DaemonGateway gateway})
    : _gateway = gateway;

  @override
  Future<bool> isEnabled() async {
    try {
      final out = await _gateway.shell(
        "grep -E '^[[:space:]]*$_key=' ${PerfMtkPaths.extConf} 2>/dev/null"
        ' | tail -n 1 || true',
      );
      return parseEnabled(out);
    } on Exception catch (e) {
      AppLogger.debug(_tag, 'read failed: $e');
      return false;
    }
  }

  @override
  Future<void> setEnabled(bool enabled) async {
    final value = enabled ? 'on' : 'off';
    final file = PerfMtkPaths.extConf;
    await _gateway.shell(
      'mkdir -p ${PerfMtkPaths.configDir} && '
      '{ [ -f $file ] || : > $file; } && '
      "if grep -q '^$_key=' $file; then "
      "sed -i 's/^$_key=.*/$_key=$value/' $file; "
      "else printf '\\n$_key=$value\\n' >> $file; fi",
    );
  }

  /// Interprets the output of the grep above (`NETWORK_TWEAKS=on`, possibly
  /// quoted, padded or CRLF-terminated). Anything but an "on" value is off.
  static bool parseEnabled(String raw) {
    final line = raw
        .split('\n')
        .map((l) => l.trim())
        .lastWhere((l) => l.startsWith(_key), orElse: () => '');
    if (line.isEmpty) return false;
    final value = line
        .substring(line.indexOf('=') + 1)
        .replaceAll(RegExp('["\']'), '')
        .trim()
        .toLowerCase();
    return const {'on', '1', 'true', 'yes'}.contains(value);
  }
}
