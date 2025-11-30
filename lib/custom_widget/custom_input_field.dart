import 'package:flutter/material.dart';
class CustomInputField extends StatelessWidget {
  final TextEditingController textEditingController;
  final IconData? iconData;
  final String? assetReference;
  final String labelString;
  final bool isObsecure;

  CustomInputField({
    required this.textEditingController,
    this.iconData,
    this.assetReference,
    required this.labelString,
    required this.isObsecure,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: textEditingController,
      decoration: InputDecoration(
        labelText: labelString,
        prefixIcon: iconData != null
            ? Icon(iconData)
            : (assetReference != null
            ? Padding(
          padding: EdgeInsets.all(16.0),
          child: Image.asset(
            assetReference!,
            width: 10,
            height: 10,
          ),
        )
            : null), // Handle the case where assetReference is null
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide(
            color: Colors.lightGreenAccent,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide(
            color: Colors.white,
          ),
        ),
      ),
      obscureText: isObsecure,
    );
  }
}