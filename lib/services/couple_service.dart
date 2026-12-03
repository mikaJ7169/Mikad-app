import 'dart:io';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../firebase_web_config.dart';

class CoupleService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static final _messaging = FirebaseMessaging.instance;

  static String? _coupleId;
  static String? _myName;
  static String? _partnerName;

  static String? get coupleId => _coupleId;
  static String? get myName => _myName;
  static String? get partnerName => _partnerName;

  static bool get isPaired => _coupleId != null;

  static DocumentReference get coupleDoc => _db.collection('couples').doc(_coupleId);

  static bool get isWeb => kIsWeb;

  static Future<void> ensureFirebaseReady() async {
    if (kIsWeb) {
      await Firebase.initializeApp(options: firebaseWebConfig);
    } else {
      await Firebase.initializeApp();
    }
  }

  static Future<void> _ensureAuth() async {
    final user = _auth.currentUser;
    if (user == null || user.isAnonymous) {
      await _auth.signInAnonymously();
    }
    await _saveLocalUid(_auth.currentUser!.uid);
  }

  static Future<void> _saveLocalUid(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('uid', uid);
  }

  static Future<String> _generateCode() async {
    const chars = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
    final snap = _db.collection('couples');
    for (var attempt = 0; attempt < 20; attempt++) {
      final code = List.generate(
        6,
        (i) => chars[DateTime.now().microsecondsSinceEpoch ~/ (i + 1) % chars.length],
      ).join();
      final doc = await snap.doc(code).get();
      if (!doc.exists) return code;
    }
    throw Exception('Impossible de générer un code, réessaie.');
  }

  static Future<String> createCouple(String myName, String partnerName) async {
    await _ensureAuth();
    final code = await _generateCode();
    await _db.collection('couples').doc(code).set({
      'ownerName': myName,
      'partnerName': partnerName,
      'createdAt': FieldValue.serverTimestamp(),
      'tokens': {},
    });
    await _storePairing(code, myName, partnerName);
    await _registerToken();
    return code;
  }

  static Future<bool> joinCouple(String code, {String? myName}) async {
    await _ensureAuth();
    final clean = code.trim().toUpperCase();
    final doc = await _db.collection('couples').doc(clean).get();
    if (!doc.exists) return false;
    final data = doc.data() as Map<String, dynamic>?;
    if (myName != null && myName.isNotEmpty) {
      await doc.reference.update({'partnerName': myName});
    }
    final me = (myName != null && myName.isNotEmpty)
        ? myName
        : (data?['partnerName'] as String? ?? 'Ma moitié');
    await _storePairing(
      clean,
      me,
      data?['ownerName'] as String? ?? 'Ma moitié',
    );
    await _registerToken();
    return true;
  }

  static Future<void> _storePairing(String code, String me, String partner) async {
    _coupleId = code;
    _myName = me;
    _partnerName = partner;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('coupleId', code);
    await prefs.setString('myName', me);
    await prefs.setString('partnerName', partner);
  }

  static Future<void> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    _coupleId = prefs.getString('coupleId');
    _myName = prefs.getString('myName');
    _partnerName = prefs.getString('partnerName');
  }

  static Future<void> _registerToken() async {
    if (_coupleId == null || kIsWeb) return;
    try {
      final token = await _messaging.getToken();
      if (token == null) return;
      final prefs = await SharedPreferences.getInstance();
      final uid = prefs.getString('uid') ?? '';
      await coupleDoc.update({'tokens.$uid': token});
    } catch (_) {
      // FCM indisponible (ex: simulateur) : l'app reste utilisable.
    }
  }

  static Future<void> unpair() async {
    final prefs = await SharedPreferences.getInstance();
    if (_coupleId != null) {
      final uid = prefs.getString('uid');
      try {
        if (uid != null) {
          await coupleDoc.update({'tokens.$uid': FieldValue.delete()});
        }
      } catch (_) {}
    }
    await prefs.remove('coupleId');
    _coupleId = null;
  }

  // ---------- Agenda ----------

  static CollectionReference get eventsRef => coupleDoc.collection('events');

  static Stream<QuerySnapshot> eventsStream() {
    _requirePairing();
    return eventsRef.orderBy('date', descending: false).snapshots();
  }

  static Future<void> addEvent(String title, DateTime date) async {
    _requirePairing();
    await eventsRef.add({
      'title': title,
      'date': Timestamp.fromDate(date),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<void> deleteEvent(String id) => eventsRef.doc(id).delete();

  // ---------- To-do ----------

  static CollectionReference get tasksRef => coupleDoc.collection('tasks');

  static Stream<QuerySnapshot> tasksStream() {
    _requirePairing();
    return tasksRef.orderBy('createdAt', descending: false).snapshots();
  }

  static Future<void> addTask(String text, {String category = 'Général'}) async {
    _requirePairing();
    await tasksRef.add({
      'text': text,
      'category': category,
      'done': false,
      'createdAt': FieldValue.serverTimestamp(),
      'doneBy': null,
    });
  }

  static Future<void> toggleTask(String id, bool done) async {
    await tasksRef.doc(id).update({
      'done': done,
      if (done) 'doneBy': _myName,
    });
  }

  static Future<void> deleteTask(String id) => tasksRef.doc(id).delete();

  // ---------- Galerie ----------

  static CollectionReference get mediaRef => coupleDoc.collection('media');

  static Stream<QuerySnapshot> mediaStream() {
    _requirePairing();
    return mediaRef.orderBy('createdAt', descending: true).snapshots();
  }

  static Future<void> uploadMediaBytes(Uint8List bytes,
      {required String name, required bool isVideo}) async {
    _requirePairing();
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    final ext = name.contains('.') ? name.split('.').last.toLowerCase() : 'jpg';
    final path = 'couples/$_coupleId/$id.$ext';
    final storageRef = FirebaseStorage.instance.ref().child(path);
    await storageRef.putData(
      bytes,
      SettableMetadata(
        contentType: isVideo ? 'video/mp4' : 'image/jpeg',
      ),
    );
    final url = await storageRef.getDownloadURL();
    await mediaRef.add({
      'url': url,
      'path': path,
      'isVideo': isVideo,
      'by': _myName ?? 'Moi',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<void> uploadMedia(File file, {bool isVideo = false}) async {
    _requirePairing();
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    final ext = file.path.split('.').last.toLowerCase();
    final path = 'couples/$_coupleId/$id.$ext';
    final storageRef = FirebaseStorage.instance.ref().child(path);
    await storageRef.putFile(
      file,
      isVideo
          ? SettableMetadata(contentType: 'video/mp4')
          : SettableMetadata(contentType: 'image/jpeg'),
    );
    final url = await storageRef.getDownloadURL();
    await mediaRef.add({
      'url': url,
      'path': path,
      'isVideo': isVideo,
      'by': _myName ?? 'Moi',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<void> deleteMedia(String id, String path) async {
    await FirebaseStorage.instance.ref().child(path).delete().catchError((_) {});
    await mediaRef.doc(id).delete();
  }

  // ---------- Penses à moi / notifications ----------

  static CollectionReference get nudgesRef => coupleDoc.collection('nudges');

  static Stream<QuerySnapshot> nudgesStream() {
    _requirePairing();
    return nudgesRef.orderBy('createdAt', descending: true).limit(50).snapshots();
  }

  static Future<void> sendNudge(String message) async {
    _requirePairing();
    await nudgesRef.add({
      'message': message,
      'from': _myName ?? 'Moi',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<void> deleteNudge(String id) => nudgesRef.doc(id).delete();

  static Future<void> updateNudge(String id, String message) =>
      nudgesRef.doc(id).update({'message': message});

  static Stream<DocumentSnapshot> coupleStream() {
    _requirePairing();
    return coupleDoc.snapshots();
  }

  static Future<void> setQuickMessages(List<String> messages) async {
    _requirePairing();
    await coupleDoc.update({'quickMessages': messages});
  }

  // ---------- Compteur de jours ----------

  static Future<void> setAnniversary(DateTime date) async {
    await coupleDoc.update({'anniversary': Timestamp.fromDate(date)});
  }

  static void _requirePairing() {
    if (_coupleId == null) {
      throw StateError('Aucun couple associé. Relance l\'app et reconnecte-toi.');
    }
  }
}
