import 'package:flutter/material.dart';

import '../../../../app_config/colors.dart';





class RealSubscribersBottomSheet extends StatefulWidget {
  const RealSubscribersBottomSheet({super.key});

  @override
  State<RealSubscribersBottomSheet> createState() => _RealSubscribersBottomSheetState();
}

class _RealSubscribersBottomSheetState extends State<RealSubscribersBottomSheet> {
  TextEditingController videoLinkController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 16,),
          const Text('Channel Subscribers',style: TextStyle(fontSize: 20,fontWeight: FontWeight.w600,color: Colors.black),),
          const SizedBox(height: 18,),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: TextField(
              controller: videoLinkController,
              style: const TextStyle(color: Colors.black,fontWeight: FontWeight.w500 ),
              cursorColor: Colors.black,
              decoration: InputDecoration(
                //contentPadding: EdgeInsets.only(left: 10),

                  hintText: 'Enter Channel Link',
                  hintStyle: TextStyle(color: Colors.grey.shade700,fontWeight: FontWeight.w400),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(26),
                      borderSide: const BorderSide(color: Colors.black,width: 1.3)
                  ),
                  suffixIcon: IconButton(
                    onPressed: (){
                      videoLinkController.clear();
                    },
                    icon: const Icon(Icons.cancel,color: Colors.black,size: 34,),
                  )
              ),

            ),
          ),
          const SizedBox(height: 5,),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              'Ensure that the channel is public',
              style: TextStyle(color: Colors.red.shade700,fontWeight: FontWeight.w400, fontSize: 14),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 20,),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: 18),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: myGreenColor
                ),
                child: const Center(child: Text('Submit',style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w400
                ),
                ),
                ),
              ),

              const SizedBox(width: 10,),
              TextButton(onPressed: (){

                Navigator.of(context).pop();

              }, child: const Text('Cancel',style: TextStyle(
                fontWeight: FontWeight.w400, color: Colors.black,
              ),))
            ],
          ),
          const SizedBox(height: 10,),

        ],
      ),
    );
  }

}
