import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserService{
  final CollectionReference userCollection = FirebaseFirestore.instance.collection('users');
  

  // REPLACE saveUserData method in UserService
Future<void> saveUserData(String email, String userName) async {
  final SharedPreferences pref = await SharedPreferences.getInstance();
  try {
    QuerySnapshot snapshot = await userCollection.get();
    String userId = "usr_" + (snapshot.docs.length + 1).toString();
    
    await userCollection.doc(email).set({
      'user_id': userId,
      'user_name': userName,
      'createdAt': FieldValue.serverTimestamp(),
    });
    
    // ✅ ADD DEBUG LOGS
    print("🔥 SAVING USER DATA:");
    print("   Email: $email");
    print("   UserName: $userName");
    print("   Generated userId: $userId");
    
    await pref.setString('user_Id', userId);
    
    // ✅ VERIFY IT WAS STORED
    String? storedId = pref.getString('user_Id');
    print("✅ Stored user_Id in SharedPreferences: $storedId");
    
  } catch (e) {
    print("❌ Error in saveUserData: $e");
  }
}


  Future<bool> checkDocIdExistence(String docId) async {
    try {
      DocumentSnapshot doc = await userCollection.doc(docId).get();
      return doc.exists;
    } catch (e) {
      print(e);
      return false;
    }
  }

  Future<String> getStoredUserIdByEmail(String email) async {
      try {
      DocumentSnapshot doc = await userCollection.doc(email).get();
      if (!doc.exists) {
        throw Exception('Document does not exist for the given email.');
      }
      return doc['user_id'];
    } catch (e) {
      print(e);
      return '';
    }
  }

  // ADD this new method to UserService
Future<void> debugCurrentUserId() async {
  final SharedPreferences pref = await SharedPreferences.getInstance();
  String? currentId = pref.getString('user_Id');
  print("🔍 Current user_Id in SharedPreferences: '$currentId'");
  
  if (currentId == null || currentId == "-" || currentId.isEmpty) {
    print("❌ PROBLEM: user_Id is invalid!");
    
    // Try to get from Firebase by email if we have it
    String? email = pref.getString('user_email'); // if you store email
    if (email != null) {
      String validUserId = await getStoredUserIdByEmail(email);
      if (validUserId.isNotEmpty) {
        await pref.setString('user_Id', validUserId);
        print("✅ Fixed user_Id to: $validUserId");
      }
    }
  } else {
    print("✅ user_Id looks good!");
  }
}
}






