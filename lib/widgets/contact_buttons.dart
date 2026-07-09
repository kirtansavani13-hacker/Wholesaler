import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class ContactButtons extends StatelessWidget {
  final String phone;
  final String email;
  final String name;

  const ContactButtons({
    Key? key,
    required this.phone,
    required this.email,
    required this.name,
  }) : super(key: key);

  Future<void> _makeCall() async {
    // Sanitize phone number (remove spaces, etc.)
    final cleanPhone = phone.replaceAll(RegExp(r'\s+'), '');
    final Uri url = Uri.parse('tel:$cleanPhone');
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url);
      }
    } catch (e) {
      debugPrint("Could not launch phone call: $e");
    }
  }

  Future<void> _sendEmail() async {
    final Uri url = Uri(
      scheme: 'mailto',
      path: email,
      queryParameters: {
        'subject': 'Inquiry about products - Wholesale Price Finder',
      },
    );
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url);
      }
    } catch (e) {
      debugPrint("Could not launch email: $e");
    }
  }

  Future<void> _openWhatsApp() async {
    // Sanitize phone for WhatsApp link. WhatsApp requires country code (e.g. 91 for India).
    // If phone starts with + or already has 91, clean it. Otherwise prepend 91 for Indian wholesalers.
    var cleanPhone = phone.replaceAll(RegExp(r'[^\d]'), '');
    if (cleanPhone.length == 10) {
      cleanPhone = '91$cleanPhone';
    }
    
    final Uri url = Uri.parse('https://wa.me/$cleanPhone?text=${Uri.encodeComponent("Hello $name, I found your wholesale pricing on Wholesale Price Finder app and am interested in your products.")}');
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      debugPrint("Could not launch WhatsApp: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: const Icon(Icons.phone, color: Color(0xFF1976D2)),
          tooltip: 'Call Wholesaler',
          onPressed: _makeCall,
        ),
        IconButton(
          icon: const Icon(Icons.message, color: Color(0xFF25D366)), // WhatsApp Color
          tooltip: 'WhatsApp',
          onPressed: _openWhatsApp,
        ),
        IconButton(
          icon: const Icon(Icons.email, color: Color(0xFFD44638)), // Gmail Red
          tooltip: 'Email',
          onPressed: _sendEmail,
        ),
      ],
    );
  }
}
