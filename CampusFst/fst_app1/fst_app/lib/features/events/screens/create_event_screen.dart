import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/theme/app_theme.dart';
import '../services/event_service.dart';

class CreateEventScreen extends StatefulWidget {
  final String? eventId;
  const CreateEventScreen({super.key, this.eventId});

  bool get isEditing => eventId != null;

  @override
  State<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends State<CreateEventScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _desc = TextEditingController();
  final _location = TextEditingController();
  final _maxPart = TextEditingController();
  DateTime? _date;
  TimeOfDay? _time;
  bool _loading = false;
  bool _loadingEvent = false;
  Uint8List? _imageBytes;
  String? _existingImageUrl;
  final _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    if (!AuthService.instance.isAdmin) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.go('/events');
      });
      return;
    }
    if (widget.isEditing) {
      _loadEvent();
    }
  }

  Future<void> _loadEvent() async {
    setState(() => _loadingEvent = true);
    try {
      final event = await EventService.instance.getById(widget.eventId!);
      if (!mounted) return;
      _title.text = event.title;
      _desc.text = event.description;
      _location.text = event.location;
      _maxPart.text = event.maxParticipants.toString();
      _existingImageUrl = event.imageUrl;
      _date = event.date;
      _time = TimeOfDay.fromDateTime(event.date);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(EventService.messageFromError(e)),
            backgroundColor: AppColors.error,
          ),
        );
        context.go('/events');
      }
    } finally {
      if (mounted) setState(() => _loadingEvent = false);
    }
  }

  Future<void> _pickImage() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (picked != null) {
      final bytes = await picked.readAsBytes();
      setState(() {
        _imageBytes = bytes;
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _date == null) {
      if (_date == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Veuillez choisir une date')),
        );
      }
      return;
    }

    final maxPart = int.tryParse(_maxPart.text.trim());
    if (maxPart == null || maxPart < 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nombre de participants invalide')),
      );
      return;
    }

    final time = _time ?? const TimeOfDay(hour: 10, minute: 0);
    final dateTime = DateTime(
      _date!.year,
      _date!.month,
      _date!.day,
      time.hour,
      time.minute,
    );

    setState(() => _loading = true);
    try {
      if (widget.isEditing) {
        await EventService.instance.update(
          id: widget.eventId!,
          title: _title.text.trim(),
          description: _desc.text.trim(),
          date: dateTime,
          location: _location.text.trim(),
          maxParticipants: maxPart,
          imageBytes: _imageBytes,
        );
      } else {
        await EventService.instance.create(
          title: _title.text.trim(),
          description: _desc.text.trim(),
          date: dateTime,
          location: _location.text.trim(),
          maxParticipants: maxPart,
          imageBytes: _imageBytes,
        );
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.isEditing ? 'Événement modifié' : 'Événement créé'),
          ),
        );
        context.go('/events');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(EventService.messageFromError(e)),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    _location.dispose();
    _maxPart.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!AuthService.instance.isAdmin) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
appBar: AppBar(
  backgroundColor: const Color.fromRGBO(0, 150, 136, 1),
  elevation: 0,
  toolbarHeight: 70, // On donne un peu plus d'air
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.only(
      bottomRight: Radius.circular(24),
    ),
  ),
  leading: BackButton(
    color: Colors.white,
    onPressed: () {
      if (Navigator.of(context).canPop()) {
        context.pop();
      } else {
        context.go('/events');
      }
    },
  ),
  title: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        widget.isEditing ? 'Modifier l\'événement' : 'Créer un événement',
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
      const SizedBox(height: 2),
      Text(
        'Espace Planification • FSTS',
        style: TextStyle(
          fontSize: 11,
          color: Colors.white.withValues(alpha: 0.65),
          fontWeight: FontWeight.w400,
        ),
      ),
    ],
  ),
  actions: [
    Padding(
      padding: const EdgeInsets.only(right: 12),
      child: Icon(
        Icons.admin_panel_settings_rounded,
        color: Colors.white.withValues(alpha: 0.3),
        size: 32,
      ),
    ),
  ],
),
      body: _loadingEvent
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        height: 180,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey),
                        ),
                        child: _imageBytes != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.memory(
                                  _imageBytes!,
                                  fit: BoxFit.cover,
                                ),
                              )
                            : _existingImageUrl != null
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Image.network(
                                      _existingImageUrl!,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => _uploadPlaceholder(),
                                    ),
                                  )
                                : _uploadPlaceholder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _title,
                      decoration: const InputDecoration(
                        labelText: 'Titre de l\'événement',
                        prefixIcon: Icon(Icons.title),
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty ? 'Requis' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _desc,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        prefixIcon: Icon(Icons.description),
                        alignLabelWithHint: true,
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty ? 'Requis' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _location,
                      decoration: const InputDecoration(
                        labelText: 'Lieu',
                        prefixIcon: Icon(Icons.location_on),
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty ? 'Requis' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _maxPart,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Nombre max de participants',
                        prefixIcon: Icon(Icons.people),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Requis';
                        }
                        final number = int.tryParse(value.trim());
                        if (number == null || number < 1) {
                          return 'Nombre invalide';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: const BorderSide(color: Colors.grey),
                      ),
                      leading: const Icon(Icons.calendar_today,
                          color: AppColors.primary),
                      title: Text(
                        _date == null
                            ? 'Choisir une date'
                            : '${_date!.day}/${_date!.month}/${_date!.year}',
                      ),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _date ?? DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate: DateTime(2030),
                        );
                        if (picked != null) {
                          setState(() => _date = picked);
                        }
                      },
                    ),
                    const SizedBox(height: 8),
                    ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: const BorderSide(color: Colors.grey),
                      ),
                      leading: const Icon(Icons.access_time,
                          color: AppColors.primary),
                      title: Text(
                        _time == null ? 'Choisir l\'heure' : _time!.format(context),
                      ),
                      onTap: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: _time ?? const TimeOfDay(hour: 10, minute: 0),
                        );
                        if (picked != null) {
                          setState(() => _time = picked);
                        }
                      },
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor:  const Color.fromRGBO(0, 150, 136, 1),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: _loading ? null : _submit,
                        child: _loading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(widget.isEditing ? 'Enregistrer' : 'Créer l\'événement',
                                style: const TextStyle(fontSize: 16)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _uploadPlaceholder() {
    return const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.add_photo_alternate, size: 50, color: Colors.grey),
        SizedBox(height: 8),
        Text('Appuyer pour choisir une image',
            style: TextStyle(color: Colors.grey)),
      ],
    );
  }
}
