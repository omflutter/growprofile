import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


var settingsScreenProvider = Provider((ref) => SettingsScreenController(ref: ref) );

class SettingsScreenController{
  ProviderRef ref;
  SettingsScreenController( {required this.ref} );


  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController issueController = TextEditingController();




}