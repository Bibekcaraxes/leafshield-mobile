import 'package:leafshield_tomato_ai/core/api_client.dart';
import 'package:leafshield_tomato_ai/core/local_scan_queue.dart';
import 'package:leafshield_tomato_ai/core/connectivity_service.dart';

class SyncService {
  static Future<void> syncPendingScans() async {
    final online = await ConnectivityService.isOnline();
    if (!online) return;

    final pending = await LocalScanQueue.getPending();
    if (pending.isEmpty) return;

    bool allSynced = true;

    for (final scan in pending) {
      try {
        final res = await ApiClient.postJson(
          '/api/scans',
          scan,
          auth: true,
        );
        if (res.statusCode != 201) {
          allSynced = false;
        }
      } catch (_) {
        allSynced = false;
      }
    }

    if (allSynced) {
      await LocalScanQueue.clear();
    }
  }
}