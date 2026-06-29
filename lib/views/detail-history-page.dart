import 'package:flutter/material.dart';
import 'package:imssmobile/models/get-user-response.dart';
import 'package:imssmobile/util/constants.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:imssmobile/models/get-history-response.dart';

import 'package:http/http.dart' as myHttp;
import 'dart:convert';

class DetailHistoryPage extends StatefulWidget {
  final Data history;

  DetailHistoryPage({required this.history});

  @override
  State<DetailHistoryPage> createState() => _DetailHistoryPageState();
}

class _DetailHistoryPageState extends State<DetailHistoryPage> {
  final Future<SharedPreferences> _prefs = SharedPreferences.getInstance();
  late Future<String> _token;
  late Future<String> _divisi;
  late Future<String> _departemen;
  late Future<String> _bagian;
  late Future<String> _jabatan;
  GetUserResponseModel? getUserResponseModel;

  String? noTelp = "0";

  @override
  void initState() {
    super.initState();
    _token = _prefs.then((SharedPreferences prefs) {
      return prefs.getString("token") ?? "";
    });
    _divisi = _prefs.then((SharedPreferences prefs) {
      return prefs.getString("divisi") ?? "";
    });
    _departemen = _prefs.then((SharedPreferences prefs) {
      return prefs.getString("departemen") ?? "";
    });
    _bagian = _prefs.then((SharedPreferences prefs) {
      return prefs.getString("bagian") ?? "";
    });
    _jabatan = _prefs.then((SharedPreferences prefs) {
      return prefs.getString("jabatan") ?? "";
    });
    getData();
  }

