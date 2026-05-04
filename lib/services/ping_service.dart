import 'dart:async';
import 'dart:io';

/// Performs a TCP-connect "ping" to (host, port) since ICMP usually requires
/// elevated privileges. Returns null on failure or timeout.
class PingService {
  Future<int?> tcpPing(
    String host,
    int port, {
    Duration timeout = const Duration(seconds: 2),
  }) async {
    final sw = Stopwatch()..start();
    try {
      final socket = await Socket.connect(host, port, timeout: timeout);
      sw.stop();
      socket.destroy();
      return sw.elapsedMilliseconds;
    } on SocketException {
      return null;
    } on TimeoutException {
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Ping multiple servers concurrently with a configurable concurrency cap.
  Stream<MapEntry<String, int?>> pingMany(
    Iterable<({String id, String host, int port})> targets, {
    int concurrency = 16,
  }) async* {
    final controller = StreamController<MapEntry<String, int?>>();
    var active = 0;
    final iterator = targets.iterator;
    var done = false;

    Future<void> spawn() async {
      while (iterator.moveNext()) {
        final t = iterator.current;
        active++;
        () async {
          final ms = await tcpPing(t.host, t.port);
          controller.add(MapEntry(t.id, ms));
          active--;
          if (active < concurrency) {
            await spawn();
          } else if (done && active == 0) {
            await controller.close();
          }
        }();
        if (active >= concurrency) return;
      }
      done = true;
      if (active == 0) await controller.close();
    }

    unawaited(spawn());
    yield* controller.stream;
  }
}
