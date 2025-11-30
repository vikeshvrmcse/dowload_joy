import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:simple_circular_progress_bar/simple_circular_progress_bar.dart';
import 'package:zilly_funny_clone/authentication/authentication_controller.dart';
import 'package:zilly_funny_clone/authentication/login_screen.dart';

import '../custom_widget/custom_input_field.dart';
import '../global_data/global_controller.dart';
import '../global_data/global_data.dart';
class RegistrationScreen extends StatefulWidget {
  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final TextEditingController userNameEditingController=TextEditingController();
  final TextEditingController emailEditingController=TextEditingController();
  final TextEditingController passwordEditingController=TextEditingController();
  final GlobalController globalController = Get.find<GlobalController>();
  var authenticatingController = AuthenticationController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
          child:Center(
            child: Column(
              children: [
                SizedBox(height: 70,),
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
                SizedBox(height: 5,),
                Text("CREATE ACCOUNT",
                  style: TextStyle(
                      fontStyle: FontStyle.normal,
                      decoration: TextDecoration.none,
                      fontSize: 20,
                      letterSpacing: 1.2,
                      fontFamily: 'Arial',
                      fontWeight: FontWeight.w500,
                      color: Colors.yellow
                  ),
                ),
                SizedBox(height: 5,),

                GestureDetector(
                  onTap: (){
                    authenticatingController.chooseImageFromGallery();
                  },
                  child:
                    const CircleAvatar(
                      backgroundImage: AssetImage("images/my_light_logo.png"),
                      radius: 40,
                      backgroundColor: Colors.brown,
                    ),
                  ),
                Container(
                  padding: const EdgeInsets.all(8.0),
                  width: MediaQuery.of(context).size.width,
                  margin: EdgeInsets.symmetric(horizontal: 20),
                  child: CustomInputField(
                    textEditingController: userNameEditingController,
                    labelString: "Username",
                    isObsecure: false,
                    iconData: Icons.person,
                  ),
                ),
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
            Obx(() => globalController.showProgressBar.value?Container(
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
                animationDuration: 5,
              ),
            ):
                Column(
                  children: [
                    Container(
                      margin: EdgeInsets.symmetric(vertical: 10),
                      width: MediaQuery.of(context).size.width-58,
                      height: 54,
                      decoration: BoxDecoration(
                        color: Colors.limeAccent,
                        borderRadius: BorderRadius.all(
                            Radius.circular(10)
                        ),
                      ),
                      child: InkWell(
                        onTap: (){
                          setState(() {
                            globalController.showProgressBar.value;
                          });
                          if(
                          authenticatingController.profileImage!=null
                          && userNameEditingController.text.isNotEmpty &&
                          emailEditingController.text.isNotEmpty &&
                          passwordEditingController.text.isNotEmpty
                          ){
                            authenticatingController.createNewAccount(
                                authenticatingController.profileImage!,
                                userNameEditingController.text,
                                emailEditingController.text,
                              passwordEditingController.text
                            );
                          }
                        },
                        child: Center(
                          child: Text("Signup",style: TextStyle(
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
                              color: Colors.limeAccent
                          ),),
                        SizedBox(width: 5,),
                        InkWell(
                          onTap: (){
                            //send user to signup screen
                            Get.to(LoginScreen());
                          },
                          child: Center(
                            child: Text("Login now",
                              style: TextStyle(
                                  color: Colors.limeAccent,
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold
                              ),),
                          ),
                        )
                      ],
                    )
                  ],
                )
            )
              ],
            ),
          )
      ),
    );
  }
}
