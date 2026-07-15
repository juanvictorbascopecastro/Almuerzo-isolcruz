import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import '../../config/env.dart';
import '../../data/interfaces/auth_repository.dart';
import '../../data/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../config/constants/firebase_collections.dart';

class AuthRepositoryImpl implements IAuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // referencia a la coleccion
  CollectionReference get _usersRef => _firestore
      .collection(Env.collectionBase)
      .doc(Env.rootDocument)
      .collection(FirebaseCollections.users);

  // Stream para obtener el estado de la autenticación
  @override
  Stream<UserModel?> get authStateChanges {
    StreamSubscription<User?>? authSub;
    StreamSubscription<DocumentSnapshot>? firestoreSub;

    late StreamController<UserModel?> controller;

    controller = StreamController<UserModel?>.broadcast(
      onListen: () {
        authSub = _auth.authStateChanges().listen((User? firebaseUser) {
          firestoreSub?.cancel();
          if (firebaseUser == null) {
            controller.add(null);
          } else {
            firestoreSub = _usersRef.doc(firebaseUser.uid).snapshots().listen((snapshot) {
              if (snapshot.exists && snapshot.data() != null) {
                controller.add(UserModel.fromMap(
                  snapshot.data() as Map<String, dynamic>,
                  snapshot.id,
                ));
              } else {
                controller.add(null);
              }
            });
          }
        });
      },
      onCancel: () {
        authSub?.cancel();
        firestoreSub?.cancel();
      },
    );

    return controller.stream;
  }

  // Obtener el usuario actual
  @override
  Future<UserModel?> getCurrentUser() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    final doc = await _usersRef.doc(user.uid).get();
    if (doc.exists) {
      return UserModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
    }
    return null;
  }

  // Inicio de sesión con correo electrónico y contraseña
  @override
  Future<UserModel?> signInWithEmail(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return await _ensureUserDocument(credential.user);
  }

  // Inicio de sesión con Google
  @override
  Future<UserModel?> signInWithGoogle() async {
    final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
    if (googleUser == null) return null;

    final GoogleSignInAuthentication googleAuth =
        await googleUser.authentication;
    final OAuthCredential credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final UserCredential userCredential = await _auth.signInWithCredential(
      credential,
    );
    return await _ensureUserDocument(userCredential.user);
  }

  // Inicio de sesión con Apple
  @override
  Future<UserModel?> signInWithApple() async {
    final AuthorizationCredentialAppleID appleCredential =
        await SignInWithApple.getAppleIDCredential(
          scopes: [
            AppleIDAuthorizationScopes.email,
            AppleIDAuthorizationScopes.fullName,
          ],
        );

    final OAuthCredential credential = OAuthProvider('apple.com').credential(
      idToken: appleCredential.identityToken,
      accessToken: appleCredential.authorizationCode,
    );

    final UserCredential userCredential = await _auth.signInWithCredential(
      credential,
    );
    return await _ensureUserDocument(userCredential.user);
  }

  // Cierre de sesión
  @override
  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

  // Asegurar que el documento del usuario exista
  Future<UserModel?> _ensureUserDocument(User? firebaseUser) async {
    if (firebaseUser == null) return null;

    final doc = await _usersRef.doc(firebaseUser.uid).get();
    if (!doc.exists) {
      final newUser = UserModel(
        uid: firebaseUser.uid,
        email: firebaseUser.email ?? '',
        displayName: firebaseUser.displayName ?? 'Usuario',
        phoneNumber: firebaseUser.phoneNumber,
        photoURL: firebaseUser.photoURL,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      await _usersRef.doc(firebaseUser.uid).set(newUser.toMap(isCreate: true));
      return newUser;
    } else {
      return UserModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
    }
  }
}
