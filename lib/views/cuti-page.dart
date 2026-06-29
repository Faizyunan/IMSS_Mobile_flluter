import 'dart:convert';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:imssmobile/util/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as myHttp;

import 'package:imssmobile/views/home-page.dart';
import 'package:imssmobile/models/save-cuti-response.dart';
import 'dart:math' as math;

class CutiPage extends StatefulWidget {
  const CutiPage({Key? key}) : super(key: key);

  @override
  State<CutiPage> createState() => _CutiPageState();
}

class _CutiPageState extends State<CutiPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _startDateController = TextEditingController();
  final TextEditingController _endDateController = TextEditingController();
  final TextEditingController _keperluanCutiController =
  TextEditingController();
  final TextEditingController _alamatSaatCutiController =
  TextEditingController();

  late bool _isPhotoUploaded;
  bool _isCutiTahunanDisabled = false;

  late String _id = '';
  late String _name = '';
  late String _nip = '';
  late String _divisi = '';
  late String _jabatan = '';
  late String _phone = '';
  late String _photoUrl = '';
  File? _image;
  int _durasiCuti = 1;

  String? _selectedJenisCuti; // Variable to hold selected jenis cuti
  int _sisaCuti = 0; // Variable to hold sisa cuti

  @override
  void initState() {
    super.initState();
    _isPhotoUploaded = false;
    _loadProfileInfo();
    _setInitialDates();
  }

  @override
  void dispose() {
    super.dispose();
  }

  // Metode untuk memuat informasi profil dari SharedPreferences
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

    _getSisaCuti();
  }

  void _setInitialDates() {
    final today = DateTime.now();
    _startDateController.text = _formatDate(today);
    _endDateController.text = _formatDate(today);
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
        _updateDurasiCuti();
        _checkDurasiCuti();
      });
    }
  }

  void _updateDurasiCuti() {
    String tglAwal = _startDateController.text;
    String tglAkhir = _endDateController.text;
    setState(() {
      _durasiCuti = _calculateWorkDays(tglAwal, tglAkhir);
      if (_durasiCuti < 1) {
        _durasiCuti = 1;
        _endDateController.text = _startDateController.text;
      }
    });
  }

  int _calculateWorkDays(String tglAwal, String tglAkhir) {
    DateTime start = DateTime.parse(tglAwal);
    DateTime end = DateTime.parse(tglAkhir);

    List<DateTime> liburNasional = [
      DateTime(2025, 1, 1),
      DateTime(2025, 1, 27),
      DateTime(2025, 1, 29),
      DateTime(2025, 3, 29),
      DateTime(2025, 3, 31),
      DateTime(2025, 4, 1),
      DateTime(2025, 4, 18),
      DateTime(2025, 4, 20),
      DateTime(2025, 5, 1),
      DateTime(2025, 5, 12),
      DateTime(2025, 5, 29),
      DateTime(2025, 6, 1),
      DateTime(2025, 6, 6),
      DateTime(2025, 6, 27),
      DateTime(2025, 8, 17),
      DateTime(2025, 9, 5),
      DateTime(2025, 12, 25),
    ];

    List<DateTime> cutiBersama = [
      DateTime(2025, 1, 28),
      DateTime(2025, 3, 28),
      DateTime(2025, 4, 2),
      DateTime(2025, 4, 3),
      DateTime(2025, 4, 4),
      DateTime(2025, 4, 7),
      DateTime(2025, 5, 13),
      DateTime(2025, 5, 30),
      DateTime(2025, 6, 9),
      DateTime(2025, 12, 26),
    ];

    int workDays = 0;

    for (DateTime date = start;
    !date.isAfter(end);
    date = date.add(Duration(days: 1))) {
      bool isWeekend = date.weekday > 5; // Sabtu dan Minggu
      bool isLibur = liburNasional.any((libur) =>
      libur.year == date.year &&
          libur.month == date.month &&
          libur.day == date.day);
      bool isCutiBersama = cutiBersama.any((cuti) =>
      cuti.year == date.year &&
          cuti.month == date.month &&
          cuti.day == date.day);

      if (!isWeekend && !isLibur && !isCutiBersama) {
        workDays++;
      }
    }

    return workDays;
  }



  void _checkDurasiCuti() {
    if (_selectedJenisCuti == 'Cuti tahunan' && _durasiCuti > _sisaCuti) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Durasi Cuti Tidak Valid'),
          content: Text(
              'Durasi cuti tidak boleh lebih dari sisa cuti yang tersedia.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('OK'),
            ),
          ],
        ),
      );
      setState(() {
        _endDateController.text = _startDateController.text;
        _durasiCuti = 1;
      });
    }
  }

  Future<void> _getSisaCuti() async {
    bool _dialogShown =
    false; // Variable untuk menandai apakah dialog sudah ditampilkan

    try {
      final response = await myHttp.get(
        Uri.parse('${constants.url}/api/get-sisa-cuti'),
        headers: {
          'Authorization': 'Bearer ${await getToken()}',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _sisaCuti = int.tryParse(data['sisa_cuti'].toString()) ?? 0;
          _isCutiTahunanDisabled = _sisaCuti == 0; // Tambahkan ini
        });
      } else {
        throw Exception('Failed to load sisa cuti');
      }
    } catch (e) {
      print('Error fetching sisa cuti: $e');
      // Panggil dialog hanya jika belum ditampilkan sebelumnya
      if (!_dialogShown) {
        _dialogShown = true; // Set flag menjadi true setelah dialog ditampilkan
      }
    }
  }

  Future<void> saveCuti(
      BuildContext context,
      Future<String> token,
      int durasiCuti,
      String tglAwal,
      String tglAkhir,
      String jenisCuti,
      String keperluanCuti,
      String alamatSaatCuti,
      ) async {
    constants.showLoadingDialog(context); // Tampilkan dialog loading

    try {
      var request = myHttp.MultipartRequest(
        'POST',
        Uri.parse('${constants.url}/api/save-cuti'),
      );

      // Menambahkan field ke request
      request.fields['tgl_awal'] = tglAwal;
      request.fields['tgl_akhir'] = tglAkhir;
      request.fields['durasi_cuti'] = durasiCuti.toString();
      request.fields['jenis'] = jenisCuti;
      request.fields['keperluan_cuti'] = keperluanCuti;
      request.fields['alamat_cuti'] = alamatSaatCuti;

      // Mendapatkan token dan menambahkannya ke header
      var tokenValue = await token;
      request.headers['Authorization'] = 'Bearer $tokenValue';

      print('Request fields: ${request.fields}');
      print('Request headers: ${request.headers}');

      var response = await myHttp.Response.fromStream(await request.send());
      print('Raw response: ${response.body}'); // Print raw response untuk debugging

      // Parse respons JSON
      Map<String, dynamic> jsonResponse = json.decode(response.body);
      bool success = jsonResponse['success'];
      String message = jsonResponse['message'];
      var cutiData = jsonResponse['data'];

      // Hentikan dialog loading
      Navigator.pop(context);

      if (success) {
        // Jika pengajuan cuti sukses
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => HomePage()),
              (Route<dynamic> route) => false,
        );
      } else {
        // Cek jika ada cuti yang sedang menunggu approval
        if (cutiData != null && cutiData['status'] == 'Menunggu approval') {
          // Pengajuan cuti gagal karena ada yang menunggu approval
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Pengajuan cuti gagal, masih ada cuti yang menunggu approval.')),
          );
        } else {
          // Pesan error lainnya
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(message)),
          );
        }
      }
    } catch (e) {
      // Hentikan dialog loading sebelum menampilkan SnackBar
      Navigator.pop(context);

      // Print stack trace untuk melihat error detail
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
          "Pengajuan Cuti",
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
            children: [
              _buildSectionTitle('Data Pegawai'),
              Divider(height: 16, thickness: 2),
              _buildEmployeeInfo(),
              Divider(height: 16, thickness: 2),
              SizedBox(height: 16),
              _buildLeaveTypeDropdown(),
              if (_selectedJenisCuti == 'Cuti tahunan')
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    'Sisa Cuti: $_sisaCuti',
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
              SizedBox(height: 16),
              Text(
                'Durasi Cuti: $_durasiCuti hari',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              SizedBox(height: 16),
              _buildTextField(_keperluanCutiController, 'Keperluan Cuti', 3),
              SizedBox(height: 16),
              _buildTextField(_alamatSaatCutiController, 'Alamat Saat Cuti', 3),
              SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    saveCuti(
                      context,
                      getToken(),
                      _durasiCuti,
                      _startDateController.text,
                      _endDateController.text,
                      _selectedJenisCuti!,
                      _keperluanCutiController.text,
                      _alamatSaatCutiController.text,
                    );
                  }
                },
                child: Text('Ajukan Cuti'),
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

  Widget _buildEmployeeInfo() {
    return ListTile(
      leading: Transform(
        alignment: Alignment.center,
        transform: Matrix4.rotationY(math.pi), // Membalikkan secara horizontal
        child: CircleAvatar(
          radius: 30,
          backgroundImage: _isPhotoUploaded ? NetworkImage(_photoUrl) : null,
          backgroundColor: Colors.grey[300],
          child: !_isPhotoUploaded
              ? Icon(Icons.person, color: Colors.white, size: 50)
              : null,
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

  Widget _buildLeaveTypeDropdown() {
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
        labelText: 'Jenis Cuti',
        border: OutlineInputBorder(),
      ),
      value: _selectedJenisCuti,
      items: [
        DropdownMenuItem<String>(
          value: 'Cuti tahunan',
          child: Row(
            children: [
              Text('Cuti tahunan'),
              if (_isCutiTahunanDisabled)
                Text(
                  ' (sisa cuti Anda habis)',
                  style: TextStyle(color: Colors.red),
                ),
            ],
          ),
          enabled: !_isCutiTahunanDisabled,
        ),
        DropdownMenuItem<String>(
          value: 'Cuti sakit',
          child: Text('Cuti sakit'),
        ),
        DropdownMenuItem<String>(
          value: 'Cuti penting',
          child: Text('Cuti penting'),
        ),
        DropdownMenuItem<String>(
          value: 'Cuti melahirkan/gugur kandungan',
          child: Text('Cuti melahirkan/gugur kandungan'),
        ),
        DropdownMenuItem<String>(
          value: 'Cuti dispensasi',
          child: Text('Cuti dispensasi'),
        ),
        DropdownMenuItem<String>(
          value: 'Cuti besar',
          child: Text('Cuti besar'),
        ),
        DropdownMenuItem<String>(
          value: 'Cuti ibadah',
          child: Text('Cuti ibadah'),
        ),
        DropdownMenuItem<String>(
          value: 'Cuti DT Perusahaan',
          child: Text('Cuti DT Perusahaan'),
        ),
        DropdownMenuItem<String>(
          value: 'Cuti ijin diri',
          child: Text('Cuti ijin diri'),
        ),
      ],
      onChanged: (newValue) {
        setState(() {
          _selectedJenisCuti = newValue;
          _getSisaCuti();
          _checkDurasiCuti();
        });
      },
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Harap pilih jenis cuti';
        }
        return null;
      },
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
