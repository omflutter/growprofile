



import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:growprofile/widgets/my_scaffold_messenger.dart';


final boolProvider = StateProvider<bool>((ref) => false);

var homeScreenProvider = Provider((ref) => HomeScreenController(ref:  ref) );

class HomeScreenController {
  ProviderRef ref;

  HomeScreenController( {
    required this.ref
   });




    ///// shorts promotion controller /////
  TextEditingController shortsController = TextEditingController();
   shortsSubmit(BuildContext context){

      ref.read(boolProvider.notifier).state = true;

     Future.delayed(Duration(seconds: 2), () {
       ref.read(boolProvider.notifier).state = false;
       Navigator.pop(context);
       CustomSnackbar.show(context, 'Link Sent');
     },);

   }


    ///// real subscriber controller /////
  TextEditingController realSubscriberContoller = TextEditingController();
   SubscriberSubmit(){
     return null;
   }


    ///// video view controller /////
  TextEditingController viewsController = TextEditingController();
   VideoViewSubmit(){
     return null;
   }

    /////  remove negative remarks controller /////
  TextEditingController removeRemarksController = TextEditingController();
    RemoveRemarkSubmit(){
       return null;
    }






}