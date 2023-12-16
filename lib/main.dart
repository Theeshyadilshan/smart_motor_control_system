import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:motor_control_system/control.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:loading_indicator/loading_indicator.dart';
import 'package:fluttertoast/fluttertoast.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
          fontFamily: GoogleFonts.poppins().fontFamily,
          scaffoldBackgroundColor: Colors.white),
      home: BluetoothApp(),
    );
  }
}

class BluetoothApp extends StatefulWidget {
  @override
  _BluetoothAppState createState() => _BluetoothAppState();
}

class _BluetoothAppState extends State<BluetoothApp> {
  FlutterBluetoothSerial flutterBluetoothSerial =
      FlutterBluetoothSerial.instance;
  late BluetoothConnection connection;
  BluetoothDevice? hc05;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    initBluetooth();
  }

  void initBluetooth() async {
    bool? isAvailable = await flutterBluetoothSerial.isAvailable;
    if (!isAvailable!) {
      await flutterBluetoothSerial.requestEnable();
    }
  }

  void discoverDevices() async {
    List<BluetoothDevice> devices = [];
    try {
      bool permOne = await Permission.bluetoothScan.request().isGranted;
      bool permTwo = await Permission.bluetoothAdvertise.request().isGranted;
      bool permThree = await Permission.bluetoothConnect.request().isGranted;
      bool permFour = await Permission.location.request().isGranted;
      if (permOne && permTwo && permThree && permFour) {
        devices = await flutterBluetoothSerial.getBondedDevices();
      }
    } catch (ex) {
      print('Error: $ex');
    }

    setState(() {
      hc05 = devices.firstWhere((device) => device.name == 'HC-05');
    });

    if (hc05 != null && mounted) {
      AwesomeDialog(
        context: context,
        animType: AnimType.scale,
        dialogType: DialogType.info,
        body: Center(
          child: Text(
            '${hc05!.name} ${hc05!.address}',
            style: const TextStyle(fontStyle: FontStyle.italic),
          ),
        ),
        btnOkText: 'Connect',
        btnOkOnPress: connectToDevice,
      ).show();
    }
  }

  void connectToDevice() async {
    try {
      setState(() {
        isLoading = true;
      });
      connection = await BluetoothConnection.toAddress(hc05!.address);

      if (connection.isConnected) {
        print('Connection successful!');
        setState(() {
          isLoading = false;
        });
        if (mounted) {
          Navigator.of(context).push(MaterialPageRoute(
            builder: (context) => ControlScreen(
              connection: connection,
            ),
          ));
        }
      } else {
        Fluttertoast.showToast(
          msg: 'Connection failed',
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
        );
        setState(() {
          isLoading = false;
        });
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Connection failed',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Stack(
          children: [
            Image.asset(
              'assets/images/bg.jpg',
              height: MediaQuery.of(context).size.height * 1 / 3,
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 35),
              child: Text(
                'Smart Motor Control System',
                style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
              ),
            ),
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (isLoading)
                    const SizedBox(
                      height: 75,
                      child: LoadingIndicator(
                          indicatorType: Indicator.circleStrokeSpin,
                          colors: [Colors.white],
                          strokeWidth: 2,
                          backgroundColor: Colors.white,
                          pathBackgroundColor: Colors.lightBlueAccent),
                    ),
                  if (!isLoading)
                    InkWell(
                      onTap: discoverDevices,
                      child: Column(
                        children: [
                          Lottie.asset('assets/images/bluetooth-animation.json',
                              height: 100),
                          const Text(
                            'Tap here to connect Control System',
                            style: TextStyle(fontSize: 15),
                          )
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const Align(
              alignment: Alignment.bottomRight,
              child: Padding(
                padding: EdgeInsets.all(10.0),
                child: Text('EEE3305-Embedded System Project',
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            )
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    connection.dispose();
    super.dispose();
  }
}
