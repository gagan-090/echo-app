import 'package:flutter/material.dart';

class AppShadows {
  static const List<BoxShadow> shadowBubble = [
    BoxShadow(
      color: Color(0x14000000), 
      blurRadius: 2, 
      offset: Offset(0, 1),
    ),
  ];
  
  static const List<BoxShadow> shadowCard = [
    BoxShadow(
      color: Color(0x10000000), 
      blurRadius: 8, 
      offset: Offset(0, 2),
    ),
  ];
  
  static const List<BoxShadow> shadowModal = [
    BoxShadow(
      color: Color(0x20000000), 
      blurRadius: 32, 
      offset: Offset(0, 8),
    ),
  ];
}
