import 'dart:convert';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:imssmobile/models/get-user-response.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as myHttp;

import 'package:imssmobile/util/constants.dart';
import 'package:imssmobile/views/home-page.dart';
import 'package:imssmobile/models/save-dinas-response.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:math' as math;

import '../models/get-personil-dinas-response.dart';

class DinasPage extends StatefulWidget {
  const DinasPage({Key? key}) : super(key: key);

  @override
  State<DinasPage> createState() => _DinasPageState();
}

class _DinasPageState extends State<DinasPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _startDateController = TextEditingController();
  final TextEditingController _endDateController = TextEditingController();
  final TextEditingController _keperluanDinasController =
  TextEditingController();
  final TextEditingController _alamatTujuanController = TextEditingController();

  late bool _isPhotoUploaded;

  late String _id = '';
  late String _name = '';
  late String _nip = '';
  late String _divisi = '';
  late String _jabatan = '';
  late String _phone = '';
  late String _photoUrl = '';
  File? _image;
  int _durasiDinas = 1;

  List<PersonilData> _personilList = [];
  List<PersonilData> _selectedPersonil = [];
  int _jumlahPersonil = 0;

  String? _selectedJenisTransportasi;

  LatLng _targetLocation = LatLng(-7.642757, 111.529148); // Default Kantor
  final MapController _mapController = MapController();
  TextEditingController _searchController = TextEditingController();
  bool _isLocationSelected = false;

  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<bool> _highlightMapNotifier = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    _isPhotoUploaded = false;
    _loadProfileInfo();
    _setInitialDates();
    _getPersonilData();
    _targetLocation;
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _loadProfileInfo() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _id = prefs.getString('id') ?? '';
      _name = prefs.getString('name') ?? '';
      _nip = prefs.getString('nip') ?? '';
      _divisi = prefs.getString('divisi') ?? '';
      _jabatan = prefs.getString('jabatan') ?? '';
      _phone = prefs.getString('noTelp') ?? '';
      _photoUrl = prefs.getString('photoUrl') ?? '';
      _isPhotoUploaded = _photoUrl.isNotEmpty;
    });
  }

  void _setInitialDates() {
    final today = DateTime.now();
    _startDateController.text = _formatDate(today);
    _endDateController.text = _formatDate(today);
  }

  void _getPersonilData() async {
    final String apiUrl = '${constants.url}/api/get-personil-dinas';
    final Map<String, String> headers = {
      'Authorization': 'Bearer ' + await getToken(),
      'Accept': 'application/json',
    };

    try {
      var response = await myHttp.get(
        Uri.parse(apiUrl),
        headers: headers,
      );

      if (response.statusCode == 200) {
        var jsonResponse = json.decode(response.body);
        if (jsonResponse['success']) {
          setState(() {
            var personilResponse =
            GetPersonilResponseModel.fromJson(jsonResponse);
            _personilList = personilResponse.data;
          });
        } else {
          print("Gagal mengambil data personil: ${jsonResponse['message']}");
        }
      } else {
        print(
            "Gagal mengambil data personil, status code: ${response.statusCode}");
      }
    } catch (e) {
      print('Error fetching data: $e');
    }
  }

  void _updateJumlahPersonil() {
    setState(() {
      _jumlahPersonil = _selectedPersonil.length;
    });
  }

  String _formatDate(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }

  Future<void> _selectDate(
      BuildContext context, TextEditingController controller) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() {
        controller.text = _formatDate(picked);
        _updateDurasiDinas();
      });
    }
  }

  void _updateDurasiDinas() {
    String tglAwal = _startDateController.text;
    String tglAkhir = _endDateController.text;
    setState(() {
      _durasiDinas = _calculateDuration(tglAwal, tglAkhir);
      if (_durasiDinas < 1) {
        _durasiDinas = 1;
        _endDateController.text = _startDateController.text;
      }
    });
  }

  int _calculateDuration(String tglAwal, String tglAkhir) {
    DateTime start = DateTime.parse(tglAwal);
    DateTime end = DateTime.parse(tglAkhir);
    int duration = end.difference(start).inDays + 1;
    return duration;
  }

  /// Fungsi untuk mencari lokasi menggunakan OpenStreetMap (Nominatim API)
  Future<void> _searchLocation() async {
    String query = _searchController.text;
    if (query.isEmpty) return;

    final url = Uri.parse(
        'https://nominatim.openstreetmap.org/search?q=$query&format=json&limit=1');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      if (data.isNotEmpty) {
        final lat = double.parse(data[0]['lat']);
        final lon = double.parse(data[0]['lon']);

        setState(() {
          _targetLocation = LatLng(lat, lon);
          _isLocationSelected = true;
        });

        _mapController.move(_targetLocation, 17);
      }
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Gagal mencari lokasi")));
    }
  }

  Future<void> saveDinas(
      BuildContext context,
      Future<String> token, // Token autentikasi pengguna
      String tglAwal, // Tanggal mulai dinas (format: YYYY-MM-DD)
      String tglAkhir, // Tanggal akhir dinas (format: YYYY-MM-DD)
      int durasiDinas, // Durasi dinas dalam hari
      String keperluanDinas, // Keperluan dinas yang diinput pengguna
      String alamatTujuan, // Alamat tujuan dinas
      List<String> nipPersonil, // Daftar nip personil yang ikut dinas
      String jenisTransportasi,
      LatLng _targetLocation,
      ) async {
    // Tampilkan dialog loading
    constants.showLoadingDialog(context);
    try {
      var request = myHttp.MultipartRequest(
        'POST',
        Uri.parse('${constants.url}/api/save-dinas'),
      );
      request.fields['tgl_awal'] = tglAwal;
      request.fields['tgl_akhir'] = tglAkhir;
      request.fields['durasi_dinas'] =
          durasiDinas.toString(); // Konversi integer ke string
      request.fields['keperluan_dinas'] = keperluanDinas;
      request.fields['tujuan_dinas'] = alamatTujuan;
      request.fields['nip_personil'] = jsonEncode(nipPersonil);
      request.fields['transportasi'] = jenisTransportasi;
      request.fields['latitude'] = _targetLocation.latitude.toString();
      request.fields['longitude'] = _targetLocation.longitude.toString();

      var tokenValue = await token;
      request.headers['Authorization'] = 'Bearer $tokenValue';
      request.headers['Accept'] = 'application/json';

      // Cetak request untuk debugging
      print('Request fields: ${request.fields}');
      print('Request headers: ${request.headers}');

      var response = await myHttp.Response.fromStream(await request.send());
      print('Raw response: ${response.body}');

      // Pastikan struktur respons JSON cocok dengan model
      SaveDinasResponseModel saveDinasResponseModel =
      SaveDinasResponseModel.fromJson(json.decode(response.body));

      // Hentikan dialog loading sebelum menampilkan pesan
      Navigator.pop(context);

      if (saveDinasResponseModel.success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(saveDinasResponseModel.message)),
        );
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => HomePage()),
              (Route<dynamic> route) => false,
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(saveDinasResponseModel.message)),
        );
      }
    } catch (e) {
      Navigator.pop(context);
      print('Error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Terjadi kesalahan. Silakan coba lagi')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Pengajuan Dinas",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.red[400],
        iconTheme: IconThemeData(color: Colors.white),
        centerTitle: true,
      ),
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            controller: _scrollController,
            children: [
              _buildSectionTitle('Data Pegawai'),
              Divider(height: 16, thickness: 2),
              _buildEmployeeInfo(context),
              Divider(height: 16, thickness: 2),
              SizedBox(height: 16),
              _buildMultiSelectPersonil(),
              if (_selectedPersonil.isNotEmpty) ...[
                SizedBox(height: 16),
                Text(
                  'Personil yang Dipilih:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                ..._selectedPersonil
                    .map((personil) => Card(
                  elevation: 2,
                  // Tambahkan shadow ringan
                  margin: EdgeInsets.symmetric(vertical: 4),
                  // Jarak antar personil
                  child: ListTile(
                    title: Text(
                      'Nama: ${personil.name}',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 4),
                        Text('NIP: ${personil.nip}'),
                        SizedBox(height: 4),
                        Text('Divisi: ${personil.divisi}'),
                      ],
                    ),
                    trailing: IconButton(
                      icon: Icon(Icons.delete, color: Colors.red),
                      onPressed: () {
                        setState(() {
                          _selectedPersonil.remove(personil);
                        });
                      },
                    ),
                  ),
                ))
                    .toList()
              ],
              SizedBox(height: 16),
              _buildLeaveTypeDropdown(),
              if (_selectedJenisTransportasi == 'Kendaraan Dinas' &&
                  _selectedPersonil.length < 2)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    'Jumlah Personil kurang sama dengan 2 orang, Silahkan pilih jenis Transportasi yang lain',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.red[400],
                    ),
                  ),
                ),
              SizedBox(height: 16),
              _buildDateField(_startDateController, 'Tanggal Awal'),
              SizedBox(height: 16),
              _buildDateField(_endDateController, 'Tanggal Akhir'),
              SizedBox(height: 5),
              Text(
                'Durasi Dinas: $_durasiDinas hari',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              SizedBox(height: 16),
              _buildTextField(_keperluanDinasController, 'Keperluan Dinas', 3),
              SizedBox(height: 16),
              _buildTextField(_alamatTujuanController, 'Alamat Tujuan', 3),
              SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
                child: Text(
                  "Titik Lokasi Dinas:",
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(0.0),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: "Cari kota tujuan...",
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 10),
                        ),
                      ),
                    ),
                    SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: _searchLocation,
                      child: Text("Cari"),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10),
              SizedBox(
                height: 300,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: ValueListenableBuilder<bool>(
                    valueListenable: _highlightMapNotifier,
                    builder: (context, highlightMap, child) {
                      return AnimatedContainer(
                        duration: Duration(milliseconds: 500),
                        curve: Curves.easeInOut,
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: highlightMap ? Colors.redAccent : Colors.transparent,
                            width: 3,
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        width: double.infinity,
                        child: FlutterMap(
                          mapController: _mapController,
                          options: MapOptions(
                            center: _targetLocation,
                            zoom: 17,
                            maxZoom: 22,
                            minZoom: 5,
                            interactiveFlags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                            onTap: (tapPosition, point) {
                              setState(() {
                                _targetLocation = point;
                                _isLocationSelected = true;
                              });
                            },
                          ),
                          children: [
                            TileLayer(
                              urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                              subdomains: ['a', 'b', 'c'],
                              userAgentPackageName: 'com.example.imssmobile', // Ganti sesuai AndroidManifest.xml
                            ),
                            MarkerLayer(
                              markers: _isLocationSelected
                                  ? [
                                Marker(
                                  point: _targetLocation,
                                  width: 80.0,
                                  height: 80.0,
                                  builder: (context) => Column(
                                    children: [
                                      Icon(Icons.location_pin,
                                          color: Colors.red, size: 40.0),
                                      Text(
                                        "Tujuan",
                                        style: TextStyle(
                                            fontSize: 9,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.red),
                                      ),
                                    ],
                                  ),
                                ),
                              ]
                                  : [],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
              Padding(
                padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Text(
                  _isLocationSelected
                      ? "Lokasi dipilih: ${_targetLocation.latitude}, ${_targetLocation.longitude}"
                      : "Belum ada lokasi yang dipilih",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: _isLocationSelected ? Colors.black : Colors.red,
                  ),
                ),
              ),
              SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  if (!_isLocationSelected) {
                    // Tampilkan popup kalau lokasi belum dipilih
                    showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (context) => AlertDialog(
                        title: Text("Lokasi Belum Dipilih"),
                        content: Text(
                            "Silakan pilih titik lokasi dinas terlebih dahulu pada peta."),
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).pop(); // Tutup dialog

                              // Tutup keyboard
                              FocusScope.of(context).unfocus();

                              // Trigger highlight & scroll
                              _highlightMapNotifier.value = true;

                              // Scroll ke bawah agar user langsung lihat peta
                              _scrollController.animateTo(
                                _scrollController.position.maxScrollExtent,
                                duration: Duration(milliseconds: 500),
                                curve: Curves.easeInOut,
                              );

                              // Hapus efek highlight setelah 2 detik
                              Future.delayed(Duration(seconds: 2), () {
                                if (mounted) {
                                  _highlightMapNotifier.value = false;
                                }
                              });
                            },
                            child: Text("Pilih Lokasi"),
                            style: ElevatedButton.styleFrom(
                              foregroundColor: Colors.white,
                              backgroundColor: Colors.red[400], // Text color
                            ),
                          ),
                        ],
                      ),
                    );
                    return; // Stop pengajuan
                  }
                  // Jika validasi lokasi OK, lanjut validasi form
                  if (_formKey.currentState!.validate()) {
                    saveDinas(
                      context,
                      getToken(),
                      _startDateController.text,
                      _endDateController.text,
                      _durasiDinas,
                      _keperluanDinasController.text,
                      _alamatTujuanController.text,
                      _selectedPersonil.map((e) => e.nip ?? "").toList(),
                      _selectedJenisTransportasi!,
                      _targetLocation,
                    );
                  }
                },
                child: Text('Ajukan Dinas'),
                style: ElevatedButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: Colors.red[400],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

