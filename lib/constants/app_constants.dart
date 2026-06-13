const List<String> issueTypes = [
  'Pothole', 'Garbage', 'Streetlight',
  'Waterlogging', 'Open Drain', 'Broken Road',
  'Noise Pollution', 'Other'
];

const List<String> severityLevels = [
  'Low', 'Medium', 'High', 'Emergency'
];

const Map<String, int> typeColors = {
  'Pothole':      0xFFFF6B35,
  'Garbage':      0xFF7CB342,
  'Streetlight':  0xFFF9A825,
  'Waterlogging': 0xFF1E88E5,
  'Open Drain':   0xFF00ACC1,
  'Broken Road':  0xFF8D6E63,
  'Other':        0xFF8E24AA,
};

const Map<String, int> severityColors = {
  'Low':       0xFF7CB342,
  'Medium':    0xFFF9A825,
  'High':      0xFFFB8C00,
  'Emergency': 0xFFE53935,
};

const Map<String, int> statusColors = {
  'Open':        0xFFE53935,
  'In Progress': 0xFF1E88E5,
  'Resolved':    0xFF43A047,
};

const primaryRed = 0xFFE8380D;
