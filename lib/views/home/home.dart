import 'package:chat_app/config/database.dart';
import 'package:chat_app/config/shared_preference.dart';
import 'package:chat_app/views/chat/chat_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class Home extends StatefulWidget {
  Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  String? myUserName, myName, myEmail, myPic, chatRoomId, MessageId;

  getDatafromShared() async {
    myUserName = await SharedPreferenceHelper().getUserUserName();
    myName = await SharedPreferenceHelper().getUserDisplayName();
    myEmail = await SharedPreferenceHelper().getUserEmail();
    myPic = await SharedPreferenceHelper().getUserImage();

    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    getDatafromShared();
  }

  TextEditingController searchController = TextEditingController();
  bool search = false;

  List queryResultSet = [];
  List tempSearchStore = [];

  // Dummy current user name for chat ID logic

  /// Get unique chat room ID
  String getChatRoomIdbyUserName(String a, String b) {
    if (a.substring(0, 1).codeUnitAt(0) > b.substring(0, 1).codeUnitAt(0)) {
      return '$b\_$a';
    } else {
      return '$a\_$b';
    }
  }

  /// Firestore search logic
  void initiateSearch(String value) async {
    if (value.isEmpty) {
      setState(() {
        queryResultSet = [];
        tempSearchStore = [];
        search = false;
      });
      return;
    }

    String capitalized = value[0].toUpperCase() + value.substring(1);

    await FirebaseFirestore.instance
        .collection('users')
        .where('name', isGreaterThanOrEqualTo: capitalized)
        .where('name', isLessThan: capitalized + 'z')
        .get()
        .then((QuerySnapshot snapshot) {
      List results = [];
      for (var doc in snapshot.docs) {
        results.add(doc.data());
      }
      setState(() {
        queryResultSet = results;
        search = true;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Top Header
            SizedBox(
              height: 70,
              child: Container(
                decoration: BoxDecoration(color: Colors.white),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Text(
                        'Chats',
                        style: GoogleFonts.poppins(
                            fontSize: 24, fontWeight: FontWeight.w600),
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          'Hey ',
                          style: GoogleFonts.inter(fontSize: 14),
                        ),
                        IconButton(
                            onPressed: () {
                              // logout logic here
                            },
                            icon: Icon(Icons.logout_outlined))
                      ],
                    )
                  ],
                ),
              ),
            ),

            // Search Field
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 20),
              child: TextField(
                controller: searchController,
                onChanged: (val) => initiateSearch(val),
                decoration: InputDecoration(
                    hintText: 'Search',
                    prefixIcon: Icon(Icons.search),
                    contentPadding:
                        EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                    filled: true,
                    fillColor: Colors.grey.shade100,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none)),
              ),
            ),

            // Search Results or Default Chat List
            Expanded(
              child: search && queryResultSet.isNotEmpty
                  ? ListView.builder(
                      itemCount: queryResultSet.length,
                      itemBuilder: (context, index) {
                        var user = queryResultSet[index];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.grey.shade300,
                            child: Icon(Icons.person),
                          ),
                          title: Text(user['name']),
                          subtitle: Text(user['username']),
                          onTap: () async {
                            String chatRoomId = getChatRoomIdbyUserName(
                                myUserName!, user['username']);
                            print("Chat with: $chatRoomId");

                            Map<String, dynamic> chatInfoMap = {
                              'users': [myUserName, user['username']]
                            };

                            await DatabaseMethod()
                                .createChatRoom(chatRoomId, chatInfoMap);

                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => ChatScreen(
                                        name: user['name'],
                                        profileUrl: user['Image'],
                                        username: user['username'])));

                            // Navigate to chat screen or open chat logic
                          },
                        );
                      },
                    )
                  : Column(
                      children: [
                        // Static example chat (Ryan Sarkar)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              vertical: 16, horizontal: 20),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 30,
                                    child: Icon(Icons.person),
                                  ),
                                  SizedBox(width: 16),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Ryan Sarkar',
                                        style: GoogleFonts.poppins(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600),
                                      ),
                                      Text(
                                        'Good Morning, did you sleep well?',
                                        style: GoogleFonts.inter(fontSize: 12),
                                      )
                                    ],
                                  ),
                                ],
                              ),
                              Text(
                                'Today',
                                style: GoogleFonts.inter(fontSize: 12),
                              )
                            ],
                          ),
                        ),
                      ],
                    ),
            ),

            // Bottom Navigation
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                    onPressed: () {},
                    icon: Icon(
                      Icons.person_2_outlined,
                      size: 38,
                    )),
                Text(
                  'Chats',
                  style: GoogleFonts.poppins(
                      fontSize: 18, fontWeight: FontWeight.w500),
                ),
                IconButton(
                    onPressed: () {},
                    icon: Icon(
                      Icons.menu,
                      size: 28,
                    )),
              ],
            ),
            SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
