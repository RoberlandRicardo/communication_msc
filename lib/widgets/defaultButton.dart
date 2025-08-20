
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:msc_communication/chanels/SasSDK2.dart';

class Defaultbutton extends StatelessWidget {
  const Defaultbutton({super.key, required this.onTap, this.colorButton = Colors.blueAccent, required this.text});
  
  final GestureTapCallback onTap;
  final Color colorButton;
  final String text;

  @override
  Widget build(BuildContext context) {

    final SasSdkController controller = Get.find<SasSdkController>();

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 40,
        decoration: BoxDecoration(
          color: colorButton,
          borderRadius: BorderRadius.circular(8)
        ),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 16,
              color: Colors.white,
              fontWeight: FontWeight.bold
            ),
          ),
        ),
      ),
    );
  }
}