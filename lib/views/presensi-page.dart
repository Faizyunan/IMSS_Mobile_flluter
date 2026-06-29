import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:imssmobile/models/get-presensi-response.dart';
import 'package:imssmobile/views/presensi-location-page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as myHttp;
import 'package:imssmobile/util/constants.dart';
import 'package:intl/intl.dart';

enum FilterOption { thisMonth, selectDate, all, lastSevenDays }

class PresensiPage extends StatefulWidget {
  const PresensiPage({Key? key}) : super(key: key);

  @override
  State<PresensiPage> createState() => _PresensiPageState();
}

class _PresensiPageState extends State<PresensiPage> {
  final Future<SharedPreferences> _prefs = SharedPreferences.getInstance();
  late Future<String> _token;
  late Future<void> _getDataFuture;
  GetPresensiResponseModel? getPresensiResponseModel;
  Data? hariIni;
  List<Data> riwayat = [];
  List<Data> filteredRiwayat = [];
  DateTime? selectedDate;
  bool _dialogShown = false;
  FilterOption _selectedOption =
      FilterOption.lastSevenDays; // Default filter option

  @override
  void initState() {
    super.initState();
    _token = _prefs.then((SharedPreferences prefs) {
      return prefs.getString("token") ?? "";
    });
    _getDataFuture = getData();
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
          riwayat.clear();
          hariIni = null; // Reset hariIni before processing
          getPresensiResponseModel!.data.forEach((element) {
            if (element.isHariIni) {
              hariIni = element;
            } else {
              riwayat.add(element);
            }
          });
          filterData(_selectedOption); // Apply filter after fetching data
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

  void filterData(FilterOption option) {
    setState(() {
      _selectedOption = option;
      DateTime now = DateTime.now();
      filteredRiwayat = riwayat.where((item) {
        DateTime tgl = _parseDate(item.tanggal);
        if (option == FilterOption.all) return true;
        if (option == FilterOption.thisMonth)
          return tgl.month == now.month && tgl.year == now.year;
        if (option == FilterOption.selectDate)
          return selectedDate != null && isSameDay(tgl, selectedDate!);
        if (option == FilterOption.lastSevenDays)
          return isWithinLastSevenDays(tgl, now);
        return false;
      }).toList();
      print('Filter applied: $_selectedOption');
      print('Filtered data count: ${filteredRiwayat.length}');
    });
  }

  DateTime _parseDate(String dateString) {
    try {
      List<String> formats = [
        'EEEE, d MMMM yyyy', // Example: Senin, 10 Juni 2024
        'd MMMM yyyy', // Example: 10 Juni 2024
        'yyyy-MM-dd', // Example: 2024-06-10
      ];

      DateTime date = DateTime.now();
      for (var format in formats) {
        try {
          date = DateFormat(format, 'id_ID').parse(dateString);
          break; // If parsing is successful, exit the loop
        } catch (e) {
          print("Error parsing date with format '$format': $e");
        }
      }
      return date;
    } catch (e) {
      print("Error parsing date: $dateString");
      return DateTime.now(); // Default to now if parsing fails
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
        filterData(FilterOption.selectDate);
      });
    }
  }

  bool isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  bool isWithinLastSevenDays(DateTime date, DateTime now) {
    DateTime sevenDaysAgo = now.subtract(Duration(days: 7));
    return date.isAfter(sevenDaysAgo.subtract(Duration(days: 1))) &&
        date.isBefore(now.add(Duration(days: 1)));
  }

  ButtonStyle _getButtonStyle(
      FilterOption option, Color color, Color colorSelected) {
    return ElevatedButton.styleFrom(
      foregroundColor: Colors.white,
      backgroundColor: _selectedOption == option ? colorSelected : color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      textStyle: TextStyle(fontSize: 12),
    );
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
        iconTheme: IconThemeData(color: Colors.white),
        centerTitle: true,
      ),
      backgroundColor: Colors.white,
      body: FutureBuilder<void>(
        future: _getDataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else {
            return SafeArea(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Container(
                      width: MediaQuery.of(context).size.width,
                      decoration: BoxDecoration(
                        color: Colors.orange[400],
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: [
                            Text(
                              hariIni?.tanggal ?? '-',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                            SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      hariIni?.masuk ?? '-',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 28,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      "Masuk",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      hariIni?.pulang ?? '-',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 28,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      "Pulang",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.only(left: 16.0),
                    child: Text(
                      "Riwayat Presensi",
                      style: TextStyle(
                        color: Colors.grey[700],
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          SizedBox(width: 16.0), // Margin at the start
                          ElevatedButton.icon(
                            onPressed: () {
                              _selectDate(context);
                            },
                            icon: Icon(Icons.edit_calendar_rounded, size: 16, color: Colors.white),
                            label: Text('Tanggal'),
                            style: _getButtonStyle(
                              FilterOption.selectDate,
                              Colors.blue[200]!,
                              Colors.blue,
                            ),
                          ),
                          SizedBox(width: 8.0),
                          ElevatedButton.icon(
                            onPressed: () => filterData(FilterOption.lastSevenDays),
                            icon: Icon(Icons.date_range_rounded, size: 16, color: Colors.white),
                            label: Text('7 Hari Terakhir'),
                            style: _getButtonStyle(
                              FilterOption.lastSevenDays,
                              Colors.green[200]!,
                              Colors.green,
                            ),
                          ),
                          SizedBox(width: 8.0),
                          ElevatedButton.icon(
                            onPressed: () => filterData(FilterOption.thisMonth),
                            icon: Icon(Icons.calendar_month_outlined, size: 16, color: Colors.white),
                            label: Text('Bulan ini'),
                            style: _getButtonStyle(
                              FilterOption.thisMonth,
                              Colors.red[200]!,
                              Colors.red,
                            ),
                          ),
                          SizedBox(width: 8.0),
                          ElevatedButton.icon(
                            onPressed: () => filterData(FilterOption.all),
                            icon: Icon(Icons.calendar_month_rounded, size: 16, color: Colors.white),
                            label: Text('Semua'),
                            style: _getButtonStyle(
                              FilterOption.all,
                              Colors.brown[200]!,
                              Colors.brown,
                            ),
                          ),
                          SizedBox(width: 16.0), // Margin at the end
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: filteredRiwayat.length,
                      itemBuilder: (context, index) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 0.0),
                        child: Card(
                          elevation: 3.0,
                          color: filteredRiwayat[index].pulang == '-'
                              ? Colors.red[200]
                              : Colors.blue[100],
                          child: ListTile(
                            dense: true,
                            leading: Text(
                              filteredRiwayat[index].tanggal,
                              style: TextStyle(fontSize: 12),
                            ),
                            minLeadingWidth: 140,
                            title: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        filteredRiwayat[index].masuk,
                                        style: TextStyle(fontSize: 18),
                                      ),
                                      Text(
                                        "Masuk",
                                        style: TextStyle(fontSize: 14),
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        filteredRiwayat[index].pulang,
                                        style: TextStyle(fontSize: 18),
                                      ),
                                      Text(
                                        "Pulang",
                                        style: TextStyle(fontSize: 14),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }
        },
      ),
    );
  }
}
