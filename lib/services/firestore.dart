import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  // Firestore service implication
  final CollectionReference notes = FirebaseFirestore.instance.collection(
    'notes',
  );
  // Add other Firestore related methods here(add)
  Future<void> addNote(String note) {
    return notes.add({'note': note, 'timestamp': Timestamp.now()});
  }

  //read from firestore(snapshot)
  Stream<QuerySnapshot> getNotes() {
    final notesStream = notes
        .orderBy('timestamp', descending: false)
        .snapshots();
    return notesStream;
  }

  //update note(update)
  Future<void> updateNote(String id, String newNote) {
    return notes.doc(id).update({'note': newNote, 'timestamp': Timestamp.now()});
  }
  //delete note(delete)
  Future<void> deleteNote(String id) {
    return notes.doc(id).delete();
  }
}

