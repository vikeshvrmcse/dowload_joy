import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zilly_funny_clone/authentication/registration_screen.dart';
import 'package:zilly_funny_clone/custom_widget/custom_input_field.dart';
import 'package:simple_circular_progress_bar/simple_circular_progress_bar.dart';
import 'package:google_fonts/google_fonts.dart';
import '../global_data/global_controller.dart';
import '../global_data/global_data.dart';
import 'authentication_controller.dart';
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailEditingController=TextEditingController();
  final TextEditingController passwordEditingController=TextEditingController();
  var authenticatingController = AuthenticationController();
  final ValueNotifier<double> _progressNotifier = ValueNotifier(0.0);
  final GlobalController globalController = Get.find<GlobalController>();

  @override
  void initState() {
    super.initState();
    _startProgress();
  }

  void _startProgress() {
    double progress = 0.0;
    Timer.periodic(Duration(milliseconds: 500), (timer) {
      progress += 10; // Increment progress by 10%
      if (progress > 100) {
        progress = 0; // Reset to 0 when 100% is reached
      }
      _progressNotifier.value = progress;
    });
  }
  @override
  Widget build(BuildContext context) {
    setState(() {});
    return Scaffold(
      body: SingleChildScrollView(
          child:Center(
            child: Column(
              children: [
                SizedBox(height: 100,),
                Image.asset("images/my_light_logo.png"),
                Text("WELCOME",
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                      decoration: TextDecoration.none,
                    color: Colors.yellow[50]
                  ),
                  ),
                SizedBox(height: 10,),
                Text("I'm glad to see you!",
                  style: TextStyle(
                    fontStyle: FontStyle.normal,
                    decoration: TextDecoration.none,
                    fontSize: 25,
                      letterSpacing: 1.2,
                    fontFamily: 'Arial',
                    fontWeight: FontWeight.w200,
                    color: Colors.yellow[50]
                  ),
                  ),
                SizedBox(height: 10,),
                Container(
                  padding: const EdgeInsets.all(8.0),
                  width: MediaQuery.of(context).size.width,
                  margin: EdgeInsets.symmetric(horizontal: 20),
                  child: CustomInputField(
                      textEditingController: emailEditingController,
                      labelString: "Email",
                      isObsecure: false,
                    iconData: Icons.email_outlined,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(8.0),
                  width: MediaQuery.of(context).size.width,
                  margin: EdgeInsets.symmetric(horizontal: 20),
                  child: CustomInputField(
                      textEditingController: passwordEditingController,
                      labelString: "Password",
                      isObsecure: true,
                    iconData: Icons.password_sharp,
                  ),
                ),
                //login
                //if not login then after what to do

            Obx(() => globalController.showProgressBar.value? Container(
              margin: EdgeInsets.symmetric(vertical: 20),
              //animation
              child: SimpleCircularProgressBar(
                size: 40,
                progressColors: [
                  Colors.black,
                  Colors.green,
                  Colors.lightGreenAccent,
                  Colors.yellowAccent
                ],
                backColor: Colors.transparent,
                animationDuration: 1,
                valueNotifier: _progressNotifier,
              ),
            ):
                Column(
                  children: [
                    Container(
                      margin: const EdgeInsets.symmetric(vertical: 10),
                      width: MediaQuery.of(context).size.width-58,
                      height: 54,
                      decoration: BoxDecoration(
                        color: Colors.lightGreenAccent,
                        borderRadius: BorderRadius.all(
                          Radius.circular(10)
                        ),
                      ),
                      child: InkWell(
                        onTap: (){
                          setState(() {

                          });
                          if(emailEditingController.text.isNotEmpty && passwordEditingController.text.isNotEmpty){
                            authenticatingController.loginNow(email:emailEditingController.text, password: passwordEditingController.text);
                          }
                        },
                        child: Center(
                          child: Text("Login",style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 20
                          ),),
                        ),
                      ),
                    ),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text("Don't have an account?",
                          style: TextStyle(
                          color: Colors.lightGreenAccent
                        ),),
                        SizedBox(width: 5,),
                        InkWell(
                          onTap: (){
                            //send user to signup screen
                            Get.to(RegistrationScreen());
                          },
                          child: Center(
                            child: Text("Signup now",
                              style: TextStyle(
                                  color: Colors.lightGreenAccent,
                                fontSize: 15,
                                fontWeight: FontWeight.bold
                              ),),
                          ),
                        )
                      ],
                    )
                  ],
                )

            ),
              ],
            ),
          )
      ),
    );
  }
}
