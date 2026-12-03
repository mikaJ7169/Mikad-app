import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../services/couple_service.dart';
import 'dart:io';

class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key});

  Future<void> _pickAndUpload(BuildContext context, {required bool isVideo}) async {
    try {
      final file = await FilePicker.pickFile(
        type: isVideo ? FileType.video : FileType.image,
      );
      if (file == null) return;
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('⏳ Envoi en cours…')),
        );
      }
      final localPath = file.path;
      if (localPath == null) {
        final bytes = await file.readAsBytes();
        await CoupleService.uploadMediaBytes(
          bytes,
          name: file.name,
          isVideo: isVideo,
        );
      } else {
        await CoupleService.uploadMedia(File(localPath), isVideo: isVideo);
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Ajouté à votre galerie !')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur : $e')),
        );
      }
    }
  }

  Future<void> _download(BuildContext context, String url, String name) async {
    try {
      final res = await http.get(Uri.parse(url));
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/$name');
      await file.writeAsBytes(res.bodyBytes);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('💾 Enregistré : ${file.path}')),
        );
        Share.shareXFiles([XFile(file.path)], text: 'Mikadé');
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur de téléchargement : $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: StreamBuilder<QuerySnapshot>(
        stream: CoupleService.mediaStream(),
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(child: Text('Erreur : ${snap.error}'));
          }
          final docs = snap.data?.docs ?? [];
          if (docs.isEmpty) {
            return const Center(
              child: Text(
                'Votre galerie est vide.\nAjoutez vos premiers souvenirs 📸',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF9CC5B0), fontSize: 16),
              ),
            );
          }
          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final data = docs[i].data() as Map<String, dynamic>;
              final isVideo = data['isVideo'] as bool? ?? false;
              final url = data['url'] as String? ?? '';
              return GestureDetector(
                onTap: () => _openViewer(context, docs[i]),
                onLongPress: () => _confirmDelete(context, docs[i]),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      isVideo
                          ? Container(
                              color: const Color(0xFF2D6A4F),
                              child: const Icon(
                                Icons.play_circle_fill,
                                size: 40,
                                color: Colors.white,
                              ),
                            )
                          : Image.network(
                              url,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                color: const Color(0xFF2D6A4F),
                                child: const Icon(Icons.image, color: Colors.white54),
                              ),
                            ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: 'video',
            backgroundColor: const Color(0xFF2D6A4F),
            onPressed: () => _pickAndUpload(context, isVideo: true),
            child: const Icon(Icons.videocam),
          ),
          const SizedBox(height: 12),
          FloatingActionButton(
            heroTag: 'photo',
            onPressed: () => _pickAndUpload(context, isVideo: false),
            child: const Icon(Icons.add_a_photo_outlined),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, QueryDocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer ce souvenir ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await CoupleService.deleteMedia(
                doc.id,
                data['path'] as String? ?? '',
              );
            },
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }

  void _openViewer(BuildContext context, QueryDocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final url = data['url'] as String? ?? '';
    final isVideo = data['isVideo'] as bool? ?? false;
    final by = data['by'] as String? ?? '';
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _MediaViewer(
          url: url,
          isVideo: isVideo,
          by: by,
          onDownload: () => _download(
            context,
            url,
            'mikade_${doc.id}.${isVideo ? 'mp4' : 'jpg'}',
          ),
        ),
      ),
    );
  }
}

class _MediaViewer extends StatelessWidget {
  final String url;
  final bool isVideo;
  final String by;
  final VoidCallback onDownload;

  const _MediaViewer({
    required this.url,
    required this.isVideo,
    required this.by,
    required this.onDownload,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Par $by'),
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: onDownload,
          ),
        ],
      ),
      body: Center(
        child: isVideo
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.videocam, size: 80, color: Color(0xFFFDE68A)),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.download),
                    label: const Text('Télécharger la vidéo'),
                    onPressed: onDownload,
                  ),
                ],
              )
            : InteractiveViewer(
                child: Image.network(url, fit: BoxFit.contain),
              ),
      ),
    );
  }
}