  String getGreetingMessage() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Selamat Pagi';
    } else if (hour < 16) {
      return 'Selamat Siang';
    } else {
      return 'Selamat Sore';
    }
  }

  Color getStatusColor(String status) {
    if (status == 'Disetujui') {
      return Colors.green;
    } else if (status == 'Ditunda') {
      return Colors.orange;
    } else if (status == 'Ditolak') {
      return Colors.redAccent;
    } else if (status == 'Dibatalkan') {
      return Colors.redAccent;
    } else {
      return Colors.grey[500]!;
    }
  }

  String formatDate(String date) {
    DateTime parsedDate = DateTime.parse(date);
    return DateFormat('EEEE, d MMMM yyyy', 'id').format(parsedDate);
  }

  Future<void> getData() async {
    try {
      String token = await _token;
      String divisi = await _divisi;
      String jabatan = await _jabatan;
      String departemen = await _departemen;
      String bagian = await _bagian;
      String jenis = await widget.history.jenis;

      final Map<String, String> headers = {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      };

      var response = await myHttp.post(
        Uri.parse('${constants.url}/api/get-user-data'),
        headers: headers,
        body: jsonEncode({
          'divisi': divisi,
          'jabatan': jabatan,
          'departemen': departemen,
          'bagian': bagian,
          'jenis': jenis,
        }),
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        setState(() {
          getUserResponseModel =
              GetUserResponseModel.fromJson(json.decode(response.body));
          noTelp = getUserResponseModel!.data; // Data kini adalah nomor telepon
        });
      }
    } catch (error) {
      print('Error: $error');
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Gagal mendapatkan data")));
    }
  }

  void sendWhatsAppMessage(BuildContext context) async {
    try {
      final statusExtend =
          widget.history.statusExtend.isNotEmpty ? 'extend ' : '';
      final isIzinKeluar =
          widget.history.jenis.toLowerCase().contains('izin keluar');

      final message = widget.history.statusExtend.isNotEmpty
          ? "${getGreetingMessage()}, saya *${widget.history.userName}* mohon izin mengajukan ${statusExtend}${widget.history.jenis} dengan keterangan sebagai berikut.\n\n"
              "Keperluan: ${widget.history.keperluanCuti.isEmpty ? widget.history.keperluanDinas : widget.history.keperluanCuti}\n"
              "Lokasi: ${widget.history.alamatCuti.isEmpty ? widget.history.tujuanDinas : widget.history.alamatCuti}\n"
              "Mulai: ${formatDate(widget.history.tglAwal.toString())}\n"
              "Sampai: ${formatDate(widget.history.tglAkhir.toString())}\n\n"
              "*Extend ${widget.history.jenis}*\n"
              "Extend: ${formatDate(widget.history.tglExtend.toString())}\n"
              "Durasi extend: ${widget.history.durasiExtend} hari\n"
              "Keterangan extend: ${widget.history.keterangan_extend}\n\n"
              "Demikian permohonan izin saya agar dapat di-approve melalui aplikasi IMSS mobile, terimakasih."
          : "${getGreetingMessage()}, saya *${widget.history.userName}* mohon izin mengajukan ${statusExtend}${widget.history.jenis} dengan keterangan sebagai berikut.\n\n"
              "${isIzinKeluar ? "Tanggal: ${formatDate(widget.history.tanggal.toString())}\n" : "Keperluan: ${widget.history.keperluanCuti.isEmpty ? widget.history.keperluanDinas : widget.history.keperluanCuti}\n"}"
              "${isIzinKeluar ? "Keperluan: ${widget.history.keperluanIzin}\n" : "Lokasi: ${widget.history.alamatCuti.isEmpty ? widget.history.tujuanDinas : widget.history.alamatCuti}\n"}"
              "${isIzinKeluar ? "Jam Keluar: ${widget.history.jamKeluar.substring(0, 5)}\n" : "Mulai: ${formatDate(widget.history.tglAwal.toString())}\n"}"
              "${isIzinKeluar ? "Jam Kembali: ${widget.history.jamKembali.substring(0, 5)}\n" : "Sampai: ${formatDate(widget.history.tglAkhir.toString())}\n"}"
              "${(!isIzinKeluar && widget.history.personilDinas.trim().isNotEmpty && widget.history.personilDinas.trim() != "-") ? "Personil tambahan: \n${widget.history.personilDinas}\n" : ""}"
              "\nDemikian permohonan izin saya agar dapat di-approve melalui aplikasi IMSS mobile, terimakasih.";

      //final noTelp = "+628xxxxxxxxxx"; // ← ganti dengan nomor tujuan
      final url = 'https://wa.me/$noTelp?text=${Uri.encodeFull(message)}';

      if (await canLaunch(url)) {
        await launch(url);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('WhatsApp tidak tersedia atau tidak bisa dibuka.')),
        );
      }
    } catch (error) {
      print('Error: $error');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengirim pesan WhatsApp')),
      );
    }
  }

  Future<String> getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('token') ?? '';
  }

  Future<void> cancelCuti(BuildContext context, String id, String jenis,
      String statusExtend, Future<String> token) async {
    try {
      var request = myHttp.MultipartRequest(
          'POST', Uri.parse('${constants.url}/api/cancel-history'));
      request.fields['id'] = id;
      request.fields['jenis'] = jenis;
      request.fields['status'] =
          statusExtend; // Ubah dari 'status_extend' menjadi 'status'

      var tokenValue = await token;
      if (tokenValue.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Token tidak ditemukan')),
        );
        return;
      }

      request.headers['Authorization'] = 'Bearer $tokenValue';

      var response = await myHttp.Response.fromStream(await request.send());

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Pengajuan izin berhasil dibatalkan')),
        );
        Navigator.of(context).pop(true); // Kirim sinyal untuk merefresh halaman
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal membatalkan pengajuan izin')),
        );
      }
    } catch (error) {
      print('Error: $error');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal membatalkan pengajuan izin')),
      );
    }
  }

  void _showCancelConfirmationDialog(
      BuildContext context, String statusExtend) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Konfirmasi Pembatalan"),
          content: Text(
            statusExtend == "extend"
                ? "Apakah anda yakin membatalkan extend?"
                : "Apakah anda yakin membatalkan pengajuan?",
          ),
          actions: <Widget>[
            TextButton(
              child: Text("Tidak"),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text("Ya"),
              onPressed: () {
                Future<String> token = getToken();
                // Gunakan nilai statusExtend dari parameter yang diterima
                cancelCuti(
                  context,
                  widget.history.id.toString(),
                  widget.history.jenis.toString(),
                  statusExtend,
                  // Ini tetap akan sesuai dengan parameter yang diterima
                  token,
                ).then((_) {
                  Navigator.of(context)
                      .pop(true); // Kirim sinyal untuk merefresh halaman
                });
              },
            ),
          ],
        );
      },
    );
  }

  List<Widget> buildIzinKeluarDetail() {
    return [
      buildDetailRow("Tanggal", formatDate(widget.history.tanggal)),
      buildDetailRow("Jam Keluar", widget.history.jamKeluar),
      buildDetailRow("Jam Kembali", widget.history.jamKembali),
      buildDetailRowBottom("Keperluan Izin", widget.history.keperluanIzin),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Detail History",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.red[400],
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
      ),
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: IntrinsicHeight(
            child: Card(
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15.0),
              ),
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Text(
                        "Detail Pengajuan Izin",
                        style: TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 20),
                    buildDetailRow("Nama", widget.history.userName),
                    buildDetailRow("NIP", widget.history.userNip),
                    buildDetailRow("Divisi", widget.history.userDivisi),
                    buildDetailRow(
                        "Golongan/Jabatan", widget.history.userJabatan),
                    buildDetailRow("No HP", widget.history.userNoTelp),
                    buildDetailRow("Jenis izin", widget.history.jenis),
                    // Detail Berdasarkan Jenis Izin
                    if (widget.history.jenis == "SPPD") ...[
                      buildDetailRow(
                          "Tgl mulai", formatDate(widget.history.tglAwal)),
                      buildDetailRow(
                          "Tgl selesai", formatDate(widget.history.tglAkhir)),
                      buildDetailRow(
                          "Durasi dinas", "${widget.history.durasiDinas} hari"),
                      buildDetailRow(
                          "Personil Tambahan", widget.history.personilDinas),
                      buildDetailRowBottom(
                          "Tujuan dinas", widget.history.tujuanDinas),
                      buildDetailRowBottom(
                          "Keperluan dinas", widget.history.keperluanDinas),
                    ] else if (widget.history.jenis
                        .toLowerCase()
                        .contains('izin keluar')) ...[
                      buildDetailRow(
                          "Tanggal", formatDate(widget.history.tanggal)),
                      buildDetailRow("Jam Keluar", widget.history.jamKeluar),
                      buildDetailRow("Jam Kembali", widget.history.jamKembali),
                      buildDetailRowBottom(
                          "Keperluan Izin", widget.history.keperluanIzin),
                    ] else ...[
                      buildDetailRow(
                          "Tgl mulai", formatDate(widget.history.tglAwal)),
                      buildDetailRow(
                          "Tgl selesai", formatDate(widget.history.tglAkhir)),
                      buildDetailRow(
                          "Durasi cuti", "${widget.history.durasiCuti} hari"),
                      buildDetailRowBottom(
                          "Keperluan cuti", widget.history.keperluanCuti),
                      buildDetailRowBottom(
                          "Alamat saat cuti", widget.history.alamatCuti),
                    ],
                    Column(
                      children: [
                        if (widget.history.tglExtend.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Container(
                            padding: EdgeInsets.all(8.0),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: Colors.red,
                                width: 2.0,
                              ),
                              borderRadius: BorderRadius.circular(15.0),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Center(
                                  child: Text(
                                    "Extend ${widget.history.jenis}",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                SizedBox(height: 10),
                                buildDetailRow(
                                  "Tgl extend",
                                  formatDate(widget.history.tglExtend),
                                ),
                                buildDetailRow(
                                  "Durasi extend",
                                  "${widget.history.durasiExtend} hari",
                                ),
                                buildDetailRow(
                                  "Keterangan",
                                  widget.history.keterangan_extend,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 4),
                        ],
                      ],
                    ),
                    buildDetailRowBottomApproval(
                        "Status Approval", widget.history.status),
                    if (widget.history.status == "Ditunda")
                      buildDetailRowBottom("Keterangan tunda",
                          widget.history.keterangan.toString()),
                    if (widget.history.status == "Ditunda")
                      Center(
                        child: ElevatedButton(
                          onPressed: () {
                            _showCancelConfirmationDialog(context, "pengajuan");
                          },
                          child: Text(
                            "Batalkan Pengajuan",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            foregroundColor: Colors.white,
                            backgroundColor: Colors.red,
                            textStyle: TextStyle(
                              fontSize: 13,
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: 16.0,
                              vertical: 12.0,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.0),
                            ),
                          ),
                        ),
                      ),
                    if (widget.history.status == "Ditolak")
                      buildDetailRowBottom("Keterangan tolak",
                          widget.history.keterangan.toString()),
                    if (widget.history.statusExtend.isNotEmpty)
                      buildDetailRowBottomApproval(
                          "Status Extend", widget.history.statusExtend),
                    if (widget.history.statusExtend == "Ditolak")
                      buildDetailRowBottom("Keterangan tolak",
                          widget.history.keterangan_tolak_extend.toString()),

                    // Pengecekan noTelp sebelum menampilkan tombol kirim WA
                    if (widget.history.status == "Menunggu approval" &&
                        noTelp != "0")
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => sendWhatsAppMessage(context),
                              child: Text(
                                "Kirim notifikasi WA",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                foregroundColor: Colors.white,
                                backgroundColor: Colors.green,
                                textStyle: TextStyle(
                                  fontSize: 13,
                                ),
                                padding: EdgeInsets.symmetric(
                                  horizontal: 16.0,
                                  vertical: 12.0,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8.0),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => _showCancelConfirmationDialog(
                                  context,
                                  widget.history.statusExtend ==
                                          "Menunggu approval"
                                      ? "extend"
                                      : "pengajuan"),
                              child: Text(
                                widget.history.statusExtend ==
                                        "Menunggu approval"
                                    ? "Batalkan extend"
                                    : "Batalkan pengajuan",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                foregroundColor: Colors.white,
                                backgroundColor: Colors.red,
                                textStyle: TextStyle(
                                  fontSize: 13,
                                ),
                                padding: EdgeInsets.symmetric(
                                  horizontal: 16.0,
                                  vertical: 12.0,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8.0),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    if (widget.history.status == "Disetujui" &&
                        widget.history.jenis == "SPPD" &&
                        widget.history.statusExtend.isEmpty &&
                        DateFormat('yyyy-MM-dd').format(DateTime.now()) ==
                            widget.history.tglAkhir)
                      Center(
                        child: ElevatedButton(
                          onPressed: () {
                            showExtendForm(context, "SPPD");
                          },
                          child: Text(
                            "Perpanjangan Dinas",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            foregroundColor: Colors.white,
                            backgroundColor: Colors.blue,
                            textStyle: TextStyle(
                              fontSize: 13,
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: 16.0,
                              vertical: 12.0,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.0),
                            ),
                          ),
                        ),
                      ),
                    if (widget.history.status == "Disetujui" &&
                        widget.history.jenis != "SPPD" &&
                        widget.history.statusExtend.isEmpty &&
                        DateFormat('yyyy-MM-dd').format(DateTime.now()) ==
                            widget.history.tglAkhir)
                      Center(
                        child: ElevatedButton(
                          onPressed: () {
                            showExtendForm(context, "cuti");
                          },
                          child: Text(
                            "Perpanjangan Cuti",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            foregroundColor: Colors.white,
                            backgroundColor: Colors.blue,
                            textStyle: TextStyle(
                              fontSize: 13,
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: 16.0,
                              vertical: 12.0,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.0),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void showExtendForm(BuildContext context, String action) {
    TextEditingController keteranganController = TextEditingController();
    final TextEditingController _extendDateController = TextEditingController();
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text('Perpanjangan $action'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: keteranganController,
                      decoration: InputDecoration(
                        labelText: 'Keterangan',
                        alignLabelWithHint: true,
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
                    ),
                    SizedBox(height: 10),
                    TextField(
                      controller: _extendDateController,
                      readOnly: true,
                      onTap: () async {
                        final DateTime? pickedEndDate = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now().add(Duration(days: 1)),
                          firstDate: DateTime.now().add(Duration(days: 1)),
                          lastDate: DateTime(2101),
                        );
                        if (pickedEndDate != null) {
                          setState(() {
                            _extendDateController.text =
                                DateFormat('yyyy-MM-dd').format(pickedEndDate);
                          });
                        }
                      },
                      decoration: InputDecoration(
                        labelText: 'Tgl Perpanjangan',
                        alignLabelWithHint: true,
                        border: OutlineInputBorder(),
                        suffixIcon: Icon(Icons.calendar_today),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  child: Text('Cancel'),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
                TextButton(
                  child: Text('Ok'),
                  onPressed: () {
                    if (keteranganController.text.isEmpty) {
                      // Jika keterangan kosong, tampilkan alert
                      showDialog(
                        context: context,
                        builder: (BuildContext context) {
                          return AlertDialog(
                            title: Text('Peringatan'),
                            content: Text('Keterangan harus diisi.'),
                            actions: [
                              TextButton(
                                child: Text('Ok'),
                                onPressed: () {
                                  Navigator.of(context).pop();
                                },
                              ),
                            ],
                          );
                        },
                      );
                    } else if (_extendDateController.text.isEmpty) {
                      // Jika tanggal perpanjangan kosong, tampilkan alert
                      showDialog(
                        context: context,
                        builder: (BuildContext context) {
                          return AlertDialog(
                            title: Text('Peringatan'),
                            content: Text('Tanggal perpanjangan harus diisi.'),
                            actions: [
                              TextButton(
                                child: Text('Ok'),
                                onPressed: () {
                                  Navigator.of(context).pop();
                                },
                              ),
                            ],
                          );
                        },
                      );
                    } else {
                      // Jika keterangan dan tanggal sudah diisi, lanjutkan dengan tindakan
                      Navigator.of(context).pop();
                      showConfirmationDialogExtend(
                          context,
                          keteranganController.text,
                          _extendDateController.text,
                          action);
                    }
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  void showConfirmationDialogExtend(BuildContext context, String keterangan,
      String tglExtend, String action) {
      showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Konfirmasi'),
          content:
              Text('Apakah Anda yakin ingin mengajukan perpanjangan $action?'),
          actions: [
            TextButton(
              child: Text('Tidak'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text('Ya'),
              onPressed: () {
                Future<String> token = getToken();
                extendPerizinan(
                        context,
                        token,
                        widget.history.id.toString(),
                        widget.history.jenis.toString(),
                        "Menunggu approval",
                        keterangan,
                        tglExtend)
                    .then((_) {
                  Navigator.of(context)
                      .pop(true); // Kirim sinyal untuk merefresh halaman
                });
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> extendPerizinan(
      BuildContext context,
      Future<String> token,
      String id,
      String jenis,
      String status,
      String keterangan,
      String tglExtend) async {
    try {
      var request = myHttp.MultipartRequest(
          'POST', Uri.parse('${constants.url}/api/extend-history'));
      request.fields['id'] = id;
      request.fields['jenis'] = jenis;
      request.fields['status'] = status;
      request.fields['keterangan_extend'] = keterangan;
      request.fields['tgl_extend'] = tglExtend;

      var tokenValue = await token;
      if (tokenValue.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Token tidak ditemukan')),
        );
        return;
      }

      request.headers['Authorization'] = 'Bearer $tokenValue';

      var response = await myHttp.Response.fromStream(await request.send());

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Pengajuan perpanjangan $jenis berhasil')),
        );
        Navigator.of(context).pop(true); // Kirim sinyal untuk merefresh halaman
      } else {
        // Mengurai body JSON dari respons
        var responseBody = jsonDecode(response.body);
        var message =
            responseBody['message'] ?? 'Gagal pengajuan perpanjangan $jenis';

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      }
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal pengajuan perpanjangan $jenis')),
      );
    }
  }

  Widget buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      // Ubah nilai jarak vertikal
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.only(right: 8.0),
              // Tambahkan Padding di sini
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey[700],
                ),
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildDetailRowBottom(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 4), // Jarak antara label dan nilai
        Container(
          width: double.infinity, // Panjang sesuai dengan parent
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.grey[300], // Warna latar belakang bubble
            borderRadius:
                BorderRadius.circular(16), // Border radius untuk membuat bubble
          ),
          child: Text(
            value,
            style: const TextStyle(
                fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black),
          ),
        ),
        const SizedBox(height: 4),
      ],
    );
  }

  Widget buildDetailRowBottomApproval(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey[700],
          ),
        ),
        SizedBox(height: 4), // Jarak antara label dan nilai
        Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
          decoration: BoxDecoration(
            color: getStatusColor(value),
            // Warna latar belakang bubble
            borderRadius:
                BorderRadius.circular(16), // Border radius untuk membuat bubble
          ),
          child: Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
        SizedBox(height: 4),
      ],
    );
  }
}
