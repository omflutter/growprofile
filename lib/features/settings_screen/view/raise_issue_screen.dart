import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:growprofile/app_config/text.dart';
import 'package:growprofile/features/settings_screen/settings_screen_controller/settings_screen_controller.dart';
import 'package:growprofile/features/settings_screen/widgets/my_custom_textfield.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../../../../app_config/colors.dart';

class RaiseIssueScreen extends ConsumerStatefulWidget {
  static const String routeName = 'RaiseIssueScreen';
  @override
  ConsumerState<RaiseIssueScreen> createState() => _RaiseIssueScreenState();
}

class _RaiseIssueScreenState extends ConsumerState<RaiseIssueScreen> {


  @override
  Widget build(BuildContext context) {
    var settingsData = ref.read(settingsScreenProvider);
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          iconTheme: IconThemeData(color: Colors.white),
          title: Text('Raise an Issue',style: MyTextStyle.mediumLarge.copyWith(fontWeight: FontWeight.w500,color: Colors.white),),
          backgroundColor: myLightGreyColor,
        ),
        body: Padding(
          padding: EdgeInsets.symmetric(horizontal: 3.5.w),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: 3.h,),
                MyCustomTextfield(
                    controller: settingsData.nameController,
                    labelText: 'Your name',
                    maxLines: 1,
                    keyboardType: TextInputType.text ),
            
                SizedBox(height: 2.3.h),
            
                MyCustomTextfield(
                    controller: settingsData.emailController,
                    labelText: 'Your email',
                    maxLines: 1,
                    keyboardType: TextInputType.text ),
            
            
                SizedBox(height: 2.3.h),
            
                MyCustomTextfield(
                    controller: settingsData.issueController,
                    labelText: 'Describe your issue',
                    maxLines: 5,
                    keyboardType: TextInputType.text ),
            
                SizedBox(height: 2.3.h),
            
                Container(
                  height: 6.h,
                  width: 20.w,
                  decoration: BoxDecoration(
                    color: myGreenColor,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  margin: EdgeInsets.symmetric( horizontal: 20.w, vertical: 3.h ),
                  child: Center(
                    child: Text('Submit',style: MyTextStyle.mediumText.copyWith(color: Colors.white,fontWeight: FontWeight.w500),),
                  ),
                ),
            
                SizedBox(height: 25.h),
            
                TextButton(
                  onPressed: () {
            
                  },
                  child: Text('or contact us',style: MyTextStyle.mediumText.copyWith(color: Colors.black, fontWeight: FontWeight.w500),),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }


}
