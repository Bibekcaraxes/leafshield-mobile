import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:leafshield_tomato_ai/core/api_client.dart';

class DiseaseDetailScreen extends StatefulWidget {
  final String slug;
  final String title;

  const DiseaseDetailScreen({super.key, required this.slug, required this.title});

  @override
  State<DiseaseDetailScreen> createState() => _DiseaseDetailScreenState();
}

class _DiseaseDetailScreenState extends State<DiseaseDetailScreen> {
  bool loading = true;
  String? error;

  String? symptoms;
  String? prevention;
  String? treatment;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final res = await ApiClient.get("/api/diseases/${widget.slug}");
      if (res.statusCode != 200) {
        setState(() => error = res.body);
        return;
      }
      final json = jsonDecode(res.body) as Map<String, dynamic>;
      symptoms = json["symptoms"]?.toString();
      prevention = json["prevention"]?.toString();
      treatment = json["treatment"]?.toString();
    } catch (e) {
      error = e.toString();
    } finally {
      setState(() => loading = false);
    }
  }

  Widget _section(String title, String? body) {
    if (body == null || body.trim().isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
          const SizedBox(height: 6),
          Text(body),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? Center(child: Text(error!, style: const TextStyle(color: Colors.red)))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _section("Symptoms", symptoms),
                    _section("Prevention", prevention),
                    _section("Treatment", treatment),
                  ],
                ),
    );
  }
}