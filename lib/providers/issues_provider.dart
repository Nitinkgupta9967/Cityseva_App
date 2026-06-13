import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/issue_model.dart';

class IssuesProvider extends ChangeNotifier {
  List<IssueModel> _issues = [];
  bool _isLoading = true;

  IssuesProvider() {
    _loadFromPrefs();
  }

  final List<IssueModel> _defaultIssues = [
    IssueModel(
      id: '1', type: 'Streetlight',
      description: 'Single arm of the dual streetlight is not functioning. Area is partially dark.',
      location: 'Civil Lines, Nagpur',
      latitude: 21.1458, longitude: 79.0882,
      photo: 'assets/images/streetlight_1.jpg',
      upvotes: 12, downvotes: 1,
      comments: [],
      status: 'Open', time: '1h ago', reporter: 'Rahul G.', 
      reporterPhoto: 'https://i.pravatar.cc/150?u=rahul', severity: 'Medium',
    ),
    IssueModel(
      id: '2', type: 'Streetlight',
      description: 'High mast light failure. Multiple bulbs are fused, causing safety concerns at the intersection.',
      location: 'Dharampeth, Nagpur',
      latitude: 21.1400, longitude: 79.0667,
      photo: 'assets/images/street_light_2.jpg',
      upvotes: 45, downvotes: 2,
      comments: [Comment(id: 'c1', user: 'Anjali', text: 'It\'s very dark here after 7 PM.', time: '30m ago')],
      status: 'In Progress', time: '3h ago', reporter: 'Sunil M.', 
      reporterPhoto: 'https://i.pravatar.cc/150?u=sunil', severity: 'High',
    ),
    IssueModel(
      id: '3', type: 'Garbage',
      description: 'Large pile of garbage accumulated on the roadside. Stray animals are spreading it further.',
      location: 'Sadar Bazar, Nagpur',
      latitude: 21.1545, longitude: 79.0811,
      photo: 'assets/images/garbage_!.jpg',
      upvotes: 28, downvotes: 0,
      comments: [],
      status: 'Open', time: '5h ago', reporter: 'Amit V.', 
      reporterPhoto: 'https://i.pravatar.cc/150?u=amit', severity: 'Medium',
    ),
    IssueModel(
      id: '4', type: 'Garbage',
      description: 'Overflowing community bin. Foul smell and unhygienic conditions in the residential area.',
      location: 'Ramdaspeth, Nagpur',
      latitude: 21.1372, longitude: 79.0747,
      photo: 'assets/images/garbage_2.jpg',
      upvotes: 67, downvotes: 4,
      comments: [Comment(id: 'c2', user: 'Vijay', text: 'Health hazard for kids!', time: '2h ago')],
      status: 'Open', time: '6h ago', reporter: 'Nisha K.', 
      reporterPhoto: 'https://i.pravatar.cc/150?u=nisha', severity: 'High',
    ),
    IssueModel(
      id: '5', type: 'Waterlogging',
      description: 'Severe waterlogging after brief rain. Pedestrians forced to wade through knee-deep water.',
      location: 'Manish Nagar, Nagpur',
      latitude: 21.0967, longitude: 79.0711,
      photo: 'assets/images/waterloggin_1.jpg',
      upvotes: 89, downvotes: 3,
      comments: [],
      status: 'Open', time: '2h ago', reporter: 'Sameer P.', 
      reporterPhoto: 'https://i.pravatar.cc/150?u=sameer', severity: 'Emergency',
    ),
    IssueModel(
      id: '6', type: 'Waterlogging',
      description: 'Main road flooded. Rickshaws and small vehicles struggling to pass.',
      location: 'Sitabuldi, Nagpur',
      latitude: 21.1441, longitude: 79.0833,
      photo: 'assets/images/waterloggin_2.jpg',
      upvotes: 152, downvotes: 7,
      comments: [Comment(id: 'c3', user: 'Rohan', text: 'Stuck in traffic for an hour!', time: '1h ago')],
      status: 'Open', time: '4h ago', reporter: 'Meera D.', 
      reporterPhoto: 'https://i.pravatar.cc/150?u=meera', severity: 'Emergency',
    ),
    IssueModel(
      id: '7', type: 'Pothole',
      description: 'Dangerous pothole on a sharp curve. Risk of accidents for two-wheelers.',
      location: 'Katol Road, Nagpur',
      latitude: 21.1700, longitude: 79.0500,
      photo: 'assets/images/pothole_1.png',
      upvotes: 110, downvotes: 2,
      comments: [],
      status: 'Open', time: '1d ago', reporter: 'Ajay T.', 
      reporterPhoto: 'https://i.pravatar.cc/150?u=ajay', severity: 'High',
    ),
    IssueModel(
      id: '8', type: 'Pothole',
      description: 'Multiple large potholes causing severe traffic slowdown on the highway stretch.',
      location: 'Amravati Road, Nagpur',
      latitude: 21.1500, longitude: 79.0200,
      photo: 'assets/images/pothole_2.png',
      upvotes: 248, downvotes: 5,
      comments: [Comment(id: 'c4', user: 'Sanjay', text: 'My car tire got damaged here.', time: '5h ago')],
      status: 'Open', time: '2d ago', reporter: 'Vikram B.', 
      reporterPhoto: 'https://i.pravatar.cc/150?u=vikram', severity: 'High',
    ),
  ];

  List<IssueModel> get issues => _issues;
  bool get isLoading => _isLoading;

  List<IssueModel> get trending =>
      [..._issues]..sort((a, b) => b.upvotes.compareTo(a.upvotes));

  int _currentTabIndex = 0;
  int get currentTabIndex => _currentTabIndex;

  void setTabIndex(int index) {
    _currentTabIndex = index;
    notifyListeners();
  }

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString('saved_issues');
    if (data != null) {
      final List decoded = jsonDecode(data);
      _issues = decoded.map((e) => IssueModel.fromJson(e)).toList();
    } else {
      _issues = List.from(_defaultIssues);
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> _saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final String data = jsonEncode(_issues.map((e) => e.toJson()).toList());
    await prefs.setString('saved_issues', data);
  }

  void addIssue(IssueModel issue) {
    _issues.insert(0, issue);
    _currentTabIndex = 0;
    _saveToPrefs();
    notifyListeners();
  }

  void deleteIssue(String id) {
    _issues.removeWhere((e) => e.id == id);
    _saveToPrefs();
    notifyListeners();
  }

  void upvote(String id) {
    final i = _issues.firstWhere((e) => e.id == id);
    i.upvotes++;
    _saveToPrefs();
    notifyListeners();
  }

  void downvote(String id) {
    final i = _issues.firstWhere((e) => e.id == id);
    i.downvotes++;
    _saveToPrefs();
    notifyListeners();
  }

  void addComment(String id, String text) {
    final i = _issues.firstWhere((e) => e.id == id);
    i.comments.add(Comment(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      user: 'You', text: text,
      time: 'Just now',
    ));
    _saveToPrefs();
    notifyListeners();
  }
}
