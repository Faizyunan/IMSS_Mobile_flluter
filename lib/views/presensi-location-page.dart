import 'dart:io' show Platform; // Untuk mendeteksi platform
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:imssmobile/views/presensi-capture-page.dart';
import 'package:latlong2/latlong.dart';
import 'package:location/location.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syncfusion_flutter_maps/maps.dart';

class PresensiLocationPage extends StatefulWidget {
  final String jenisPresensi;

  const PresensiLocationPage({super.key, required this.jenisPresensi});

  @override
  State<PresensiLocationPage> createState() => _PresensiLocationPageState();
}

class _PresensiLocationPageState extends State<PresensiLocationPage>
    with WidgetsBindingObserver {
  final Future<SharedPreferences> _prefs = SharedPreferences.getInstance();
  final MapController _mapController = MapController();
  late String _penempatan; // Untuk menyimpan nilai "penempatan"
  late String _bagian; // Untuk menyimpan nilai "bagian"
  bool _isCheckingLocationPermission = false;
  bool _isGPSRequested = false;
  bool _isLocationChecked = false;
  bool _isLoading = true;

  List<LatLng> _targetLocations = [];
  List<LatLng> _polygonTargetArea = []; // Untuk area polygon (trapesium)

  final double _allowedRadius = 70.0; // Radius 50 meter

  LocationData? _currentLocation;
  late MapZoomPanBehavior _zoomPanBehavior;

  int _currentTargetIndex = 0;
  bool _hasMovedToPolygon = false;
  bool _isInPolygonMode = false;

  // Fungsi hitung titik tengah polygon
  LatLng getPolygonCentroid(List<LatLng> points) {
    double latitude = 0;
    double longitude = 0;

    for (var point in points) {
      latitude += point.latitude;
      longitude += point.longitude;
    }

    int totalPoints = points.length;
    return LatLng(latitude / totalPoints, longitude / totalPoints);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _zoomPanBehavior = MapZoomPanBehavior(
      zoomLevel: 15,
      enablePanning: true,
      enablePinching: true,
      focalLatLng: _targetLocations.isNotEmpty
          ? MapLatLng(
          _targetLocations.first.latitude, _targetLocations.first.longitude)
          : MapLatLng(0, 0), // fallback jika list kosong
    );

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _loadPenempatan(); // Memuat "penempatan"
      _checkLocationPermission();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }


  Future<void> _loadPenempatan() async {
    final prefs = await _prefs;
    _penempatan = prefs.getString("penempatan") ?? "";
    _bagian = prefs.getString("bagian") ?? "";

    print("Penempatan: $_penempatan, Bagian: $_bagian");

    _targetLocations.clear();

    final penempatan = _penempatan.trim().toLowerCase();
    final bagian = _bagian.trim().toLowerCase();

    if (penempatan == "imss" ) {
      _targetLocations.addAll([
        LatLng(-7.642757, 111.529148), // Kantor Pusat Madiun
        LatLng(-7.6425647, 111.5294143), // Gudang Madiun
        LatLng(-7.617865, 111.525320), // INKA
        LatLng(-7.617550, 111.524087), // INKA
        LatLng(-7.616958, 111.524555), // INKA
        // LatLng(-7.670056, 111.530539,) //kaibon
      ]);
    } else if (penempatan == "pmu") {
      _targetLocations.addAll([
        LatLng(-7.642808, 111.553078), // periska multi usaha
      ]);
    } else if (penempatan == "solo" || penempatan == "yogyakarta" || penempatan == "klaten" )  {
      _targetLocations.addAll([
        LatLng(-7.789435, 110.363696), // Stasiun Jogja
        LatLng(-7.789458, 110.362762), // Stasiun Jogja
        LatLng(-7.790202, 110.374734), // Stasiun Lempuyangan
        LatLng(-7.790145, 110.375954), // Stasiun Lempuyangan
        LatLng(-7.5570165, 110.8214173), // Stasiun Solo Balapan
        LatLng(-7.5571366,110.8175208), //PUKRL Solo Balapan
        LatLng(-7.557039, 110.814924), //Depo Solo Balapan
        LatLng(-7.557113, 110.815808), //Depo Solo Balapan
        LatLng(-7.5623734, 110.8391714), // Stasiun Jebres
        LatLng(-7.5617525, 110.840185), // Depo Jebres
        LatLng(-7.7121908,110.6027592), // Stasiun Klaten
        LatLng(-7.5618734,110.7957213), // Stasiun Purwosari
        LatLng(-7.787551, 110.384071), // Balaiyasa Yogyakarta
        LatLng(-7.568150, 110.875219), // Stasiun Palur
        LatLng(-7.5894244,110.7444345), // Stasiun Gawok
      ]);
    } else if (penempatan == "jakarta") {
      _targetLocations.addAll([
        LatLng(-6.213633, 106.884390), // Depo rawa budak
        LatLng(-6.2136046,106.8854551), // Depo rawa budak
        LatLng(-6.213496, 106.886315), // Depo rawa budak
        LatLng(-6.134869, 106.823058), // Dipo Kereta Jakarta
        LatLng(-6.135291, 106.821987), // Dipo Kereta Jakarta
        LatLng(-6.135731, 106.820870), // Dipo Kereta Jakarta
        LatLng(-6.267085, 107.032685), // Heavy Maintenance
        LatLng(-6.2662873,107.030099), // Operation Control Center
        LatLng(-6.266491, 107.030871), // Operation Control Center
        LatLng(-6.245772, 106.871294), // Stasiun LRT Cawang
        LatLng(-6.204730, 106.825616), // Stasiun LRT Dukuh Atas
        LatLng(-6.373906, 106.895600), // Stasiun LRT Harjamukti
        LatLng(-6.264916, 107.026966), // Depo LRT Jabodebek
        LatLng(-6.263669, 107.021264), // Stasiun Jatimulya
        LatLng(-6.264125, 107.022095), // Stasiun Jatimulya 2
        LatLng(-6.209305, 106.830188), // Stasiun Setia Budi
        LatLng(-6.221442, 106.832283), // Stasiun Rasuna Said
        LatLng(-6.228786, 106.833240), // Stasiun Kuningan
        LatLng(-6.242042, 106.838513), // Stasiun Pancoran
        LatLng(-6.323741, 106.886412), // Stasiun LRT Ciracas
        LatLng(-6.243407, 106.857080), // Stasiun Cikoko
        LatLng(-6.243387, 106.864118), // Stasiun Ciliwung
        LatLng(-6.309472, 106.884355), // Kampung Rambutan
        LatLng(-6.292892, 106.880871), // Stasiun LRT Taman Mini
        LatLng(-6.245815, 106.887367), // Stasiun Halim
        LatLng(-6.257626, 106.927868), // Stasiun Jatibening Baru
        LatLng(-6.256540, 106.951923), // Stasiun Cikunir 1
        LatLng(-6.254602, 106.963091), // Stasiun Cikunir 2
        LatLng(-6.252786, 106.990220), // Stasiun Bekasi Barat
      ]);
    } else if (penempatan == "palembang") {
      _targetLocations.addAll([
        LatLng(-2.9923665,104.7482158), // Kantor LRT Kartini
        // LatLng(-2.988946, 104.762031), // Stasiun LRT Terpadu Ampera
        LatLng(-2.977091, 104.744986), // Stasiun bumi sriwijaya
        LatLng(-2.894129, 104.706109), // Stasiun Bandara
        LatLng(-2.9952407,104.7770134), // Kantor Divre 3
        LatLng(-3.036006, 104.794701), // Depo Palembang
        LatLng(-3.035363, 104.795035), //Depo
        LatLng(-3.031587, 104.790303), //Stasiun DJKA LRT Palembang
        LatLng(-3.044859, 104.738258), //Stasiun Kramasan
        // LatLng(-7.642757, 111.529148), // Kantor Pusat Madiun
        // LatLng(-7.670056, 111.530539,) //kaibon
      ]);
    } else if (penempatan == "depok") {
      _targetLocations.addAll([
        LatLng(-6.413293, 106.813849), // Gerbang Depo KRl Depok
        LatLng(-6.422211, 106.809847), // Depo KRL Depok
        LatLng(-6.423106, 106.809471), // Depo KRL Depok
      ]);
    } else if (penempatan == "semarang") {
      _targetLocations.addAll([
        LatLng(-6.973342, 110.413478), // Depo Semarang
        LatLng(-6.963449, 110.429177), // PUK Semarang
      ]);
    } else if (penempatan == "malang") {
      _targetLocations.addAll([
        LatLng(-7.9767625,112.636853), // Stasiun Malang
      ]);
    } else if (penempatan == "medan") {
      _targetLocations.addAll([
        LatLng(3.592003, 98.679938), // Depo Medan
      ]);
    } else if (penempatan == "bandung") {
      _targetLocations.addAll([
        LatLng(-6.9134348,107.5998266), // Depo Bandung
      ]);
    } else if (penempatan == "surabaya") {
      _targetLocations.addAll([
        LatLng(-7.234095, 112.754977), // Depo Sidotopo
        LatLng(-7.261946, 112.753780), // Balai Yasa Gubeng
        // LatLng(-7.265423, 112.752205), // STA Gubeng
        LatLng(-7.243656, 112.744500), // surabaya
        LatLng(-7.247786, 112.731631), // pasar turi
      ]);
    } else if (penempatan == "aceh") {
      _targetLocations.addAll([
        LatLng(5.259935, 96.965590), // Depo Aceh
      ]);
    } else if (penempatan == "padang") {
      _targetLocations.addAll([
        LatLng(-0.548304, 100.330880), //Padang
        LatLng(-0.547547, 100.331553), //Padang
      ]);
    } else if (penempatan == "makassar") {
      _polygonTargetArea.addAll([
        LatLng(-5.018950, 119.546838),
        LatLng(-5.019208, 119.547548),
        LatLng(-5.020709, 119.547019),
        LatLng(-5.020222, 119.546395),
      ]);
    } else if (penempatan == "inka") {
      _polygonTargetArea.addAll([
        LatLng(-7.615918, 111.524405),
        LatLng(-7.617939, 111.522832),
        LatLng(-7.618164, 111.531298),
        LatLng(-7.615875, 111.531453),
        LatLng(-7.615918, 111.524405),
      ]);
    } else if (penempatan == "banyuwangi") {
      _polygonTargetArea = [
        LatLng(-8.141180, 114.381822),
        LatLng(-8.148568, 114.381773),
        LatLng(-8.148673, 114.385223),
        LatLng(-8.141273, 114.385539),
      ];
    }

    print("Target Locations after load: $_targetLocations");

    setState(() {
      _currentTargetIndex = 0;
      _hasMovedToPolygon = false;
    });

  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_isLocationChecked) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _checkLocationPermission();
      });
    }
  }

  Future<void> _checkLocationPermission() async {
    if (_isCheckingLocationPermission) return;
    _isCheckingLocationPermission = true;

    Location location = Location();

    bool serviceEnabled = await location.serviceEnabled();
    if (!serviceEnabled && !_isGPSRequested) {
      _isGPSRequested = true;
      bool serviceEnabledResult = await location.requestService();
      if (!serviceEnabledResult) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Butuh akses GPS'),
        ));
        _isCheckingLocationPermission = false;
        _isGPSRequested = false;
        return;
      }
      await Future.delayed(Duration(milliseconds: 500));
      _isGPSRequested = false;
    } else if (!serviceEnabled) {
      _isCheckingLocationPermission = false;
      return;
    }

    PermissionStatus permissionGranted = await location.hasPermission();
    if (permissionGranted == PermissionStatus.denied) {
      permissionGranted = await location.requestPermission();
      if (permissionGranted != PermissionStatus.granted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Butuh akses GPS'),
        ));
        _isCheckingLocationPermission = false;
        return;
      }
    }

    setState(() {
      _isCheckingLocationPermission = false;
      _isLocationChecked = true;
    });

    await _getCurrentLocation();
  }

  Future<bool> _isUsingFakeGPS(LocationData locationData) async {
    if (Platform.isAndroid) {
      return locationData.isMock ?? false;
    }
    return false;
  }

  Future<LocationData?> _getCurrentLocation() async {
    // Jika sudah ada lokasi, hentikan permintaan baru
    if (_currentLocation != null) {
      return _currentLocation;
    }

    Location location = Location();
    _currentLocation = await location.getLocation();

    bool isFakeGPS = await _isUsingFakeGPS(_currentLocation!);

    if (isFakeGPS) {
      await showDialog(
        context: context,
        builder: (BuildContext dialogContext) {
          return AlertDialog(
            title: Text('Peringatan'),
            content:
            Text('Aplikasi Fake GPS terdeteksi! Presensi tidak diizinkan.'),
            actions: <Widget>[
              TextButton(
                child: Text('Kembali'),
                style: ElevatedButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: Colors.red[400],
                ),
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                },
              ),
            ],
          );
        },
      );

      Navigator.of(context).pop();
      return null;
    }

    setState(() {
      _isLoading = false;
    });

    return _currentLocation;
  }

  void _focusOnTargetArea() {
    if (_targetLocations.isNotEmpty) {
      // Mode titik
      setState(() {
        _currentTargetIndex = (_currentTargetIndex + 1) % _targetLocations.length;
        _isInPolygonMode = false;
      });

      final target = _targetLocations[_currentTargetIndex];
      _mapController.move(target, 18.0);
    } else if (_polygonTargetArea.isNotEmpty) {
      // Mode polygon (INKA)
      final center = getPolygonCentroid(_polygonTargetArea);

      _mapController.move(center, 17.0);
      setState(() {
        _isInPolygonMode = true;
      });
    }
  }

  void _focusOnCurrentLocation() {
    _mapController.move(
      LatLng(_currentLocation!.latitude!, _currentLocation!.longitude!),
      18.0,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Lokasi Presensi",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        backgroundColor: Colors.red[400],
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
      ),
      backgroundColor: Colors.grey[100],
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Container(
                width: double.infinity,
                height: 300,
                child: FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    center: _targetLocations.isNotEmpty
                        ? _targetLocations.first
                        : LatLng(0, 0),
                    // fallback default jika kosong
                    zoom: 17,
                    maxZoom: 22,
                    minZoom: 5,
                    interactiveFlags:
                    InteractiveFlag.all & ~InteractiveFlag.rotate,
                  ),
                  children: [
                    // Layer Peta
                    TileLayer(
                      urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                      subdomains: ['a', 'b', 'c'],
                      userAgentPackageName: 'com.example.imssmobile', // Ganti sesuai AndroidManifest.xml
                    ),
                    // Lingkaran area presensi
                    CircleLayer(
                      circles: _targetLocations.asMap().entries.map((entry) {
                        final index = entry.key;
                        final location = entry.value;
                        final isActive = index == _currentTargetIndex;

                        return CircleMarker(
                          point: location,
                          color: isActive
                              ? Colors.orange.withOpacity(0.5) // Circle aktif (🟠 oranye)
                              : Colors.yellow.withOpacity(0.5), // Circle biasa
                          radius: _allowedRadius,
                          borderColor: isActive
                              ? Colors.deepOrange.withOpacity(0.8)
                              : Colors.blue.withOpacity(0.7),
                          borderStrokeWidth: 1,
                          useRadiusInMeter: true,
                        );
                      }).toList(),
                    ),
                    // Area presensi berbentuk trapesium (polygon)
                    PolygonLayer(
                      polygons: [
                        Polygon(
                          points: _polygonTargetArea,
                          color: Colors.yellow.withOpacity(0.5),
                          borderColor: Colors.blue.withOpacity(0.7),
                          borderStrokeWidth: 1.0,
                          isFilled: true,
                        ),
                      ],
                    ),
                    // Marker lokasi target dan pengguna
                    MarkerLayer(
                      markers: [
                        // Marker untuk lokasi presensi biasa
                        ..._targetLocations.map((location) => Marker(
                          point: location,
                          width: 80.0,
                          height: 80.0,
                          builder: (context) => Column(
                            children: const [
                              Icon(Icons.location_on,
                                  color: Colors.red, size: 40.0),
                              Text(
                                "Lokasi Presensi",
                                style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.red),
                              ),
                            ],
                          ),
                        )),

                        // Marker di tengah area polygon
                        if (_polygonTargetArea.isNotEmpty)
                          Marker(
                            point: getPolygonCentroid(_polygonTargetArea),
                            width: 80.0,
                            height: 80.0,
                            builder: (context) => Column(
                              children: const [
                                Icon(Icons.location_on,
                                    color: Colors.red, size: 40.0),
                                Text(
                                  "Area Presensi",
                                  style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green),
                                ),
                              ],
                            ),
                          ),

                        // Marker lokasi pengguna
                        if (_currentLocation != null)
                          Marker(
                            point: LatLng(_currentLocation!.latitude!,
                                _currentLocation!.longitude!),
                            width: 80.0,
                            height: 80.0,
                            builder: (context) => Column(
                              children: const [
                                Icon(Icons.person_pin_circle,
                                    color: Colors.blue, size: 40.0),
                                Text(
                                  "Lokasi Anda",
                                  style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.blue),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Tombol Aksi
          Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: 16.0, vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _focusOnTargetArea,
                    icon: const Icon(Icons.place),
                    label: const Text("Area Presensi"),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 16.0),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _focusOnCurrentLocation,
                    icon: const Icon(Icons.my_location),
                    label: const Text("Lokasi Anda"),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Tombol Ambil Foto
          Padding(
            padding: EdgeInsets.only(
              left: 16.0,
              right: 16.0,
              top: 8.0,
              bottom: MediaQuery.of(context).viewPadding.bottom + 12.0,
              // ⬅️ Tambahan supaya tombol naik dari nav bar
            ),
            child: ElevatedButton(
              onPressed: _isWithinRadius()
                  ? () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => PresensiCapturePage(
                      latitude: _currentLocation!.latitude!,
                      longitude: _currentLocation!.longitude!,
                      jenisPresensi: widget.jenisPresensi,
                    ),
                  ),
                );
              }
                  : null,
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor:
                _isWithinRadius() ? Colors.red : Colors.grey,
                padding: const EdgeInsets.symmetric(
                    vertical: 14, horizontal: 24),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                textStyle: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold),
              ),
              child: const Text("Ambil Foto"),
            ),
          ),
          if (!_isWithinRadius())
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                'Anda berada di luar area presensi',
                style: TextStyle(
                    color: Colors.red, fontWeight: FontWeight.bold),
              ),
            ),
        ],
      ),
    );
  }

  bool _isWithinRadius() {
    if (_currentLocation == null) return false;

    LatLng current =
    LatLng(_currentLocation!.latitude!, _currentLocation!.longitude!);

    if (_polygonTargetArea.isNotEmpty) {
      return isPointInPolygon(current, _polygonTargetArea);
    }

    for (var target in _targetLocations) {
      final distance = Geolocator.distanceBetween(
        current.latitude,
        current.longitude,
        target.latitude,
        target.longitude,
      );
      if (distance <= _allowedRadius) return true;
    }

    return false;
  }

  bool isPointInPolygon(LatLng point, List<LatLng> polygon) {
    int i, j = polygon.length - 1;
    bool oddNodes = false;

    for (i = 0; i < polygon.length; i++) {
      if ((polygon[i].latitude < point.latitude &&
          polygon[j].latitude >= point.latitude) ||
          (polygon[j].latitude < point.latitude &&
              polygon[i].latitude >= point.latitude)) {
        if (polygon[i].longitude +
            (point.latitude - polygon[i].latitude) /
                (polygon[j].latitude - polygon[i].latitude) *
                (polygon[j].longitude - polygon[i].longitude) <
            point.longitude) {
          oddNodes = !oddNodes;
        }
      }
      j = i;
    }
    return oddNodes;
  }
}