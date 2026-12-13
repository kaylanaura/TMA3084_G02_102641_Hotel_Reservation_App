import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:free_map/free_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';

const _fcsit = LatLng(1.46829, 110.42905);
const _key = String.fromEnvironment('MAPTILER_KEY');

class MapButton extends StatelessWidget {
  const MapButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Hotel map',
    icon: const Icon(Icons.map),
    onPressed: () => Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => const MapPage()),
    ),
  );
}

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final _map = MapController();
  final _hotels = FirebaseFirestore.instance.collection('hotels').snapshots();
  List<Map<String, dynamic>> _latest = [];
  LatLng? _me;
  String _message = 'Tap Locate me to find the nearest hotel.';

  LatLng _point(Map<String, dynamic> h) => LatLng(
    (h['latitude'] as num).toDouble(),
    (h['longitude'] as num).toDouble(),
  );

  Future<void> _locate() async {
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _say('Location permission denied. Allow it to find hotels near you.');
        return;
      }
      final position = await Geolocator.getCurrentPosition();
      if (!mounted) return;
      final me = LatLng(position.latitude, position.longitude);
      var text = 'No hotels found.';
      var best = double.infinity;
      for (final hotel in _latest) {
        final spot = _point(hotel);
        final metres = Geolocator.distanceBetween(
          me.latitude,
          me.longitude,
          spot.latitude,
          spot.longitude,
        );
        if (metres < best) {
          best = metres;
          text =
              'Nearest hotel: ${hotel['name']} '
              '(${(metres / 1000).toStringAsFixed(2)} km)';
        }
      }
      setState(() {
        _me = me;
        _message = text;
      });
      _map.move(me, 15);
    } catch (_) {
      _say('Could not get your location. Check that location is on.');
    }
  }

  void _say(String text) {
    if (mounted) setState(() => _message = text);
  }

  void _zoom(double step) =>
      _map.move(_map.camera.center, _map.camera.zoom + step);

  Widget _button(String tip, IconData icon, VoidCallback onPressed) =>
      IconButton.filled(tooltip: tip, icon: Icon(icon), onPressed: onPressed);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hotel Map')),
      body: StreamBuilder(
        stream: _hotels,
        builder: (context, snapshot) {
          _latest = snapshot.data?.docs.map((d) => d.data()).toList() ?? [];
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(_message),
              ),
              Expanded(
                child: FlutterMap(
                  mapController: _map,
                  options: const MapOptions(
                    initialCenter: _fcsit,
                    initialZoom: 15,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://api.maptiler.com/maps/openstreetmap/'
                          '{z}/{x}/{y}.jpg?key=$_key',
                      userAgentPackageName:
                          'com.example.hotel_reservation_app',
                    ),
                    MarkerLayer(
                      markers: [
                        for (final hotel in _latest)
                          Marker(
                            point: _point(hotel),
                            child: Tooltip(
                              message: '${hotel['name']}',
                              child: const Icon(
                                Icons.hotel,
                                color: Colors.red,
                                size: 32,
                              ),
                            ),
                          ),
                        if (_me != null)
                          Marker(
                            point: _me!,
                            child: const Icon(
                              Icons.my_location,
                              color: Colors.blue,
                            ),
                          ),
                      ],
                    ),
                    const Align(
                      alignment: Alignment.bottomLeft,
                      child: Text('© MapTiler © OpenStreetMap contributors'),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Wrap(
                  spacing: 12,
                  children: [
                    _button('Zoom in', Icons.add, () => _zoom(1)),
                    _button('Zoom out', Icons.remove, () => _zoom(-1)),
                    _button(
                      'Back to FCSIT',
                      Icons.school,
                      () => _map.move(_fcsit, 15),
                    ),
                    _button('Locate me', Icons.gps_fixed, _locate),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
