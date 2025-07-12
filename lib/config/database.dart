import 'package:cloud_firestore/cloud_firestore.dart';

class DatabaseMethod {
  Future addUser(Map<String, dynamic> userInfoMap, String id) async {
    return await FirebaseFirestore.instance
        .collection('users')
        .doc(id)
        .set(userInfoMap);
  }

  Future addMessage(String chatRoomId, String MessageId,
      Map<String, dynamic> messageInfo) async {
    return await FirebaseFirestore.instance
        .collection('Chatrooms')
        .doc(chatRoomId)
        .collection('chats')
        .doc(MessageId)
        .set(messageInfo);
  }

  updateLastMessageSend(
      String chatRoomId, Map<String, dynamic> lastMessageInfo) async {
    return FirebaseFirestore.instance
        .collection('Chatrooms')
        .doc(chatRoomId)
        .update(lastMessageInfo);
  }

  createChatRoom(
      String chatRoomId, Map<String, dynamic> chatRoomInfoMap) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('Chatrooms')
        .doc(chatRoomId)
        .get();
    if (snapshot.exists) {
      return true;
    } else {
      return FirebaseFirestore.instance
          .collection('Chatrooms')
          .doc(chatRoomId)
          .set(chatRoomInfoMap);
    }
  }
}