// Fungsi untuk membangun dropdown dengan multi-select
  Widget _buildMultiSelectPersonil() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<PersonilData>(
          isExpanded: true,
          hint: Text("Pilih Personil"),
          items: _personilList
              .map((personil) => _buildDropdownItem(personil))
              .toList(),
          onChanged: (value) {
            setState(() {
              if (_selectedPersonil.contains(value)) {
                _selectedPersonil.remove(value);
              } else {
                _selectedPersonil.add(value!);
              }
              _updateJumlahPersonil(); // Update jumlah personil
            });
          },
          decoration: InputDecoration(
            border: OutlineInputBorder(),
          ),
        ),
        SizedBox(height: 5),
        Text(
          "Pastikan anda telah menghubungi personil yang akan diajak dinas",
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.normal,
            color: Colors.red,
          ),
        ),
        SizedBox(height: 5),
        Text(
          'Jumlah Personil yang Dipilih: $_jumlahPersonil orang',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

// Fungsi untuk membuat item dropdown dengan checkbox
  DropdownMenuItem<PersonilData> _buildDropdownItem(PersonilData personil) {
    return DropdownMenuItem<PersonilData>(
      value: personil,
      child: StatefulBuilder(
        builder: (context, setStateCheckbox) {
          return LayoutBuilder(
            builder: (context, constraints) {
              return ConstrainedBox(
                constraints: BoxConstraints(maxWidth: constraints.maxWidth),
                child: Row(
                  children: [
                    Checkbox(
                      value: _selectedPersonil.contains(personil),
                      onChanged: (bool? selected) {
                        setState(() {
                          if (selected == true) {
                            _selectedPersonil.add(personil);
                          } else {
                            _selectedPersonil.remove(personil);
                          }
                          _updateJumlahPersonil(); // Update jumlah personil
                        });
                        setStateCheckbox(
                                () {}); // Perbarui UI checkbox langsung
                      },
                    ),
                    Expanded(
                      child: Text(
                        personil.name.toString(),
                        overflow: TextOverflow.ellipsis, // Hindari overflow
                        softWrap: false,
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildLeaveTypeDropdown() {
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
        labelText: 'Jenis Transportasi',
        hintText: "Pilih Transportasi",
        border: OutlineInputBorder(),
      ),
      value: (_selectedJenisTransportasi == 'Kendaraan Dinas' &&
          _selectedPersonil.length < 2)
          ? null
          : _selectedJenisTransportasi,
      items: [
        DropdownMenuItem<String>(
          value: _selectedPersonil.length < 2 ? null : 'Kendaraan Dinas',
          child: Text(
            'Kendaraan Dinas',
            style: TextStyle(
              color: _selectedPersonil.length < 2 ? Colors.grey : Colors.black,
            ),
          ),
          enabled: _selectedPersonil.length >= 2,
        ),
        DropdownMenuItem<String>(
          value: 'Bus',
          child: Text('Bus'),
        ),
        DropdownMenuItem<String>(
          value: 'Kereta',
          child: Text('Kereta'),
        ),
        DropdownMenuItem<String>(
          value: 'Pesawat',
          child: Text('Pesawat'),
        ),
      ],
      onChanged: (newValue) {
        if (newValue != null) {
          setState(() {
            _selectedJenisTransportasi = newValue;
          });
        }
      },
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Harap pilih jenis Transportasi';
        }
        return null;
      },
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
      ),
    );
  }

  Widget _buildEmployeeInfo(BuildContext context) {
    return ListTile(
      leading: GestureDetector(
        onTap: () {
          showGeneralDialog(
            context: context,
            barrierDismissible: true,
            barrierLabel: MaterialLocalizations.of(context)
                .modalBarrierDismissLabel,
            barrierColor: Colors.black54,
            transitionDuration: const Duration(milliseconds: 200),
            pageBuilder: (BuildContext context, Animation animation,
                Animation secondaryAnimation) {
              return Center(
                child: Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.rotationY(math.pi),
                  child: _isPhotoUploaded
                      ? CachedNetworkImage(
                    imageUrl: _photoUrl,
                    fit: BoxFit.contain,
                    placeholder: (context, url) =>
                        CircularProgressIndicator(),
                    errorWidget: (context, url, error) =>
                        Icon(Icons.error, size: 100),
                  )
                      : Icon(
                    Icons.person,
                    size: 100,
                    color: Colors.grey.shade800,
                  ),
                ),
              );
            },
            transitionBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(
                opacity: animation,
                child: ScaleTransition(
                  scale: animation,
                  child: child,
                ),
              );
            },
          );
        },
        child: Transform(
          alignment: Alignment.center,
          transform: Matrix4.rotationY(math.pi),
          child: CircleAvatar(
            radius: 30,
            backgroundColor: Colors.grey[300],
            backgroundImage: _isPhotoUploaded ? NetworkImage(_photoUrl) : null,
            child: !_isPhotoUploaded
                ? Icon(Icons.person, color: Colors.white, size: 50)
                : null,
          ),
        ),
      ),
      title: Text(
        _name,
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
      subtitle: Text('$_nip\n$_jabatan\n$_divisi'),
      isThreeLine: true,
      contentPadding: EdgeInsets.zero,
      onTap: () {},
    );
  }

  Widget _buildDateField(TextEditingController controller, String labelText) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: labelText,
        border: OutlineInputBorder(),
        suffixIcon: Icon(Icons.calendar_today),
      ),
      readOnly: true,
      onTap: () => _selectDate(context, controller),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Harap pilih $labelText';
        }
        return null;
      },
    );
  }

  Widget _buildTextField(
      TextEditingController controller, String labelText, int maxLines) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: labelText,
        alignLabelWithHint: true,
        border: OutlineInputBorder(),
      ),
      maxLines: maxLines,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Harap isi $labelText';
        }
        return null;
      },
    );
  }

  Future<String> getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('token') ?? '';
  }
}