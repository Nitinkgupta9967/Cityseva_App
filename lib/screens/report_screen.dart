import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:provider/provider.dart';
import '../providers/issues_provider.dart';
import '../providers/user_provider.dart';
import '../models/issue_model.dart';
import '../constants/app_constants.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  File? _photo;
  String _type = '';
  String _severity = 'Medium';
  String _description = '';
  Position? _position;
  String _locationName = '';
  bool _locLoading = false;
  final _descController = TextEditingController();

  Future<void> _pickImage(ImageSource source) async {
    final img = await ImagePicker().pickImage(source: source, imageQuality: 80);
    if (img != null) setState(() => _photo = File(img.path));
  }

  Future<void> _getLocation() async {
    setState(() => _locLoading = true);
    try {
      bool enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        _snack('Location services are disabled.');
        setState(() => _locLoading = false);
        return;
      }

      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
        if (perm == LocationPermission.denied) {
          _snack('Location permissions are denied.');
          setState(() => _locLoading = false);
          return;
        }
      }

      if (perm == LocationPermission.deniedForever) {
        _snack('Location permissions are permanently denied.');
        setState(() => _locLoading = false);
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );
      
      final placemarks = await placemarkFromCoordinates(pos.latitude, pos.longitude);
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        setState(() {
          _position = pos;
          _locationName = '${p.street ?? ''}, ${p.locality ?? p.subAdministrativeArea ?? 'Nagpur'}';
          _locLoading = false;
        });
      } else {
        setState(() {
          _position = pos;
          _locationName = 'Lat: ${pos.latitude.toStringAsFixed(4)}, Lon: ${pos.longitude.toStringAsFixed(4)}';
          _locLoading = false;
        });
      }
    } catch (e) {
      _snack('Error detecting location: $e');
      setState(() => _locLoading = false);
    }
  }

  Future<void> _submit() async {
    if (_photo == null) { _snack('Please add a photo'); return; }
    if (_type.isEmpty) { _snack('Please select issue type'); return; }
    if (_position == null) { _snack('Please detect location'); return; }

    setState(() => _locLoading = true);

    try {
      // Save image permanently to Documents directory
      final directory = await getApplicationDocumentsDirectory();
      final String fileName = p.basename(_photo!.path);
      final File savedImage = await _photo!.copy('${directory.path}/$fileName');

      final userName = context.read<UserProvider>().profile.name;
      final userPhoto = context.read<UserProvider>().profile.photoUrl;

      context.read<IssuesProvider>().addIssue(IssueModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        type: _type,
        description: _descController.text.isEmpty ? 'No description' : _descController.text,
        location: _locationName,
        latitude: _position!.latitude,
        longitude: _position!.longitude,
        photo: savedImage.path,
        status: 'Open',
        time: 'Just now',
        reporter: userName,
        reporterPhoto: userPhoto,
        severity: _severity,
      ));

      _snack('✅ Issue reported!');
      setState(() {
        _photo = null;
        _type = '';
        _position = null;
        _locationName = '';
        _descController.clear();
        _locLoading = false;
      });
    } catch (e) {
      _snack('Error saving report: $e');
      setState(() => _locLoading = false);
    }
  }

  void _snack(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Report Issue')),
      backgroundColor: const Color(0xFFF0F0F0),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(children: [

          // --- Photo Section ---
          _SectionCard(title: '📷 Photo *', child: _photo != null
            ? Column(children: [
                ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.file(_photo!, height: 200, width: double.infinity, fit: BoxFit.cover)),
                TextButton(onPressed: () => _pickImage(ImageSource.gallery), child: const Text('Change Photo'))
              ])
            : Row(children: [
                Expanded(child: _PhotoButton(icon: Icons.camera_alt, label: 'Camera', onTap: () => _pickImage(ImageSource.camera))),
                const SizedBox(width: 12),
                Expanded(child: _PhotoButton(icon: Icons.photo_library, label: 'Gallery', onTap: () => _pickImage(ImageSource.gallery))),
              ])
          ),

          const SizedBox(height: 12),

          // --- Type Section ---
          _SectionCard(title: '🏷️ Issue Type *', child: Wrap(spacing: 8, runSpacing: 8,
            children: issueTypes.map((t) => ChoiceChip(
              label: Text(t), selected: _type == t,
              onSelected: (_) => setState(() => _type = t),
              selectedColor: const Color(0xFFB22300),
              labelStyle: TextStyle(color: _type == t ? Colors.white : Colors.black87, fontWeight: FontWeight.w600),
            )).toList(),
          )),

          const SizedBox(height: 12),

          // --- Severity Section ---
          _SectionCard(title: '⚠️ Severity', child: Wrap(spacing: 8, runSpacing: 8,
            children: severityLevels.map((s) => ChoiceChip(
              label: Text(s), selected: _severity == s,
              onSelected: (_) => setState(() => _severity = s),
              selectedColor: Color(severityColors[s]!),
              labelStyle: TextStyle(color: _severity == s ? Colors.white : Colors.black87, fontWeight: FontWeight.w600),
            )).toList(),
          )),

          const SizedBox(height: 12),

          // --- Location Section ---
          _SectionCard(title: '📍 Location *', child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(width: double.infinity, child: ElevatedButton.icon(
              onPressed: _locLoading ? null : _getLocation,
              icon: _locLoading ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.my_location),
              label: Text(_locLoading ? 'Detecting...' : 'Detect My Location'),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFB22300), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14)),
            )),
            if (_locationName.isNotEmpty)
              Container(margin: const EdgeInsets.only(top: 10), padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: const Color(0xFFFFF5F3), borderRadius: BorderRadius.circular(8)),
                child: Row(children: [
                  const Icon(Icons.location_on, color: Color(0xFFB22300), size: 16),
                  const SizedBox(width: 6),
                  Expanded(child: Text(_locationName, style: const TextStyle(fontSize: 13))),
                ]),
              ),
          ])),

          const SizedBox(height: 12),

          // --- Description Section ---
          _SectionCard(title: '📝 Description', child: TextField(
            controller: _descController,
            maxLines: 4, textAlignVertical: TextAlignVertical.top,
            decoration: InputDecoration(hintText: 'Describe the issue...', border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)), contentPadding: const EdgeInsets.all(12)),
          )),

          const SizedBox(height: 16),

          SizedBox(width: double.infinity, child: ElevatedButton.icon(
            onPressed: _submit,
            icon: const Icon(Icons.send),
            label: const Text('Submit Report', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFB22300), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
          )),

        ]),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;
  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity, padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 2))]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        child,
      ]),
    );
  }
}

class _PhotoButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _PhotoButton({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 28),
        decoration: BoxDecoration(border: Border.all(color: const Color(0xFFB22300), width: 2),
          borderRadius: BorderRadius.circular(12), color: const Color(0xFFFFF5F3)),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, color: const Color(0xFFB22300), size: 32),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(color: Color(0xFFB22300), fontWeight: FontWeight.w700)),
        ]),
      ),
    );
  }
}
