import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:leafshield_tomato_ai/l10n/app_localizations.dart';
import 'package:leafshield_tomato_ai/core/api_client.dart';
import 'package:leafshield_tomato_ai/core/token_store.dart';
import 'package:leafshield_tomato_ai/features/auth/login_screen.dart';
import 'package:leafshield_tomato_ai/core/error_handler.dart';


class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  bool loading = true;
  String? error;
  List<dynamic> scans = [];

  static const _dark = Color(0xFF0A3D0A);
  static const _mid = Color(0xFF2E7D32);

  @override
  void initState() {
    super.initState();
    loadHistory();
  }

  String _formatIso(String? iso) {
    if (iso == null) return "";
    return iso.replaceFirst("T", " ").split(".").first;
  }

  Future<void> loadHistory() async {
  setState(() { loading = true; error = null; });
  try {
    final res = await ApiClient.get("/api/scans", auth: true);
    if (ApiClient.isUnauthorized(res)) {
      await TokenStore.clearToken();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
      return;
    }
    if (res.statusCode != 200) {
      setState(() => error = ErrorHandler.getHttpMessage(
          res.statusCode, res.body, context));
      return;
    }
    setState(() => scans = jsonDecode(res.body) as List<dynamic>);
  } catch (e) {
    setState(() => error = ErrorHandler.getMessage(e, context));
  } finally {
    setState(() => loading = false);
  }
}

  Future<void> clearHistory() async {
    final l = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: Text(l.clearHistory,
            style: const TextStyle(fontWeight: FontWeight.w900)),
        content: Text(l.clearHistoryDesc),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.cancel,
                style: const TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: Text(l.delete),
          ),
        ],
      ),
    );

    if (ok != true) return;
    setState(() { loading = true; error = null; });

    try {
      final res = await ApiClient.delete("/api/scans", auth: true);
      if (ApiClient.isUnauthorized(res)) {
        await TokenStore.clearToken();
        if (!mounted) return;
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
        );
        return;
      }
      if (res.statusCode != 200) {
        setState(() => error = res.body);
        return;
      }
      setState(() => scans = []);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.historyCleared),
          backgroundColor: _mid,
        ),
      );
    } catch (e) {
      setState(() => error = e.toString());
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: const Color(0xFFF0F5F0),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          l.history,
          style: const TextStyle(
              fontWeight: FontWeight.w900, color: _dark),
        ),
        iconTheme: const IconThemeData(color: _dark),
        actions: [
          IconButton(
            onPressed: loading ? null : clearHistory,
            icon: const Icon(Icons.delete_outline),
            tooltip: l.clearHistory,
          ),
        ],
      ),
      body: loading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF2E7D32)))
          : error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline,
                            size: 48, color: Colors.red),
                        const SizedBox(height: 12),
                        Text(error!,
                            style:
                                const TextStyle(color: Colors.red),
                            textAlign: TextAlign.center),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: loadHistory,
                          child: Text(l.retry),
                        ),
                      ],
                    ),
                  ),
                )
              : scans.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('📋',
                              style: TextStyle(fontSize: 56)),
                          const SizedBox(height: 16),
                          Text(
                            l.noScans,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      color: _mid,
                      onRefresh: loadHistory,
                      child: ListView.separated(
                        padding: const EdgeInsets.all(14),
                        itemCount: scans.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 8),
                        itemBuilder: (_, i) {
                          final s =
                              scans[i] as Map<String, dynamic>;
                          final title = (s["disease_name"] ??
                                  s["predicted_label"] ??
                                  "")
                              .toString();
                          final conf =
                              (s["confidence"] ?? "").toString();
                          final dt = _formatIso(
                              s["created_at"]?.toString());
                          final isHealthy = title
                              .toLowerCase()
                              .contains('healthy');

                          return Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius:
                                  BorderRadius.circular(14),
                              border: Border.all(
                                  color: Colors.black
                                      .withOpacity(0.06)),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: isHealthy
                                          ? const Color(
                                              0xFFE8F5E9)
                                          : const Color(
                                              0xFFFFEBEE),
                                      borderRadius:
                                          BorderRadius.circular(
                                              12),
                                    ),
                                    child: Center(
                                      child: Text(
                                        isHealthy ? '🌿' : '🍂',
                                        style: const TextStyle(
                                            fontSize: 22),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment
                                              .start,
                                      children: [
                                        Text(
                                          title,
                                          style: const TextStyle(
                                            fontWeight:
                                                FontWeight.w800,
                                            fontSize: 14,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          '${l.confidence}: $conf%',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey[500],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    dt,
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: Colors.grey[400],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
    );
  }
}