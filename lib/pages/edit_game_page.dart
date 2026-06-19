import 'package:flutter/material.dart';
import '../db/mongo_database.dart';
import '../models/saved_game.dart';

/// Pantalla de edición: permite cambiar estado y notas de un juego guardado.
class EditGamePage extends StatefulWidget {
  final SavedGame game;
  const EditGamePage({super.key, required this.game});

  @override
  State<EditGamePage> createState() => _EditGamePageState();
}

class _EditGamePageState extends State<EditGamePage> {
  final _formKey = GlobalKey<FormState>();
  final _notesCtrl = TextEditingController();
  late String _status;
  bool _saving = false;

  static const _statuses = ['pendiente', 'jugando', 'completado'];

  @override
  void initState() {
    super.initState();
    _status = widget.game.status;
    _notesCtrl.text = widget.game.notes;
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    try {
      final updated = widget.game.copyWith(
        status: _status,
        notes: _notesCtrl.text.trim(),
      );
      await MongoDatabase.updateGame(updated);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✓ "${widget.game.title}" actualizado'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.green.shade700,
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al guardar: $e'),
          backgroundColor: Theme.of(context).colorScheme.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Editar: ${widget.game.title}')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Info de solo lectura del juego
              Card(
                child: ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Image.network(
                      widget.game.thumb,
                      width: 48,
                      height: 48,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) =>
                          const Icon(Icons.videogame_asset, size: 48),
                    ),
                  ),
                  title: Text(widget.game.title,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                      '${widget.game.storeName} · \$${widget.game.salePrice.toStringAsFixed(2)}'),
                ),
              ),
              const SizedBox(height: 20),

              // Selector de estado
              Text(
                'Estado',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              SegmentedButton<String>(
                segments: _statuses
                    .map((s) => ButtonSegment<String>(
                          value: s,
                          label: Text(s[0].toUpperCase() + s.substring(1)),
                          icon: Icon(_statusIcon(s)),
                        ))
                    .toList(),
                selected: {_status},
                onSelectionChanged: (sel) =>
                    setState(() => _status = sel.first),
              ),
              const SizedBox(height: 20),

              // Campo de notas
              Text(
                'Notas personales',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _notesCtrl,
                maxLines: 5,
                maxLength: 500,
                decoration: const InputDecoration(
                  hintText:
                      'Escribe tus impresiones, el nivel en que lo dejaste, etc...',
                  border: OutlineInputBorder(),
                ),
                // Las notas son opcionales, sin validador de requerido
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: _saving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save),
                  label: Text(_saving ? 'Guardando...' : 'Guardar cambios'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _statusIcon(String status) => switch (status) {
        'jugando' => Icons.sports_esports,
        'completado' => Icons.check_circle_outline,
        _ => Icons.pending_outlined,
      };
}
