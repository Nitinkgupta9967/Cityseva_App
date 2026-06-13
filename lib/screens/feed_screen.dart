import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/issues_provider.dart';
import '../providers/user_provider.dart';
import '../widgets/issue_card.dart';

class FeedScreen extends StatelessWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final issues = context.watch<IssuesProvider>().issues;
    final userProfile = context.watch<UserProvider>().profile;
    
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.campaign, color: Color(0xFFB22300)),
            const SizedBox(width: 8),
            const Text(
              'CivicAlert',
              style: TextStyle(
                color: Color(0xFFB22300),
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none, color: Colors.grey),
            onPressed: () {},
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: GestureDetector(
              onTap: () => context.read<IssuesProvider>().setTabIndex(4), // Navigate to Profile
              child: CircleAvatar(
                radius: 16,
                backgroundColor: Colors.grey[300],
                backgroundImage: _buildProfileImage(userProfile.photoUrl),
              ),
            ),
          ),
        ],
        backgroundColor: Colors.white,
        elevation: 0.5,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: issues.length,
        itemBuilder: (_, i) => IssueCard(issue: issues[i]),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.read<IssuesProvider>().setTabIndex(1),
        backgroundColor: const Color(0xFFB22300),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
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
}
