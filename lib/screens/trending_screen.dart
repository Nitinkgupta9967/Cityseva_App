import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/issues_provider.dart';
import '../models/issue_model.dart';
import '../constants/app_constants.dart';

class TrendingScreen extends StatelessWidget {
  const TrendingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final issues = context.watch<IssuesProvider>().trending;
    return Scaffold(
      appBar: AppBar(title: const Text('🔥 Trending Issues')),
      backgroundColor: const Color(0xFFF0F0F0),
      body: ListView.builder(
        itemCount: issues.length,
        itemBuilder: (_, i) => _TrendingCard(issue: issues[i], rank: i + 1),
      ),
    );
  }
}

class _TrendingCard extends StatelessWidget {
  final IssueModel issue;
  final int rank;
  const _TrendingCard({required this.issue, required this.rank});

  @override
  Widget build(BuildContext context) {
    final medals = ['🥇', '🥈', '🥉'];
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(14),
        border: rank <= 3 ? const Border(left: BorderSide(color: Color(0xFFE8380D), width: 3)) : null,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 6)],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(children: [
          Text(rank <= 3 ? medals[rank - 1] : '#$rank', style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: issue.photo.startsWith('http')
                ? Image.network(issue.photo, width: 78, height: 78, fit: BoxFit.cover)
                : issue.photo.startsWith('assets/')
                    ? Image.asset(issue.photo, width: 78, height: 78, fit: BoxFit.cover)
                    : Image.file(File(issue.photo), width: 78, height: 78, fit: BoxFit.cover),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(color: Color(typeColors[issue.type] ?? 0xFF8E24AA), borderRadius: BorderRadius.circular(20)),
              child: Text(issue.type, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
            ),
            const SizedBox(height: 4),
            Row(children: [const Icon(Icons.location_on, size: 12, color: Color(0xFFE8380D)), const SizedBox(width: 2), Expanded(child: Text(issue.location, style: const TextStyle(color: Colors.grey, fontSize: 12), overflow: TextOverflow.ellipsis))]),
            const SizedBox(height: 2),
            Text(issue.description, style: const TextStyle(fontSize: 13, color: Color(0xFF333333)), maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 6),
            Row(children: [
              const Icon(Icons.arrow_upward, size: 15, color: Color(0xFFE8380D)),
              Text('${issue.upvotes}', style: const TextStyle(color: Color(0xFFE8380D), fontWeight: FontWeight.w800)),
              const SizedBox(width: 12),
              Text('${issue.comments.length} comments', style: const TextStyle(color: Colors.grey, fontSize: 12)),
            ]),
          ])),
        ]),
      ),
    );
  }
}
