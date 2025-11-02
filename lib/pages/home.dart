import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:note_app/services/firestore.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final TextEditingController text = TextEditingController();
  final FirestoreService firestoreService = FirestoreService();
  void openNoteBox(String? docsID) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        content: TextField(
          controller: text,
          decoration: InputDecoration(hintText: "Enter your note here"),
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              if (docsID == null) {
                firestoreService.addNote(text.text);
                Navigator.pop(context);
              } else {
                firestoreService.updateNote(docsID, text.text);
                Navigator.pop(context);
              }
            },
            child: Text("add"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[300],
      appBar: AppBar(
        title: Text("Notes"),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          openNoteBox(null);
        },
        child: Icon(Icons.add),
      ),
      body: StreamBuilder(
        stream: firestoreService.getNotes(),
        builder: (context, snapshot) {
          //get all the docs if we have data
          if (snapshot.hasData) {
            List notesList = snapshot.data!.docs;
            return ListView.builder(
              itemCount: notesList.length,
              itemBuilder: (context, index) {
                //get each individual document
                DocumentSnapshot document = notesList[index];
                //get note from each doc
                Map<String, dynamic> noteData =
                    document.data() as Map<String, dynamic>;
                String noteText = noteData['note'] ?? '';
                String id = document.id;
                return Container(
                  margin: EdgeInsets.all(10),
                  height: 100,
                  width: 350,
                  decoration: BoxDecoration(
                    color: const Color.fromARGB(255, 255, 254, 250),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: EdgeInsets.all(20),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: EdgeInsets.only(left: 10, top: 0),

                        child: Text(
                          noteText,
                          style: TextStyle(color: Colors.black, fontSize: 18),
                        ),
                      ),
                      Spacer(),

                      Row(
                        children: [
                          IconButton(
                            onPressed: () {
                              openNoteBox(id);
                            },
                            icon: Icon(Icons.edit),
                          ),
                          IconButton(
                            onPressed: () {
                              firestoreService.deleteNote(id);
                            },
                            icon: Icon(Icons.delete),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            );
          } else {
            return Center(child: Text("Loading error"));
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}
