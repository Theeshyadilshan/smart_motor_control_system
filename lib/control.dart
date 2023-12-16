// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import 'package:syncfusion_flutter_sliders/sliders.dart';
import 'package:lottie/lottie.dart';
import 'package:digital_lcd_number/digital_lcd_number.dart';
import 'package:animated_flip_counter/animated_flip_counter.dart';

class ControlScreen extends StatefulWidget {
  final BluetoothConnection connection;
  const ControlScreen({
    Key? key,
    required this.connection,
  }) : super(key: key);

  @override
  State<ControlScreen> createState() => _ControlScreenState();
}

class _ControlScreenState extends State<ControlScreen> {
  Future<void> sendData(String message) async {
    Uint8List data = Uint8List.fromList(utf8.encode(message));

    widget.connection.output.add(data);

    widget.connection.output.allSent.then((_) {
      print('Sent message: $message');
    });
  }

  Future<void> motorSpeedControl(double value) async {
    if (value == 50.0) {
      sendData('0');
    } else if (value == 60.0) {
      sendData('1');
    } else if (value == 70.0) {
      sendData('2');
    } else if (value == 80.0) {
      sendData('3');
    } else if (value == 90.0) {
      sendData('4');
    } else if (value == 100.0) {
      sendData('5');
    }
  }
  Future<void> timeControl(double value) async {
    if (value == 5.0) {
      sendData('a');
    } else if (value == 15.0) {
      sendData('b');
    } else if (value == 25.0) {
      sendData('c');
    } else if (value == 35.0) {
      sendData('d');
    } else if (value == 45.0) {
      sendData('e');
    } else if (value == 55.0) {
      sendData('f');
    }
  }
int time = 5;
  @override
  void initState() {
    receiveData();
    Timer.periodic(Duration(seconds: 1), (timer) {
      setState(() {
        // Decrement the counter
        

        // Check if the counter reaches 0 and stop the timer if needed
        if (time <= 0) {
          time=0;
        }else{
          time--;
        }
      });
    });
    super.initState();
  }

  String temp = '0';
  String power = '100';
  double sliderTime=5;
  
  void receiveData() {
    
    widget.connection.input!.listen((Uint8List data) {
      String message = utf8.decode(data);
      setState(() {
        temp = message.split('_')[0].trim();
        power = message.split('_')[1].trim();
        time = int.parse(message.split('_')[2].trim());
        sliderTime=double.parse(time.toString());
        _value = double.parse(power);
      });
      
      print('Received message: $message');
    }).onDone(() {
      print('Connection closed');
    });
    sendData('i');
  }

  double _value = 100.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: Stack(children: [
      Image.asset(
        'assets/images/bg.jpg',
        height: MediaQuery.of(context).size.height * 1 / 3,
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 35),
        child: Row(
          children: [
            InkWell(
                onTap: () {
                  Navigator.of(context).pop();
                },
                child: const Icon(Icons.arrow_back_ios)),
            const Text(
              'Smart Motor Control System',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
      Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            SizedBox(
              height: MediaQuery.of(context).size.height * 1 / 2,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  SfSlider.vertical(
                    activeColor: Colors.blueAccent,
                    min: 50,
                    max: 100,
                    value: _value,
                    interval: 10,
                    showTicks: true,
                    showLabels: true,
                    enableTooltip: true,
                    stepSize: 10,
                    onChanged: (dynamic value) async {
                      await motorSpeedControl(value);
                      setState(() {
                        _value = value;
                      });
                    },
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Row(
                        children: [
                          Lottie.asset('assets/images/fan.json', height: 100),
                          const SizedBox(
                            width: 5,
                          ),
                          Column(
                            children: [
                              const Text('Power'),
                              AnimatedFlipCounter(
                                duration: const Duration(milliseconds: 500),
                                value: _value,
                                textStyle: const TextStyle(
                                  fontSize: 65,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 2.0,
                                  color: Colors.yellow,
                                  shadows: [
                                    BoxShadow(
                                      color: Colors.orange,
                                      offset: Offset(5, 5),
                                      blurRadius: 6,
                                    ),
                                  ],
                                ),
                              )
                            ],
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Lottie.asset('assets/images/temp.json', height: 100),
                          const SizedBox(
                            width: 5,
                          ),
                          Column(
                            children: [
                              const Text('Temperature'),
                              AnimatedFlipCounter(
                                duration: const Duration(milliseconds: 500),
                                value: int.parse(temp),
                                textStyle: const TextStyle(
                                  fontSize: 65,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 2.0,
                                  color: Colors.yellow,
                                  shadows: [
                                    BoxShadow(
                                      color: Colors.orange,
                                      offset: Offset(5, 5),
                                      blurRadius: 6,
                                    ),
                                  ],
                                ),
                              )
                            ],
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Lottie.asset('assets/images/clock.json', height: 100),
                          const SizedBox(
                            width: 5,
                          ),
                          Column(
                            children: [
                              const Text('Time'),
                              AnimatedFlipCounter(
                                duration: const Duration(milliseconds: 500),
                                value: time,
                                textStyle: const TextStyle(
                                  fontSize: 65,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 2.0,
                                  color: Colors.yellow,
                                  shadows: [
                                    BoxShadow(
                                      color: Colors.orange,
                                      offset: Offset(5, 5),
                                      blurRadius: 6,
                                    ),
                                  ],
                                ),
                              )
                            ],
                          ),
                        ],
                      ),
                    ],
                  )
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: SfSlider(
                activeColor: Colors.redAccent,
                min: 5,
                max: 45,
                value: sliderTime,
                interval: 10,
                showTicks: true,
                showLabels: true,
                enableTooltip: true,
                stepSize: 10,
                onChanged: (dynamic value) async {
                  await timeControl(value);
                  setState(() {
                    sliderTime=value;
                  });
                },
              ),
            ),
          ],
        ),
      ),
      const Align(alignment: Alignment.bottomRight,child: Padding(
        padding: EdgeInsets.all(10.0),
        child: Text('EEE3305-Embedded System Project',style: TextStyle(fontWeight: FontWeight.bold)),
      ),)
    ]));
  }
}
