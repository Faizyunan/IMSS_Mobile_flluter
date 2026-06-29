import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as myHttp;
import 'package:imssmobile/views/presensi-location-page.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:imssmobile/views/presensi-page.dart';
import 'package:imssmobile/models/get-presensi-response.dart';

import '../util/constantS.dart';
import 'home-page.dart';

class PresensiHomePage extends StatefulWidget {
  const PresensiHomePage({Key? key}) : super(key: key);

  @override
  State<PresensiHomePage> createState() => _PresensiHomePageState();
}

class _PresensiHomePageState extends State<PresensiHomePage> {
  final Future<SharedPreferences> _prefs = SharedPreferences.getInstance();
  late Future<String> _token;
  late String _name = ''; // Nama pengguna
  late String _nip = ''; // nip pengguna
  String _photoUrl = ''; // URL foto profil
  GetPresensiResponseModel? getPresensiResponseModel;
  Data? hariIni;
  bool _dialogShown = false;
  late Future<void> _getDataFuture;
  final Stream<DateTime> _dateTimeStream = Stream.periodic(
    Duration(seconds: 1),
        (_) => DateTime.now(),
  );

  @override
  void initState() {
    super.initState();
    _token = _prefs.then((SharedPreferences prefs) {
      return prefs.getString("token") ?? "";
    });
    _loadUserData();
    _getDataFuture = getData();
  }

  // Fungsi untuk mengambil data dari SharedPreferences
  void _loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _name = prefs.getString('name') ?? '';
      _nip = prefs.getString('nip') ?? '';
      _photoUrl = prefs.getString('photoUrl') ?? '';
    });
  }

  Future<void> getData() async {
    final Map<String, String> headers = {
      'Authorization': 'Bearer ' + await _token
    };
    try {
      var response = await myHttp.get(
        Uri.parse('${constants.url}/api/get-presensi'),
        headers: headers,
      );
      if (response.statusCode == 200) {
        setState(() {
          getPresensiResponseModel =
              GetPresensiResponseModel.fromJson(json.decode(response.body));
          hariIni = null; // Reset hariIni before processing
          getPresensiResponseModel!.data.forEach((element) {
            if (element.isHariIni) {
              hariIni = element;
            }
          });
        });
      } else {
        if (!_dialogShown) {
          constants.showNoConnectionDialog(context);
          _dialogShown = true;
        }
      }
    } catch (e) {
      print('Error fetching data: $e');
      if (!_dialogShown) {
        constants.showNoConnectionDialog(context);
        _dialogShown = true;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Presensi",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.red[400],
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Container(
              width: constraints.maxWidth,
              height: constraints.maxHeight,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage("assets/images/presensi_home.png"),
                  fit: BoxFit.cover,
                ),
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(height: 20),
                    _buildProfileSection(),
                    SizedBox(height: 60),
                    _buildDisplayTime(),
                    SizedBox(height: 10),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: constraints.maxHeight *
                            0.6, // Sesuaikan tinggi maksimal
                      ),
                      child: FutureBuilder<void>(
                        future: _getDataFuture,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return Center(child: CircularProgressIndicator());
                          } else if (snapshot.hasError) {
                            return Center(
                                child: Text('Error: ${snapshot.error}'));
                          } else {
                            return _buildPresenceCard();
                          }
                        },
                      ),
                    ),
                    SizedBox(height: 30),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      // Memusatkan tombol
                      children: [
                        RoundedMenuButton(
                          pngAsset: 'assets/icons/ic_masuk.png',
                          label: 'Masuk', // Pastikan ada cukup ruang untuk teks
                          locked: false,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => PresensiLocationPage(
                                    jenisPresensi: "masuk"),
                              ),
                            );
                          },
                        ),
                        SizedBox(width: 10), // Jarak antar tombol
                        RoundedMenuButton(
                          pngAsset: 'assets/icons/ic_history.png',
                          label: 'Riwayat',
                          locked: false,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => PresensiPage(),
                              ),
                            );
                          },
                        ),
                        SizedBox(width: 10), // Jarak antar tombol
                        RoundedMenuButton(
                          pngAsset: 'assets/icons/ic_pulang.png',
                          label: 'Pulang', // Format serupa untuk konsistensi
                          locked: false,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => PresensiLocationPage(
                                    jenisPresensi: "pulang"),
                              ),
                            );
                          },
                        ),
                      ],
                    )
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // Widget untuk menampilkan profil pengguna
  Widget _buildProfileSection() {
    return Column(
      children: [
        CircleAvatar(
          radius: 60,
          backgroundImage: _photoUrl.isNotEmpty
              ? NetworkImage(_photoUrl)
              : AssetImage("assets/images/profile_picture.png")
          as ImageProvider,
        ),
        SizedBox(height: 10),
        Text(
          _name,
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 5),
        Text(
          _nip,
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
          ),
        ),
      ],
    );
  }

  Widget _buildDisplayTime() {
    return StreamBuilder<DateTime>(
      stream: _dateTimeStream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return SizedBox(); // Jika data belum tersedia
        }

        DateTime currentDateTime = snapshot.data!;
        String formattedDate =
        DateFormat('EEEE, dd MMMM yyyy', 'id_ID').format(currentDateTime);
        String formattedTime = DateFormat('HH:mm:ss').format(currentDateTime);

        return Column(
          children: [
            Text(
              formattedDate,
              style: TextStyle(
                color: Colors.black,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              formattedTime,
              style: TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.w100,
              ),
            ),
          ],
        );
      },
    );
  }

  // Widget untuk menampilkan kartu presensi
  Widget _buildPresenceCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.10),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.orange[400],
          borderRadius: BorderRadius.circular(12.0),
        ),
        child: Padding(
          padding: const EdgeInsets.all(5.0), // Padding dasar
          child: Column(
            mainAxisSize: MainAxisSize.min, // Column menyesuaikan tinggi konten
            children: [
              SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildTimeColumn("Masuk", hariIni?.masuk),
                  _buildTimeColumn("Pulang", hariIni?.pulang),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Widget untuk menampilkan waktu masuk dan pulang
  Widget _buildTimeColumn(String label, String? time) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          time ?? '-',
          style: TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
          ),
        ),
      ],
    );
  }
}