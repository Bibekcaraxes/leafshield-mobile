import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:leafshield_tomato_ai/core/api_client.dart';
import 'package:leafshield_tomato_ai/core/token_store.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  bool loading = true;
  String? error;
  List<dynamic> scans = [];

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
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final res = await ApiClient.get("/api/scans", auth: true);

      // Handle token expired / unauthorized
      if (ApiClient.isUnauthorized(res)) {
        await TokenStore.clearToken();
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Session expired. Please login again.")),
        );

        // Navigate to root (Splash/Login)
        Navigator.of(context).pushNamedAndRemoveUntil("/", (route) => false);
        return;
      }

      if (res.statusCode != 200) {
        setState(() => error = res.body);
        return;
      }

      scans = jsonDecode(res.body) as List<dynamic>;
    } catch (e) {
      error = e.toString();
    } finally {
      setState(() => loading = false);
    }
  }

  Future<void> clearHistory() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Clear history?"),
        content: const Text("This will delete all your scan history."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Delete"),
          ),
        ],
      ),
    );

    if (ok != true) return;

    setState(() {
      loading = true;
      error = null;
    });

    try {
      final res = await ApiClient.delete("/api/scans", auth: true);

      // Handle token expired / unauthorized
      if (ApiClient.isUnauthorized(res)) {
        await TokenStore.clearToken();
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Session expired. Please login again.")),
        );

        Navigator.of(context).pushNamedAndRemoveUntil("/", (route) => false);
        return;
      }

      if (res.statusCode != 200) {
        setState(() => error = res.body);
        return;
      }

      scans = [];

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("History cleared")),
      );
    } catch (e) {
      error = e.toString();
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Scan History"),
        actions: [
          IconButton(
            onPressed: loading ? null : clearHistory,
            icon: const Icon(Icons.delete),
            tooltip: "Clear history",
          )
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? Center(child: Text(error!, style: const TextStyle(color: Colors.red)))
              : scans.isEmpty
                  ? const Center(child: Text("No scans yet"))
                  : RefreshIndicator(
                      onRefresh: loadHistory,
                      child: ListView.builder(
                        itemCount: scans.length,
                        itemBuilder: (_, i) {
                          final s = scans[i] as Map<String, dynamic>;
                          final title =
                              (s["disease_name"] ?? s["predicted_label"] ?? "").toString();
                          final conf = (s["confidence"] ?? "").toString();
                          final dt = _formatIso(s["created_at"]?.toString());

                          return ListTile(
                            title: Text(title),
                            subtitle: Text("Confidence: $conf%"),
                            trailing: Text(dt, style: const TextStyle(fontSize: 12)),
                          );
                        },
                      ),
                    ),
    );
  }
}