import 'package:chat_app/config/database.dart';
import 'package:chat_app/config/shared_preference.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:random_string/random_string.dart';

class ChatScreen extends StatefulWidget {
  String name, profileUrl, username;
  ChatScreen(
      {required this.name, required this.profileUrl, required this.username});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  String? myUserName, myName, myEmail, myPic, chatRoomId, MessageId;
  TextEditingController messageController = TextEditingController();

  getDatafromShared() async {
    myUserName = await SharedPreferenceHelper().getUserUserName();
    myName = await SharedPreferenceHelper().getUserDisplayName();
    myEmail = await SharedPreferenceHelper().getUserEmail();
    myPic = await SharedPreferenceHelper().getUserImage();

    chatRoomId = await getChatRoomIdbyUserName(widget.username, myUserName!);

    setState(() {});
  }

  @override
  void initState() {
    // TODO: implement initState
    getDatafromShared();
    super.initState();
    print(getDatafromShared());
  }

  getChatRoomIdbyUserName(String a, String b) {
    if (a.substring(0, 1).codeUnitAt(0) > b.substring(0, 1).codeUnitAt(0)) {
      return '$b\_$a';
    } else {
      return '$a\_$b';
    }
  }

  addMessage(bool sendClicked) async {
    if (messageController.text != '') {
      String message = messageController.text;
      messageController.text = '';

      DateTime now = DateTime.now();
      String formetDate = DateFormat('h:mma').format(now);

      Map<String, dynamic> messageInfo = {
        'message': message,
        'sendBy': myUserName,
        'ts': formetDate,
        'time': FieldValue.serverTimestamp(),
        'imgUrl': myPic
      };
      MessageId = randomAlphaNumeric(10);

      await DatabaseMethod()
          .addMessage(chatRoomId!, MessageId!, messageInfo)
          .then((value) {
        Map<String, dynamic> lastMessageInfo = {
          'lastMessage': message,
          'lastMessageSendTs': formetDate,
          'time': FieldValue.serverTimestamp(),
          'lastMessageSendBy': myUserName
        };

        DatabaseMethod().updateLastMessageSend(chatRoomId!, lastMessageInfo!);
        if (sendClicked) {
          message = '';
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 60,
              child: Container(
                decoration: BoxDecoration(color: Colors.white70),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    children: [
                      CircleAvatar(
                        child: Icon(Icons.person),
                        radius: 30,
                      ),
                      SizedBox(
                        width: 10,
                      ),
                      Text(
                        '$myName',
                        style: GoogleFonts.poppins(
                            textStyle: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w600)),
                      )
                    ],
                  ),
                ),
              ),
            ),
            Column(
              children: [
                Align(
                  alignment: Alignment.bottomLeft,
                  child: Container(
                    margin: EdgeInsets.all(24),
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                        color: Colors.lightBlue,
                        borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(24),
                            topLeft: Radius.circular(6),
                            bottomRight: Radius.circular(6),
                            topRight: Radius.circular(6))),
                    child: Text(
                      'How are you ?',
                      style: GoogleFonts.daiBannaSil(
                          textStyle: TextStyle(
                              fontSize: 24, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.bottomRight,
                  child: Container(
                    margin: EdgeInsets.all(24),
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                        color: Colors.grey,
                        borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(24),
                            topLeft: Radius.circular(6),
                            bottomRight: Radius.circular(6),
                            topRight: Radius.circular(6))),
                    child: Text(
                      'I am fine',
                      style: GoogleFonts.daiBannaSil(
                          textStyle: TextStyle(
                              fontSize: 24, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ),
              ],
            ),
            Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Expanded(
                  child: TextField(
                    controller: messageController,
                    decoration: InputDecoration(
                        hintText: 'Write Message',
                        prefixIcon: Icon(Icons.message_outlined),
                        contentPadding:
                            EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                        filled: true,
                        fillColor: Colors.grey.shade300,
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide: BorderSide.none)),
                  ),
                ),
                ElevatedButton(
                    onPressed: () {
                      addMessage(true);
                    },
                    child: Text('Send'))
              ],
            )
          ],
        ),
      ),
    );
  }
}
