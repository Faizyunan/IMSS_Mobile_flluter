import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:imssmobile/models/get-history-response.dart';
import 'package:imssmobile/util/constantS.dart';
import 'package:http/http.dart' as myHttp;
import 'dart:convert';


class DetailNotifikasiPage extends StatefulWidget {
  final Data history;

  DetailNotifikasiPage({required this.history});

  @override
  State<DetailNotifikasiPage> createState() => _DetailNotifikasiPage();
}

class _DetailNotifikasiPage extends State<DetailNotifikasiPage> {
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

  Future<String> getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('token') ?? '';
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
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        title: const Text(
          "Detail Notifikasi",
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
                      style:
                      TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 10),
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
                  buildDetailRowBottomApproval(
                      "Status Approval", widget.history.status),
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
                  if (widget.history.keterangan.toString() != "")
                    buildDetailRowBottom("Keterangan tunda",
                        widget.history.keterangan.toString()),
                  if (widget.history.statusExtend.isNotEmpty)
                    buildDetailRowBottomApproval(
                        "Status Extend", widget.history.statusExtend),
                  SizedBox(height: 10),
                  buildActionButtons(context),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.only(right: 8.0),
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
        const SizedBox(height: 4),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            value,
            style: const TextStyle(
                fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black),
          ),
        ),
        const SizedBox(height: 10),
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
        SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
          decoration: BoxDecoration(
            color: getStatusColor(value),
            borderRadius: BorderRadius.circular(16),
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
        SizedBox(height: 10),
      ],
    );
  }

  Widget buildActionButtons(BuildContext context) {
    // Menyimpan status dan statusExtend untuk memudahkan pembacaan
    final status = widget.history.status;
    final statusExtend = widget.history.statusExtend;
    final jenis = widget.history.jenis;

    if (status == "Menunggu approval") {
      // Buat daftar tombol yang akan ditampilkan
      List<Widget> buttons = [
        buildActionButton(Icons.check, "Approve", Colors.green, () {
          showConfirmationDialog(
              context, "approve", "Disetujui", "-", "perizinan");
        }),
        if (jenis != "Cuti sakit")
          buildActionButton(Icons.watch_later, "Tunda", Colors.orange, () {
            showTundaForm(context);
          }),
        buildActionButton(Icons.close, "Tolak", Colors.red, () {
          showTolakForm(context);
        }),
      ];

      // Tampilkan tombol dalam baris
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: buttons,
      );
    } else if (status == "Disetujui" && statusExtend == "Menunggu approval") {
      // Tampilkan tombol approve dan tolak saja jika status adalah "Disetujui"
      // dan statusExtend adalah "Menunggu approval"
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          buildActionButton(Icons.check, "Approve", Colors.green, () {
            showConfirmationDialog(
                context, "approve", "Disetujui", "-", "extend");
          }),
          buildActionButton(Icons.close, "Tolak", Colors.red, () {
            showTolakForm(context);
          }),
        ],
      );
    } else {
      // Tidak ada tombol yang ditampilkan untuk status lainnya
      return Container();
    }
  }

  Widget buildActionButton(
      IconData icon, String label, Color color, VoidCallback onPressed) {
    return Column(
      children: [
        Container(
          width: 40, // Sesuaikan dengan ukuran ikon
          height: 40, // Sesuaikan dengan ukuran ikon
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withOpacity(0.8), // Sesuaikan warna latar belakang
          ),
          child: IconButton(
            icon: Icon(icon),
            color: Colors.white, // Sesuaikan warna ikon
            iconSize: 20.0, // Sesuaikan ukuran ikon
            onPressed: onPressed,
          ),
        ),
        SizedBox(height: 4), // Jarak antara ikon dan teks label
        Text(
          label,
          style: TextStyle(fontSize: 13),
        ),
      ],
    );
  }

  Future<void> approvePerizinan(
      BuildContext context,
      Future<String> token,
      String id,
      String jenis,
      int durasi,
      String status,
      String action,
      ) async {
    var statusExtend;

    // Log untuk debugging
    print("Status Extend: ${widget.history.statusExtend}");

    if (widget.history.statusExtend == "Menunggu approval") {
      statusExtend = "extend";
      durasi = int.parse(widget.history.durasiExtend.toString()); // Ubah durasi menjadi durasiExtend dan pastikan konversi dari int ke String
    } else {
      statusExtend = "pengajuan";
    }

    try {
      var request = myHttp.MultipartRequest(
        'POST',
        Uri.parse('${constants.url}/api/approve-perizinan'),
      );
      request.fields['id'] = id;
      request.fields['jenis'] = jenis;
      request.fields['durasi'] = durasi.toString(); // Pastikan konversi ke String
      request.fields['status'] = status;
      request.fields['statusExtend'] = statusExtend;

      var tokenValue = await token;
      if (tokenValue.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Token tidak ditemukan')),
        );
        return;
      }

      request.headers['Authorization'] = 'Bearer $tokenValue';

      var response = await myHttp.Response.fromStream(await request.send());

      if (response.statusCode == 200) {
        var jsonResponse = json.decode(response.body);
        if (jsonResponse['message'] == 'Sisa cuti tidak mencukupi.') {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text(
                    'Sisa cuti pemohon tidak mencukupi untuk melakukan permintaan ini, silahkan TOLAK permohonan.')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Pengajuan izin berhasil di $action')),
          );
        }
        Navigator.of(context).pop(true); // Kirim sinyal untuk merefresh halaman
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal $action pengajuan izin')),
        );
      }
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal $action pengajuan izin')),
      );
    }
  }

  Future<void> tolakPerizinan(
      BuildContext context,
      Future<String> token,
      String id,
      String jenis,
      String status,
      String keterangan,
      String action,
      ) async {
    var statusExtend;

    // Log untuk debugging
    print("Status Extend dari widget: ${widget.history.statusExtend}");

    // Debugging tambahan untuk memastikan format string
    if (widget.history.statusExtend.trim() == "Menunggu approval") {
      statusExtend = "extend";
    } else {
      statusExtend = "pengajuan";
    }

    // Log untuk memastikan statusExtend sudah benar
    print("Status Extend yang akan dikirim: $statusExtend");

    try {
      var request = myHttp.MultipartRequest(
        'POST',
        Uri.parse('${constants.url}/api/tolak-perizinan'),
      );
      request.fields['id'] = id;
      request.fields['jenis'] = jenis;
      request.fields['status'] = status;
      request.fields['keterangan'] = keterangan;
      request.fields['statusExtend'] = statusExtend;

      var tokenValue = await token;
      if (tokenValue.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Token tidak ditemukan')),
        );
        return;
      }

      request.headers['Authorization'] = 'Bearer $tokenValue';

      var response = await myHttp.Response.fromStream(await request.send());

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Pengajuan izin berhasil di $action')),
        );
        Navigator.of(context).pop(true); // Kirim sinyal untuk merefresh halaman
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal $action pengajuan izin')),
        );
      }
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal $action pengajuan izin')),
      );
    }
  }

  Future<void> tundaCuti(
      BuildContext context,
      Future<String> token,
      String id,
      String jenis,
      String status,
      String keterangan,
      String tglAwal,
      String tglAkhir) async {
    try {
      var request = myHttp.MultipartRequest(
          'POST', Uri.parse('${constants.url}/api/tunda-perizinan'));
      request.fields['id'] = id;
      request.fields['jenis'] = jenis;
      request.fields['status'] = status;
      request.fields['keterangan'] = keterangan;
      request.fields['tgl_awal'] = tglAwal;
      request.fields['tgl_akhir'] = tglAkhir;

      var tokenValue = await token;
      if (tokenValue.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Token tidak ditemukan')),
        );
        return;
      }

      request.headers['Authorization'] = 'Bearer $tokenValue';

      var response = await myHttp.Response.fromStream(await request.send());

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Pengajuan izin berhasil ditunda')),
        );
        Navigator.of(context).pop(true); // Kirim sinyal untuk merefresh halaman
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal tunda pengajuan izin')),
        );
      }
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal tunda pengajuan izin')),
      );
    }
  }

  void showTundaForm(BuildContext context) {
    TextEditingController keteranganController = TextEditingController();
    final TextEditingController _startDateController = TextEditingController();
    final TextEditingController _endDateController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text('Tunda Pengajuan Izin'),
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
                      controller: _startDateController,
                      readOnly: true,
                      onTap: () async {
                        final DateTime? pickedStartDate = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2101),
                        );
                        if (pickedStartDate != null) {
                          setState(() {
                            _startDateController.text = DateFormat('yyyy-MM-dd')
                                .format(pickedStartDate);
                          });
                        }
                      },
                      decoration: InputDecoration(
                        labelText: 'Tanggal Awal',
                        alignLabelWithHint: true,
                        border: OutlineInputBorder(),
                        suffixIcon: Icon(Icons.calendar_today),
                      ),
                    ),
                    SizedBox(height: 10),
                    TextField(
                      controller: _endDateController,
                      readOnly: true,
                      onTap: () async {
                        final DateTime? pickedEndDate = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2101),
                        );
                        if (pickedEndDate != null) {
                          setState(() {
                            _endDateController.text =
                                DateFormat('yyyy-MM-dd').format(pickedEndDate);
                          });
                        }
                      },
                      decoration: InputDecoration(
                        labelText: 'Tanggal Akhir',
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
                    } else if (_startDateController.text.isEmpty ||
                        _endDateController.text.isEmpty) {
                      // Jika tanggal awal atau tanggal akhir kosong, tampilkan alert
                      showDialog(
                        context: context,
                        builder: (BuildContext context) {
                          return AlertDialog(
                            title: Text('Peringatan'),
                            content: Text(
                                'Tanggal awal dan tanggal akhir harus diisi.'),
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
                      showConfirmationDialogTunda(
                          context,
                          keteranganController.text,
                          _startDateController.text,
                          _endDateController.text);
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

  void showConfirmationDialogTunda(BuildContext context, String keterangan,
      String tglAwal, String tglAkhir) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Konfirmasi Tunda'),
          content: Text('Apakah Anda yakin ingin menunda pengajuan izin ini?'),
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
                tundaCuti(
                    context,
                    token,
                    widget.history.id.toString(),
                    widget.history.jenis.toString(),
                    "Ditunda",
                    keterangan,
                    tglAwal,
                    tglAkhir)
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

  void showTolakForm(BuildContext context) {
    TextEditingController keteranganController = TextEditingController();
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(widget.history.statusExtend == "Menunggu approval"
                  ? 'Tolak Pengajuan Extend'
                  : 'Tolak Pengajuan Izin'),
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
                    } else {
                      // Jika keterangan dan tanggal sudah diisi, lanjutkan dengan tindakan
                      Navigator.of(context).pop();
                      if (widget.history.statusExtend == "Menunggu approval") {
                        showConfirmationDialog(context, "tolak", "Ditolak",
                            keteranganController.text, "extend");
                      } else {
                        showConfirmationDialog(context, "tolak", "Ditolak",
                            keteranganController.text, "pengajuan");
                      }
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

  void showConfirmationDialog(BuildContext context, String action,
      String status, String keterangan, String statusExtend) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Konfirmasi'),
          content: Text(statusExtend == "extend"
              ? 'Apakah Anda yakin ingin $action extend ini?'
              : 'Apakah Anda yakin ingin $action pengajuan izin ini?'),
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
                if (action == "approve") {
                  Future<String> token = getToken();
                  int durasi;
                  if (widget.history.jenis == "SPPD") {
                    durasi = widget.history.durasiDinas;
                  } else {
                    durasi = widget.history.durasiCuti;
                  }
                  approvePerizinan(
                      context,
                      token,
                      widget.history.id.toString(),
                      widget.history.jenis.toString(),
                      durasi,
                      status,
                      action)
                      .then((_) {
                    Navigator.of(context)
                        .pop(true); // Kirim sinyal untuk merefresh halaman
                  });
                } else if (action == "tolak") {
                  Future<String> token = getToken();
                  tolakPerizinan(
                      context,
                      token,
                      widget.history.id.toString(),
                      widget.history.jenis.toString(),
                      status,
                      keterangan,
                      action)
                      .then((_) {
                    Navigator.of(context)
                        .pop(true); // Kirim sinyal untuk merefresh halaman
                  });
                }
              },
            ),
          ],
        );
      },
    );
  }
}