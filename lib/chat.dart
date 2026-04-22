import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ChatPage extends StatelessWidget {
  final _user = FirebaseAuth.instance.currentUser;
  final _db = FirebaseFirestore.instance;

  final txtMessage = TextEditingController();

  Future<void> sendMessage() async {
    final doc = {
      "message": txtMessage.text,
      "timestamp": FieldValue.serverTimestamp(),
      "uid": _user!.uid,
      "username": _user!.displayName,
    };

    await _db.collection("chat").add(doc);

    txtMessage.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Chat"),
        actions: [
          IconButton(
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              Navigator.pushReplacementNamed(context, "/login");
            },
            icon: Icon(Icons.logout_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _db.collection('chat').orderBy("timestamp").snapshots(),
              builder: (_, snapshot) {
                if (!snapshot.hasData) {
                  return Text("Loading");
                }

                final docs = snapshot.data!.docs;

                return ListView(
                  children: [
                    for (var doc in docs)
                      Dismissible(
                        key: Key(doc.id),
                        confirmDismiss: (_) async => _user!.uid == doc['uid'],
                        onDismissed: (_) => doc.reference.delete(),
                        background: Container(color: Colors.red),
                        child: ListTile(
                          leading: CircleAvatar(),
                          title: Text(doc['message']),
                          subtitle: Text(doc['username']),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(color: Colors.white),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: TextField(
                      controller: txtMessage,
                      decoration: InputDecoration(
                        hintText: "Digite uma mensagem...",
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.send, color: Colors.blue),
                  onPressed: sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
