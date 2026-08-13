import 'package:flutter/material.dart';
import 'package:esderp/constants/app_color.dart';
import 'package:esderp/constants/size.dart';

class CustomButton extends StatelessWidget {
  const CustomButton({
    Key? key,
    this.text,
    this.press,
    this.color = kPrimary,
    this.textColor = kDark,
    this.width=335,
  }) : super(key: key);
  final String? text;
  final VoidCallback? press;
  final Color? color;
  final Color? textColor;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: getScreenHeight(45),
      width: getScreeWidth(width!),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(0),
      ),
      child: ElevatedButton(
        onPressed: press,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          disabledForegroundColor: Colors.transparent.withOpacity(0.38), disabledBackgroundColor: Colors.transparent.withOpacity(0.12),
          shadowColor: Colors.transparent,
        ),
        child: Text(
          text!,
          style: TextStyle(
            fontSize: getTextSize(16),
            fontWeight: FontWeight.bold,
            letterSpacing: 0.3,
            color: textColor,
          ),
        ),
      ),
    );
  }
}
