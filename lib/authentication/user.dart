// import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
class User{
  final String? name;
  final String? uid;
  final String? image;
  final String? email;
  final String? youtube;
  final String? facebook;
  final String? twitter;
  final String? instagram;

  User({this.name, this.uid, this.image, this.email, this.youtube, this.facebook, this.twitter, this.instagram});

  Map<String, dynamic> toJson()=>{
    "name":name,
    "uid":uid,
    'image':image,
    "email":email,
    "youtube":youtube,
    "facebook":facebook,
    "twitter":twitter,
    "instagram":instagram

  };

  // static User fromSnap(DocumentSnapshot snapshot){
  //   var dataSnapshot=snapshot.data() as Map<String, dynamic>;
  //   return User(
  //     name: dataSnapshot["name"],
  //     uid: dataSnapshot["uid"],
  //     image: dataSnapshot["image"],
  //     email: dataSnapshot["email"],
  //     youtube: dataSnapshot["youtube"],
  //     facebook: dataSnapshot["facebook"],
  //     instagram: dataSnapshot["instagram"],
  //   );
  //}
}