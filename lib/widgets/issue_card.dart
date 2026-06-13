import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/issue_model.dart';
import '../providers/issues_provider.dart';
import '../constants/app_constants.dart';

class IssueCard extends StatefulWidget {
  final IssueModel issue;
  const IssueCard({super.key, required this.issue});

  @override
  State<IssueCard> createState() => _IssueCardState();
}

class _IssueCardState extends State<IssueCard> {
  String? _voted;
  final _commentCtrl = TextEditingController();

  bool get isNetworkImage => widget.issue.photo.startsWith('http');
  bool get isAssetImage => widget.issue.photo.startsWith('assets/');

  @override
  Widget build(BuildContext context) {
    final issue = widget.issue;
    final statusColor = Color(statusColors[issue.status] ?? 0xFF999999);
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white, 
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE7E8E9)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        // --- Header ---
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: const Color(0xFFFFDAD2), 
              backgroundImage: _buildProfileImage(issue.reporterPhoto),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(issue.reporter, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: Color(0xFF191C1D))),
              Text(issue.time, style: const TextStyle(color: Color(0xFF5F6368), fontSize: 12)),
            ])),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'delete') {
                  context.read<IssuesProvider>().deleteIssue(issue.id);
                }
              },
              icon: const Icon(Icons.more_vert, color: Color(0xFF5F6368)),
              itemBuilder: (BuildContext context) => [
                const PopupMenuItem<String>(
                  value: 'delete',
                  child: Text('Delete post', style: TextStyle(color: Colors.red)),
                ),
              ],
            ),
            const SizedBox(width: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1), 
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                issue.status.toUpperCase(), 
                style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 0.5),
              ),
            ),
          ]),
        ),

        // --- Photo ---
        ClipRRect(
          child: SizedBox(
            height: 220,
            width: double.infinity,
            child: _buildImage(issue.photo),
          ),
        ),

        // --- Badges ---
        Padding(
          padding: const EdgeInsets.all(10),
          child: Wrap(spacing: 8, children: [
            _Badge(label: issue.type, color: Color(typeColors[issue.type] ?? 0xFF8E24AA)),
            _Badge(label: issue.severity, color: Color(severityColors[issue.severity] ?? 0xFF999999)),
          ]),
        ),

        // --- Location ---
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(children: [
            const Icon(Icons.location_on, color: Color(0xFFE8380D), size: 14),
            const SizedBox(width: 4),
            Text(issue.location, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ]),
        ),

        // --- Description ---
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
          child: Text(issue.description, style: const TextStyle(fontSize: 14, color: Color(0xFF333333), height: 1.4)),
        ),

        // --- Actions ---
        Container(
          decoration: const BoxDecoration(border: Border(top: BorderSide(color: Color(0xFFF1F3F4)))),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(children: [
            _ActionBtn(icon: Icons.arrow_upward, label: '${issue.upvotes}',
              color: _voted == 'up' ? const Color(0xFFB22300) : const Color(0xFF5F6368),
              onTap: () { if (_voted != 'up') { context.read<IssuesProvider>().upvote(issue.id); setState(() => _voted = 'up'); } }),
            const SizedBox(width: 8),
            _ActionBtn(icon: Icons.arrow_downward, label: '',
              color: _voted == 'down' ? Colors.blue : const Color(0xFF5F6368),
              onTap: () { if (_voted != 'down') { context.read<IssuesProvider>().downvote(issue.id); setState(() => _voted = 'down'); } }),
            const SizedBox(width: 24),
            _ActionBtn(icon: Icons.chat_bubble_outline, label: '${issue.comments.length}', color: const Color(0xFF5F6368),
              onTap: () => _showComments(context)),
            const Spacer(),
            _ActionBtn(icon: Icons.share_outlined, label: '', color: const Color(0xFF5F6368), onTap: () {}),
          ]),
        ),

      ]),
    );
  }

  Widget _buildImage(String path) {
    if (path.startsWith('http')) {
      return Image.network(path, fit: BoxFit.cover, errorBuilder: _err, frameBuilder: _frame);
    } else if (path.startsWith('assets/')) {
      return Image.asset(path, fit: BoxFit.cover, errorBuilder: _err, frameBuilder: _frame);
    } else {
      return Image.file(File(path), fit: BoxFit.cover, errorBuilder: _err, frameBuilder: _frame);
    }
  }

  ImageProvider _buildProfileImage(String path) {
    if (path.startsWith('http')) {
      return NetworkImage(path);
    } else if (path.startsWith('assets/')) {
      return AssetImage(path);
    } else {
      return FileImage(File(path));
    }
  }

  Widget _err(context, error, stackTrace) => Container(
    color: const Color(0xFFEDEEEF),
    child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(Icons.broken_image_outlined, color: Colors.grey, size: 32),
      SizedBox(height: 8),
      Text('Image unavailable', style: TextStyle(color: Colors.grey, fontSize: 12)),
    ]),
  );

  Widget _frame(context, child, frame, wasSynchronouslyLoaded) {
    if (wasSynchronouslyLoaded) return child;
    return AnimatedOpacity(
      opacity: frame == null ? 0 : 1,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      child: child,
    );
  }

  void _showComments(BuildContext context) {
    final issue = widget.issue;
    showModalBottomSheet(
      context: context, isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
          padding: const EdgeInsets.all(20),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 14),
            Text('Comments (${issue.comments.length})', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 250),
              child: issue.comments.isEmpty
                ? const Center(child: Padding(padding: EdgeInsets.all(24), child: Text('No comments yet!', style: TextStyle(color: Colors.grey))))
                : ListView.builder(
                    shrinkWrap: true, itemCount: issue.comments.length,
                    itemBuilder: (_, i) {
                      final c = issue.comments[i];
                      return ListTile(
                        leading: CircleAvatar(backgroundColor: const Color(0xFFE8380D), child: Text(c.user[0], style: const TextStyle(color: Colors.white))),
                        title: Text(c.user, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                        subtitle: Text(c.text),
                      );
                    }),
            ),
            const Divider(),
            Row(children: [
              Expanded(child: TextField(controller: _commentCtrl, decoration: InputDecoration(hintText: 'Add a comment...', border: OutlineInputBorder(borderRadius: BorderRadius.circular(22)), contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10)))),
              const SizedBox(width: 10),
              CircleAvatar(
                backgroundColor: const Color(0xFFE8380D), radius: 22,
                child: IconButton(icon: const Icon(Icons.send, color: Colors.white, size: 18), onPressed: () {
                  if (_commentCtrl.text.trim().isNotEmpty) {
                    context.read<IssuesProvider>().addComment(issue.id, _commentCtrl.text.trim());
                    _commentCtrl.clear();
                    Navigator.pop(context);
                  }
                }),
              ),
            ]),
          ]),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _ActionBtn({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(children: [
        Icon(icon, color: color, size: 22),
        if (label.isNotEmpty) ...[const SizedBox(width: 4), Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 14))],
      ]),
    );
  }
}
