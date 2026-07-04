import 'package:cloud_firestore/cloud_firestore.dart';
import '../../config/constants/firebase_collections.dart';
import '../../config/env.dart';
import '../../data/interfaces/user_repository.dart';
import '../../data/models/user_model.dart';

class UserRepositoryImpl implements IUserRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference get _usersRef => _firestore
      .collection(Env.collectionBase)
      .doc(Env.rootDocument)
      .collection(FirebaseCollections.users);

  @override
  Future<List<UserModel>> getAllUsers() async {
    final snapshot = await _usersRef.get();
    return snapshot.docs
        .map(
          (doc) =>
              UserModel.fromMap(doc.data() as Map<String, dynamic>, doc.id),
        )
        .toList();
  }

  @override
  Future<UserModel?> getUserById(String uid) async {
    final doc = await _usersRef.doc(uid).get();
    if (doc.exists) {
      return UserModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
    }
    return null;
  }

  @override
  Future<void> saveUser(UserModel user) async {
    // toMap(isCreate: false) will not include created_at.
    // SetOptions(merge: true) will only update the provided fields, 
    // leaving existing fields like created_at intact.
    await _usersRef.doc(user.uid).set(user.toMap(isCreate: false), SetOptions(merge: true));
  }

  @override
  Stream<List<UserModel>> streamAllUsers() {
    return _usersRef.snapshots().map((snapshot) {
      return snapshot.docs
          .map(
            (doc) =>
                UserModel.fromMap(doc.data() as Map<String, dynamic>, doc.id),
          )
          .toList();
    });
  }

  @override
  Future<void> updateUserDebt(String uid, double newDebt) async {
    await _usersRef.doc(uid).update({
      'total_debt': newDebt,
      'updated_at': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> updateUserStatus(String uid, bool isActive) async {
    await _usersRef.doc(uid).update({
      'isActive': isActive,
      'updated_at': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> updateUserProfile(String uid, String name, String phone) async {
    await _usersRef.doc(uid).update({
      'displayName': name,
      'phoneNumber': phone,
      'updated_at': FieldValue.serverTimestamp(),
    });
  }
}
