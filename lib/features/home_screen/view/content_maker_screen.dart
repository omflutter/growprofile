import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:growprofile/app_config/text.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../../../app_config/colors.dart';



class ContentMakerScreen extends ConsumerStatefulWidget {
  static const routeName = 'ContentMakerScreen';
  const ContentMakerScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ContentMakerScreen> createState() => ContentMakerScreenState();
}

class ContentMakerScreenState extends ConsumerState<ContentMakerScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;


  Widget _buildDropdownField( String value, List<String> items) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: DropdownButtonFormField<String>(
        value: value,
        onChanged: (newValue) {
          setState(() {
            value = newValue!;
          });
        },
        items: items.map((item) {
          return DropdownMenuItem<String>(
            value: item,
            child: Text(item),
          );
        }).toList(),
        decoration: InputDecoration(

          contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
          border: OutlineInputBorder(
            borderSide: const BorderSide(color: Colors.grey),
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }


  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: myLightGreyColor,
        systemOverlayStyle: const SystemUiOverlayStyle(statusBarColor: Colors.black),

        title: Text(
          'Content Maker',
          style: MyTextStyle.mediumLarge.copyWith(color: Colors.white, fontWeight: FontWeight.w500),
        ),
        actions: [
          InkWell(
            onTap: () {
              //Navigator.of(context).push(MaterialPageRoute(builder: (context) => ThisPage(),));
            },
            child: Container(
              height: 4.2.h,
              width: 4.2.h,
              decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  image: DecorationImage(
                      image: AssetImage('images/coin_logo.png'),
                      fit: BoxFit.fill)),
            ),
          ),
           Text('50', style: MyTextStyle.mediumText.copyWith(color: Colors.white, fontWeight: FontWeight.w500)),
           SizedBox(width: 5.w),
        ],
      ),
      body: Column(
        children: [
          TabBar(
            controller: _tabController,
            indicatorColor: Colors.black,
            dividerColor: Colors.black,
            tabs:   [
              Container( height: 6.h,child: Center(child: Text('Create',style: MyTextStyle.smallText.copyWith(fontSize: 16.sp, fontWeight: FontWeight.w500),),),),
              Container( height: 6.h,child: Center(child: Text('Saved',style: MyTextStyle.smallText.copyWith(fontSize: 16.sp, fontWeight: FontWeight.w500)),),),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildTab1(),
                _buildTab2(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTab1() {
    return Padding(
      padding:  EdgeInsets.symmetric(horizontal: 3.6 .w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
           SizedBox(height: 2.5.h),
           Text(
            'Tools',
            style: MyTextStyle.mediumText.copyWith(fontWeight: FontWeight.w500),
          ),
          SizedBox(height: 1.h),
          TextField(
            cursorColor: Colors.black,
            maxLines: 5,
            scribbleEnabled: true,
            decoration: InputDecoration(
              hintText: 'What is your video about?',
              hoverColor: Colors.black,
              fillColor: Colors.black,
              focusColor: Colors.black,
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Colors.black,width: 1.7),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              enabledBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: Colors.black,width: 1.7),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),

          SizedBox(height: 3.h ),
           Text(
             'Service',
             style: MyTextStyle.mediumText.copyWith(fontWeight: FontWeight.w500),
           ),
           SizedBox(height: 5,),

          _buildDropdownField( 'Title Generator', ['Title Generator','aman1', 'aman2', 'aman3']),
           SizedBox(height: 4.h),
          Container(
            height: 6.h,
            margin: EdgeInsets.symmetric(horizontal: 15.w),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                color: myGreenColor
            ),
            child: Center(
              child: Text(
                'Create',
                style: MyTextStyle.mediumText.copyWith(color: Colors.white,fontWeight: FontWeight.w500),
              ),
            ),
          ),

          const Expanded(child: Text('')),

          Container(
            height: 12.h,
            margin: EdgeInsets.symmetric(vertical: 2.8.h),
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              gradient: LinearGradient(
                colors: [ Colors.blue.shade700 , Colors.purple.shade800 ],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.5),
                  spreadRadius: 1,
                  blurRadius: 3,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Center(
              child: Row(
                children: [
                  SizedBox(width: 3.w,),
                  SizedBox(
                    height: 6.h,
                    width: 6.h,
                    child: Image.asset('images/coin_logo.png'),
                   ),
                   SizedBox(width: 1.w),
                   Text('Get Unlimited Access',style: MyTextStyle.mediumText.copyWith(fontStyle: FontStyle.italic,fontWeight: FontWeight.w500,color: Colors.white),),
                  const Spacer(),
                  Container(
                    height: 5.h,
                    padding:  EdgeInsets.symmetric(horizontal: 5.w ),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.white,width: 1.4),
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child:  Center(child: Text(
                      'Go',style:  MyTextStyle.smallText.copyWith(color: Colors.white),
                    ),),
                  ),
                   SizedBox(width: 4.3.w)
                ],
              ),
            ),
          ),


        ],
      ),
    );
  }

  Widget _buildTab2() {
    return  Center(
      child: Text(
        'Oops you haven\'t saved any yet!!',
        style: MyTextStyle.mediumText.copyWith(fontWeight: FontWeight.w500),
      ),
    );
  }


  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}



