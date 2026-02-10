import 'package:flutter/material.dart';
import 'dart:io';
import '../models/contact.dart';

class ContactAvatar extends StatelessWidget {
  final Contact contact;
  final double radius;

  const ContactAvatar({
    super.key,
    required this.contact,
    this.radius = 20,
  });

  @override
  Widget build(BuildContext context) {
    if (contact.photoPath != null && contact.photoPath!.isNotEmpty) {
      return CircleAvatar(
        radius: radius,
        backgroundImage: FileImage(File(contact.photoPath!)),
      );
    } else {
      final colors = [
        Colors.blue,
        Colors.green,
        Colors.orange,
        Colors.purple,
        Colors.red,
        Colors.teal,
        Colors.indigo,
        Colors.pink,
      ];
      final colorIndex = contact.fullName.hashCode % colors.length;

      return CircleAvatar(
        radius: radius,
        backgroundColor: colors[colorIndex],
        child: Text(
          contact.initials,
          style: TextStyle(
            color: Colors.white,
            fontSize: radius * 0.6,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }
  }
}