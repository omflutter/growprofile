// lib/overlay_functions.dart

import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> showOverlayAndOpenServiceLink(
    String url, String serviceName, BuildContext context) async {
  try {
    // Request overlay permission if not granted



    // Save the service name to SharedPreferences
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('overlay_service_name', serviceName);

    // Open the service link first
    Uri serviceUrl = Uri.parse(url);
    if (await canLaunchUrl(serviceUrl)) {
      await launchUrl(serviceUrl, mode: LaunchMode.externalApplication);
      log("Service link opened.");
    } else {
      log("Could not launch the link.");
      // Inform the user
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not launch the link.')),
      );
      return;
    }

    // Show the overlay after the link is opened

    log("Overlay shown.");
  } catch (e) {
    log("Error in showOverlayAndOpenServiceLink: $e");
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('An error occurred while performing the action.')),
    );
  }
}
