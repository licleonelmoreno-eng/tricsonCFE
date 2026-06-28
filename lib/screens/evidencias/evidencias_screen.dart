import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';
import '../../providers/orden_provider.dart';
import '../../providers/auth_provider.dart';

class EvidenciasScreen extends StatefulWidget {
  const EvidenciasScreen({super.key});

  @override
  State<EvidenciasScreen> createState() => _EvidenciasScreenState();
}

class _EvidenciasScreenState extends State<EvidenciasScreen> {
  final _picker = ImagePicker();
  bool _subiendo = false;
  int _subiendobIndex = -1;

  Future<void> _tomarFoto() async {
    final xfile = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 85,
      maxWidth: 1920,
    );
    if (xfile == null) return;
    await _subirFoto(File(xfile.path));
  }

  Future<void> _elegirGaleria() async {
    final xfile = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1920,
    );
    if (xfile == null) return;
    await _subirFoto(File(xfile.path));
  }

  Future<void> _subirFoto(File archivo) async {
    setState(() {
      _subiendo = true;
      _subiendobIndex = -1;
    });
    try {
      final orden = context.read<OrdenProvider>().ordenActual!;
      final usuario = context.read<AuthProvider>().usuario!;
      final uuid = const Uuid().v4();
      final ref = FirebaseStorage.instance.ref(
          'evidencias/${usuario.id}/${orden.id}/$uuid.jpg');
      await ref.putFile(archivo);
      final url = await ref.getDownloadURL();

      orden.fotosUrls = [...orden.fotosUrls, url];
      await context.read<OrdenProvider>().actualizarOrden(orden);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Error al subir foto: $e'),
              backgroundColor: Colors.red),
        );
      }
    }
    setState(() => _subiendo = false);
  }

  Future<void> _eliminarFoto(int index) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar foto'),
        content: const Text(
            'Esta foto se eliminara de TRICSON permanentemente.\n\nDeseas continuar?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('CANCELAR')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('ELIMINAR'),
          ),
        ],
      ),
    );
    if (ok != true) return;

    setState(() => _subiendobIndex = index);
    final prov = context.read<OrdenProvider>();
    final orden = prov.ordenActual!;
    final url = orden.fotosUrls[index];

    try {
      final ref = FirebaseStorage.instance.refFromURL(url);
      await ref.delete();
    } catch (_) {}

    final nuevaLista = [...orden.fotosUrls];
    nuevaLista.removeAt(index);
    orden.fotosUrls = nuevaLista;
    await prov.actualizarOrden(orden);
    setState(() => _subiendobIndex = -1);
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<OrdenProvider>();
    final orden = prov.ordenActual;

    if (orden == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final fotos = orden.fotosUrls;

    return Scaffold(
      appBar: AppBar(
        title: Text('Evidencias (${fotos.length})'),
        leading: BackButton(
            onPressed: () => context.go('/ordenes/${orden.id}')),
      ),
      body: Column(
        children: [
          // Botones de accion
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('TOMAR FOTO'),
                    onPressed: _subiendo ? null : _tomarFoto,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.photo_library),
                    label: const Text('GALERIA'),
                    onPressed: _subiendo ? null : _elegirGaleria,
                  ),
                ),
              ],
            ),
          ),

          if (_subiendo && _subiendobIndex == -1)
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(width: 12),
                  Text('Subiendo foto a TRICSON...'),
                ],
              ),
            ),

          // Galeria
          Expanded(
            child: fotos.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.photo_camera_outlined,
                            size: 72, color: Colors.grey.shade400),
                        const SizedBox(height: 16),
                        const Text('Sin evidencias fotograficas',
                            style: TextStyle(color: Colors.grey, fontSize: 16)),
                        const SizedBox(height: 8),
                        const Text('Toma fotos del medidor, instalacion y entorno',
                            style: TextStyle(color: Colors.grey, fontSize: 13),
                            textAlign: TextAlign.center),
                      ],
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                    itemCount: fotos.length,
                    itemBuilder: (_, i) => _miniatura(fotos[i], i),
                  ),
          ),

          // Contador
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              '${fotos.length} foto(s) guardada(s) en TRICSON',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniatura(String url, int index) => Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              url,
              fit: BoxFit.cover,
              loadingBuilder: (_, child, progress) => progress == null
                  ? child
                  : const Center(child: CircularProgressIndicator()),
              errorBuilder: (_, __, ___) => Container(
                color: Colors.grey.shade200,
                child: const Icon(Icons.broken_image, color: Colors.grey),
              ),
            ),
          ),
          if (_subiendobIndex == index)
            Container(
              decoration: BoxDecoration(
                color: Colors.black45,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            )
          else
            Positioned(
              top: 4,
              right: 4,
              child: GestureDetector(
                onTap: () => _eliminarFoto(index),
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  padding: const EdgeInsets.all(4),
                  child: const Icon(Icons.close, color: Colors.white, size: 16),
                ),
              ),
            ),
        ],
      );
}
