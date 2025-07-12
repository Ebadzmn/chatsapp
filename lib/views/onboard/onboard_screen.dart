import 'package:chat_app/config/assets_path.dart';
import 'package:chat_app/config/auth_controller.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class OnboardScreen extends StatelessWidget {
  const OnboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
          child: Column(
        children: [
          SizedBox(
            height: 130,
          ),
          Center(child: Image.asset(AssetsPath.onBoardImages)),
          SizedBox(
            height: 30,
          ),
          Text(
            textAlign: TextAlign.center,
            'Connect easily with \n your family and friends\nover countries',
            style: GoogleFonts.poppins(
                textStyle:
                    TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
          ),
          Spacer(),
          GestureDetector(
            onTap: () {
              AuthController().signInWithGoogle(context);
            },
            child: Container(
              width: double.infinity,
              height: 50,
              margin: EdgeInsets.only(left: 30, right: 30),
              padding: EdgeInsets.only(left: 80, right: 60),
              decoration: BoxDecoration(
                  color: Colors.black, borderRadius: BorderRadius.circular(20)),
              child: GestureDetector(
                onTap: () {
                  print('Button click');
                },
                child: Row(
                  children: [
                    Image.asset(
                      AssetsPath.googleImages,
                      width: 40,
                      height: 30,
                    ),
                    SizedBox(
                      width: 10,
                    ),
                    Text(
                      'Sign in to Google',
                      style: GoogleFonts.inter(
                          textStyle:
                              TextStyle(fontSize: 16, color: Colors.white)),
                    )
                  ],
                ),
              ),
            ),
          ),
          SizedBox(
            height: 80,
          )
        ],
      )),
    );
  }
}
