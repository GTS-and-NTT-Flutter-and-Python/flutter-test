import 'dart:math';
import 'package:flutter/material.dart';
    import 'package:fl_chart/fl_chart.dart';
    import 'package:flutter_secure_storage/flutter_secure_storage.dart';
    import 'package:intl/intl.dart';
    import 'package:http/http.dart' as http;
    import 'dart:convert';


    class Graphpage extends StatefulWidget {
      const Graphpage({super.key});

      @override
      State<Graphpage> createState() => _GraphpageState();
    }

    class _GraphpageState extends State<Graphpage> {
      FlutterSecureStorage storage = FlutterSecureStorage();
      bool isLoading = true;
      List<dynamic> orderList = [];
      Map<String, dynamic> dailyTotals = {};
      DateTime? fromDate;
      DateTime? toDate;
      List<dynamic> filterData = [];

      void calculateDailyTotals(List<dynamic> orders) {
        dailyTotals.clear();

        for(var order in orders) {
          DateTime date = DateTime.parse(order['created_at']).toLocal();
          String dayKey = DateFormat('yyy-MM-dd').format(date);
          double total = double.parse(order['total'].toString());

          if(dailyTotals.containsKey(dayKey)) {
            dailyTotals[dayKey] = dailyTotals[dayKey]! + total;
          }else {
            dailyTotals[dayKey] = total;
          }
        }
      }

      Future<void> getOrder() async {
        String? token = await storage.read(key: 'access_token');
        final url = Uri.parse("https://book.kyawmgmglwin.site:5000/api/v1/orderList/orders");

        try{
          final response = await http.get(
            url,
            headers: {
              "Content-Type": "application/json",
              "Authorization": "Bearer $token",
            },
          );
          final res = jsonDecode(response.body);
          if(res['code'] == 200) {
            setState(() {
              orderList = res['data']['data'];
              calculateDailyTotals(orderList);
              isLoading = false;
            });
            print("order : $orderList");
          } else {
            setState(() {
              isLoading = false;
            });
          }
        }catch (e) {
          isLoading = false;
          print("$e");
        }
      }

      List<BarChartGroupData> getBarGroup() {
        final shortedKeys = dailyTotals.keys.toList()..sort();
        return List.generate(shortedKeys.length, (index) {
          final day = shortedKeys[index];
          final value = dailyTotals[day]!;

          return BarChartGroupData(x: index,
          barRods: [
            BarChartRodData(toY: value,
            width: 18,
            borderRadius: BorderRadius.circular(12),
            color: Colors.blue)
          ]);
        });
      }

      Future<void> pickFromDate(BuildContext context) async {
        DateTime? picked = await showDatePicker(
            context: context,
            initialDate: DateTime.now(),
            firstDate: DateTime(2023),
            lastDate: DateTime(2026),
            builder: (BuildContext context, Widget? child) {
              return Theme(data: ThemeData.light().copyWith(
                colorScheme: ColorScheme.light(
                  primary: Colors.blue,
                  onPrimary: Colors.white,
                  onSurface: Colors.black
                ),
              ), child: child! );
            }
        );


        if( picked != null) {
          setState(() {
            fromDate = picked;
          });
        }
      }

      Future<void> pickToDate(BuildContext context) async {
          DateTime? picked = await showDatePicker(
          context: context,
          initialDate: DateTime.now(),
          firstDate: DateTime(2023, 1, 1),
          lastDate: DateTime(2026, 12, 31),
          builder: (BuildContext context, Widget? child) {
            return Theme(
              data: ThemeData.light().copyWith(
                colorScheme: ColorScheme.light(
                  primary: Colors.blue,
                  onPrimary: Colors.white,
                  onSurface: Colors.black,
                ),
                dialogBackgroundColor: Colors.grey[200], // dialog background
              ),
              child: child!,
            );
          },
        );

        if (picked != null) {
          setState(() {
            toDate = picked;
          });
        }
      }

      void filterOrders() {
        if(fromDate == null || toDate == null ) return;

        setState(() {
          filterData  = orderList.where((order) {
            DateTime orderDate = DateTime.parse(order['created_at']).toLocal();
            return !orderDate.isBefore(fromDate!) && !orderDate.isAfter(toDate!);
          }).toList();
          calculateDailyTotals(filterData);
        });
      }

      @override
      void initState() {
        super.initState();
        getOrder();
      }

      @override
      Widget build(BuildContext context) {
        return Scaffold(
          appBar: AppBar(
            centerTitle: true,
            iconTheme: IconThemeData(color: Colors.white),
            title: Text("Order Graph", style:
              TextStyle(
                color: Colors.white
              ),),
          ),

          body: isLoading
          ? Center(child: CircularProgressIndicator(),)
          : SingleChildScrollView(
            child: Padding(padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                    Text("Daily Order total",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),),
                  SizedBox(height: 20,),
            
                  SizedBox(
                    height: 300,
                    child: BarChart(BarChartData(
                      barGroups: getBarGroup(),
                      gridData: FlGridData(show: true),
                      titlesData: FlTitlesData(
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 40
                          )
                        ),
                        rightTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              final sortedKeys =
                              dailyTotals.keys.toList()
                                ..sort();
            
                              if (value.toInt() >= sortedKeys.length) {
                                return const SizedBox();
                              }
                              return Text(
                                sortedKeys[value.toInt()].substring(5),
                                style: const TextStyle(fontSize: 10),
                              );
                            }
                          ),
                        ),
                      ),
                    ),),
                  ),
                  SizedBox(height: 20,),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => pickFromDate(context),
                        icon: Icon(Icons.calendar_today, color: Colors.blue,),
                        label: Text(
                          fromDate == null
                              ? "From Date"
                              : fromDate.toString().split(' ')[0],
                          style: TextStyle(
                            color: Colors.blue
                          ),
                        ),
                      ),

                      ElevatedButton.icon(
                          onPressed: () => pickToDate(context),
                          icon: Icon(Icons.calendar_today, color: Colors.blue,),
                          label: Text(
                            toDate == null
                                ? "To Date"
                                : toDate.toString().split(' ')[0],
                            style: TextStyle(
                              color: Colors.blue
                            ),
                          ))
                    ],
                  ),
                  SizedBox(height: 20,),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [ ElevatedButton(onPressed: () => filterOrders(),
                        child: Text("Filter Data",
                        style: TextStyle(
                          color: Colors.blue
                        ),)),
                      ],
                  )
                ],
              ),
            ),
          ),
        );
      }
    }
