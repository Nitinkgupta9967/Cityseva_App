class Comment {
  final String id;
  final String user;
  final String text;
  final String time;

  Comment({
    required this.id,
    required this.user,
    required this.text,
    required this.time,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'user': user,
    'text': text,
    'time': time,
  };

  factory Comment.fromJson(Map<String, dynamic> json) => Comment(
    id: json['id'],
    user: json['user'],
    text: json['text'],
    time: json['time'],
  );
}

class IssueModel {
  final String id;
  final String type;
  final String description;
  final String location;
  final double latitude;
  final double longitude;
  final String photo;
  int upvotes;
  int downvotes;
  List<Comment> comments;
  String status;
  final String time;
  final String reporter;
  final String reporterPhoto;
  final String severity;

  IssueModel({
    required this.id,
    required this.type,
    required this.description,
    required this.location,
    required this.latitude,
    required this.longitude,
    required this.photo,
    this.upvotes = 0,
    this.downvotes = 0,
    List<Comment>? comments,
    this.status = 'Open',
    required this.time,
    required this.reporter,
    required this.reporterPhoto,
    required this.severity,
  }) : comments = comments ?? [];

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type,
    'description': description,
    'location': location,
    'latitude': latitude,
    'longitude': longitude,
    'photo': photo,
    'upvotes': upvotes,
    'downvotes': downvotes,
    'comments': comments.map((e) => e.toJson()).toList(),
    'status': status,
    'time': time,
    'reporter': reporter,
    'reporterPhoto': reporterPhoto,
    'severity': severity,
  };

  factory IssueModel.fromJson(Map<String, dynamic> json) => IssueModel(
    id: json['id'],
    type: json['type'],
    description: json['description'],
    location: json['location'],
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
    photo: json['photo'],
    upvotes: json['upvotes'] ?? 0,
    downvotes: json['downvotes'] ?? 0,
    comments: (json['comments'] as List?)?.map((e) => Comment.fromJson(e)).toList() ?? [],
    status: json['status'] ?? 'Open',
    time: json['time'],
    reporter: json['reporter'],
    reporterPhoto: json['reporterPhoto'] ?? 'https://i.pravatar.cc/150?u=nitin',
    severity: json['severity'],
  );
}
