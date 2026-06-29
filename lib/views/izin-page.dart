import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as myHttp;
import 'package:imssmobile/util/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:imssmobile/models/save-izin-response.dart';

import 'home-page.dart';

class IzinPage extends StatefulWidget {
  const IzinPage({Key? key}) : super(key: key);

  @override
  State<IzinPage> createState() => _IzinPageState();
}

class _IzinPageState extends State<IzinPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _keperluanIzinController =
  TextEditingController();
  final TextEditingController _jamKeluarController = TextEditingController();
  final TextEditingController _jamKembaliController = TextEditingController();

  late bool _isPhotoUploaded;

  late String _id = '';
  late String _name = '';
  late String _nip = '';
  late String _divisi = '';
  late String _jabatan = '';
  late String _phone = '';
  late String _photoUrl = '';
  File? _image;

  String? _selectedJenisIzin;

  late TextEditingController _tanggalController;
  DateTime? _selectedDate;

  TimeOfDay? _jamKeluar;
  TimeOfDay? _jamKembali;

  @override
  void initState() {
    super.initState();
    _isPhotoUploaded = false;
    _loadProfileInfo();

    _selectedDate = DateTime.now(); // default: hari ini
    _tanggalController = TextEditingController(
      text: formatDateForInput(_selectedDate!), // Tampilkan tanggal hari ini
    );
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
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _tanggalController.text =
            formatDateForInput(picked); // Update tampilan form
      });
    }
  }

  void _selectTime(BuildContext context, bool isKeluar) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        if (isKeluar) {
          _jamKeluar = picked;
          _jamKeluarController.text = picked.format(context);
        } else {
          _jamKembali = picked;
          _jamKembaliController.text = picked.format(context);
        }
      });
    }
  }

  // Untuk memformat tanggal ke bentuk 'yyyy-MM-dd'
  String formatDateForInput(DateTime date) {
    return "${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }

 // Untuk memformat jam ke bentuk 'HH:mm'
  String formatTimeOfDay(TimeOfDay time) {
    final hours = time.hour.toString().padLeft(2, '0');
    final minutes = time.minute.toString().padLeft(2, '0');
    return '$hours:$minutes';
  }

  Future<void> saveIzin(
      BuildContext context,
      Future<String> token,
      String jenisIzin,
      String keperluanIzin,
      String tanggalIzin,
      String jamKeluar,
      String jamKembali,
      ) async {
    constants.showLoadingDialog(context); // Tampilkan dialog loading

    try {
      var request = myHttp.MultipartRequest(
        'POST',
        Uri.parse('${constants.url}/api/save-izin'),
      );

      // Menambahkan field ke request
      request.fields['tanggal_izin'] = tanggalIzin;
      request.fields['jam_keluar'] = jamKeluar;
      request.fields['jam_kembali'] = jamKembali;
      request.fields['jenis_izin'] = jenisIzin;
      request.fields['keperluan_izin'] = keperluanIzin;

      // Mendapatkan token dan menambahkannya ke header
      var tokenValue = await token;
      request.headers['Authorization'] = 'Bearer $tokenValue';
      request.headers['Accept'] = 'application/json';

      print('Request fields: ${request.fields}');
      print('Request headers: ${request.headers}');

      var response = await myHttp.Response.fromStream(await request.send());

      print('Raw response: ${response.body}'); // Debug

      // Parse respons JSON
      Map<String, dynamic> jsonResponse = json.decode(response.body);
      bool success = jsonResponse['success'];
      String message = jsonResponse['message'];
      var izinData = jsonResponse['data'];

      // Hentikan dialog loading jika masih bisa pop
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }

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
        if (izinData != null && izinData['status'] == 'Menunggu approval') {
          // Pengajuan cuti gagal karena ada yang menunggu approval
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Pengajuan izin gagal, masih ada izin yang menunggu approval.')),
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
          "Perizinan Keluar-Masuk",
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
              TextFormField(
                controller: _tanggalController,
                readOnly: true,
                onTap: () => _selectDate(context),
                decoration: InputDecoration(
                  labelText: 'Tanggal Izin',
                  border: OutlineInputBorder(),
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                validator: (value) {
                  if (_selectedDate == null) {
                    return 'Tanggal harus dipilih';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),
              // Jam Keluar
              TextFormField(
                controller: _jamKeluarController,
                readOnly: true,
                onTap: () => _selectTime(context, true),
                decoration: InputDecoration(
                  labelText: 'Jam Keluar',
                  border: OutlineInputBorder(),
                  suffixIcon: Icon(Icons.access_time),
                ),
                validator: (value) {
                  if (_jamKeluar == null) {
                    return 'Jam keluar harus dipilih';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: _jamKembaliController,
                readOnly: true,
                onTap: () => _selectTime(context, false),
                decoration: InputDecoration(
                  labelText: 'Jam Kembali',
                  border: OutlineInputBorder(),
                  suffixIcon: Icon(Icons.access_time),
                ),
                validator: (value) {
                  if (_jamKembali == null) {
                    return 'Jam kembali harus dipilih';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),
              _buildLeaveTypeDropdown(),
              SizedBox(height: 16),
              _buildTextField(_keperluanIzinController, 'Keperluan Izin', 3),
              SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    // Validasi tambahan: jam kembali tidak boleh lebih awal dari jam keluar
                    final keluarMinutes =
                        _jamKeluar!.hour * 60 + _jamKeluar!.minute;
                    final kembaliMinutes =
                        _jamKembali!.hour * 60 + _jamKembali!.minute;

                    if (kembaliMinutes <= keluarMinutes) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Jam kembali tidak valid')),
                      );
                      return;
                    }

                    saveIzin(
                      context,
                      getToken(),
                      _selectedJenisIzin!,
                      _keperluanIzinController.text,
                      formatDateForInput(_selectedDate!),
                      // Tanggal izin
                      formatTimeOfDay(_jamKeluar!),
                      // Jam keluar
                      formatTimeOfDay(_jamKembali!), // Jam kembali
                    );
                  }
                },
                child: Text('Ajukan Perizinan'),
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
        labelText: 'Jenis Izin',
        border: OutlineInputBorder(),
      ),
      value: _selectedJenisIzin,
      items: [
        DropdownMenuItem<String>(
          value: 'Izin Keluar Dinas',
          child: Text('Izin Keluar Dinas'),
        ),
        DropdownMenuItem<String>(
          value: 'Izin Keluar Non Dinas/Pribadi',
          child: Text('Izin Keluar Non Dinas/Pribadi'),
        ),
      ],
      onChanged: (newValue) {
        setState(() {
          _selectedJenisIzin = newValue;
        });
      },
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Harap pilih jenis izin';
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