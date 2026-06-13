import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import '../providers/issues_provider.dart';
import '../constants/app_constants.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final issues = context.watch<IssuesProvider>().issues;

    final markers = issues.map((issue) {
      return Marker(
        markerId: MarkerId(issue.id),
        position: LatLng(issue.latitude, issue.longitude),
        infoWindow: InfoWindow(
          title: issue.type,
          snippet: '${issue.location} · ${issue.severity} · ${issue.status}',
        ),
        icon: BitmapDescriptor.defaultMarkerWithHue(
          issue.type == 'Pothole' ? BitmapDescriptor.hueOrange :
          issue.type == 'Garbage' ? BitmapDescriptor.hueGreen :
          issue.type == 'Streetlight' ? BitmapDescriptor.hueYellow :
          issue.type == 'Waterlogging' ? BitmapDescriptor.hueBlue :
          BitmapDescriptor.hueViolet,
        ),
      );
    }).toSet();

    return Scaffold(
      appBar: AppBar(title: const Text('Issue Map')),
      body: GoogleMap(
        initialCameraPosition: const CameraPosition(target: LatLng(21.1458, 79.0882), zoom: 12),
        markers: markers,
        myLocationButtonEnabled: true,
        zoomControlsEnabled: true,
      ),
    );
  }
}
