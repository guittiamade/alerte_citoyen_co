import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class NewAlertScreen extends StatefulWidget {
  const NewAlertScreen({super.key});

  @override
  State<NewAlertScreen> createState() => _NewAlertScreenState();
}

class _NewAlertScreenState extends State<NewAlertScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _addressController = TextEditingController();
  final _typeAheadController = TextEditingController();
  
  String? _selectedAlertType;
  List<dynamic> _images = [];
  bool _isLoading = false;
  Position? _currentPosition;
  String _currentAddress = '';

  // Types d'alertes prédéfinis
  final List<Map<String, String>> _alertTypes = [
    {'id': 'pothole', 'name': 'Nid de poule'},
    {'id': 'street_light', 'name': 'Éclairage public défectueux'},
    {'id': 'garbage', 'name': 'Dépôt sauvage de déchets'},
    {'id': 'water_leak', 'name': 'Fuite d\'eau'},
    {'id': 'road_damage', 'name': 'Dégât des voies'},
    {'id': 'other', 'name': 'Autre problème'},
  ];

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    _typeAheadController.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    // Skip location on Web platform
    if (kIsWeb) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // Vérifier les permissions de localisation
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        // Le service de localisation n'est pas activé
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          // Les permissions sont refusées
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        // Les permissions sont définitivement refusées
        return;
      }

      // Obtenir la position actuelle
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // Obtenir l'adresse à partir des coordonnées
      await _getAddressFromLatLng(position);

      if (!mounted) return; // Added mounted check
      setState(() {
        _currentPosition = position;
        _addressController.text = _currentAddress;
      });
    } catch (e) {
      debugPrint('Erreur de localisation: $e');
    } finally {
      if (!mounted) return; // Added mounted check
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _getAddressFromLatLng(Position position) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        setState(() {
          _currentAddress = '${place.street}, ${place.postalCode} ${place.locality}, ${place.country}';
        });
      }
    } catch (e) {
      debugPrint('Erreur lors de la récupération de l\'adresse: $e');
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final pickedFile = await ImagePicker().pickImage(source: source);
      if (pickedFile != null) {
        // Mobile (Android/iOS): allow cropping
        if (!kIsWeb) {
          try {
            final croppedFile = await ImageCropper().cropImage(
              sourcePath: pickedFile.path,
              aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
              compressQuality: 70,
              uiSettings: [
                AndroidUiSettings(
                  toolbarTitle: 'Recadrer l\'image',
                  toolbarColor: Colors.blue,
                  toolbarWidgetColor: Colors.white,
                  initAspectRatio: CropAspectRatioPreset.original,
                  lockAspectRatio: false,
                ),
                IOSUiSettings(
                  title: 'Recadrer l\'image',
                ),
              ],
            );

            if (croppedFile != null) {
              setState(() {
                _images.add(File(croppedFile.path));
              });
            }
          } catch (e) {
            // Si le recadrage échoue, ajoute l'image d'origine
            setState(() {
              _images.add(File(pickedFile.path));
            });
          }
        } else {
          // Web: stocker le chemin/URL retourné par l'image picker
          setState(() {
            _images.add(pickedFile.path);
          });
        }
      }
    } catch (e) {
      debugPrint('Erreur lors de la sélection de l\'image: $e');
    }
  }

  void _removeImage(int index) {
    setState(() {
      _images.removeAt(index);
    });
  }

  void _submitAlert() {
    if (_formKey.currentState?.validate() ?? false) {
      if (_selectedAlertType == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Veuillez sélectionner un type d\'alerte')),
        );
        return;
      }

      setState(() {
        _isLoading = true;
      });

      // Simuler un envoi d'alerte
      Future.delayed(const Duration(seconds: 2), () {
        setState(() {
          _isLoading = false;
        });

        // Afficher un message de succès
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Alerte envoyée avec succès !'),
            backgroundColor: Colors.green,
          ),
        );

        // Revenir à l'écran précédent
        Navigator.of(context).pop(true);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      body: _isLoading && _currentPosition == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Header avec gradient
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.blue,
                        Colors.blue.withOpacity(0.8),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back, color: Colors.white),
                          onPressed: () {
                            if (Navigator.canPop(context)) {
                              Navigator.pop(context);
                            }
                          },
                          padding: EdgeInsets.zero,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Créer une alerte',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Signalez un problème dans votre communauté',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.white.withOpacity(0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                
                // Contenu scrollable
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20.0),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Type d'alerte
                          _buildSectionTitle('Type d\'alerte', required: true),
                          const SizedBox(height: 12),
                          _buildModernDropdown(
                            value: _selectedAlertType,
                            hint: 'Sélectionnez un type d\'alerte',
                            items: _alertTypes,
                            onChanged: (value) {
                              setState(() {
                                _selectedAlertType = value;
                              });
                            },
                            theme: theme,
                          ),
                          const SizedBox(height: 24),

                          // Titre
                          _buildSectionTitle('Titre', required: true),
                          const SizedBox(height: 12),
                          _buildModernTextField(
                            controller: _titleController,
                            hint: 'Donnez un titre clair et concis',
                            icon: Icons.title,
                            theme: theme,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Veuillez entrer un titre';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 24),

                          // Description
                          _buildSectionTitle('Description'),
                          const SizedBox(height: 12),
                          _buildModernTextArea(
                            controller: _descriptionController,
                            hint: 'Décrivez le problème en détail...',
                            theme: theme,
                          ),
                          const SizedBox(height: 24),

                          // Localisation
                          _buildSectionTitle('Localisation', required: true),
                          const SizedBox(height: 12),
                          _buildLocationField(theme),
                          const SizedBox(height: 24),

                          // Photos
                          _buildSectionTitle('Photos'),
                          const SizedBox(height: 12),
                          Text(
                            'Ajoutez jusqu\'à 5 photos pour illustrer le problème',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _buildImagePicker(),
                          const SizedBox(height: 80),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
      
      // Bouton de soumission en bas
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 15,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _submitAlert,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 56),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              elevation: 4,
            ),
            child: _isLoading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.send_rounded, size: 22),
                      SizedBox(width: 10),
                      Text(
                        'Publier l\'alerte',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, {bool required = false}) {
    return Text(
      required ? '$title *' : title,
      style: const TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: 16,
        color: Colors.black87,
      ),
    );
  }

  Widget _buildModernTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required ThemeData theme,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: Colors.blue),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Colors.blue.withOpacity(0.3),
            width: 1.5,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Colors.blue.withOpacity(0.2),
            width: 1.5,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Colors.blue,
            width: 2,
          ),
        ),
        filled: true,
        fillColor: Colors.grey[50],
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      validator: validator,
    );
  }

  Widget _buildModernTextArea({
    required TextEditingController controller,
    required String hint,
    required ThemeData theme,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: 4,
      decoration: InputDecoration(
        hintText: hint,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Colors.blue.withOpacity(0.3),
            width: 1.5,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Colors.blue.withOpacity(0.2),
            width: 1.5,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Colors.blue,
            width: 2,
          ),
        ),
        filled: true,
        fillColor: Colors.grey[50],
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }

  Widget _buildLocationField(ThemeData theme) {
    return Column(
      children: [
        TextFormField(
          controller: _addressController,
          readOnly: true,
          decoration: InputDecoration(
            hintText: 'Chargement de votre position...',
            prefixIcon: Icon(Icons.location_on_rounded, color: Colors.blue),
            suffixIcon: IconButton(
              icon: Icon(Icons.gps_fixed, color: Colors.blue),
              onPressed: _getCurrentLocation,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: Colors.blue.withOpacity(0.3),
                width: 1.5,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: Colors.blue.withOpacity(0.2),
                width: 1.5,
              ),
            ),
            filled: true,
            fillColor: Colors.grey[50],
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Impossible de déterminer votre position';
            }
            return null;
          },
        ),
        if (_currentPosition != null) ...[
          const SizedBox(height: 16),
          Container(
            height: 180,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.blue.withOpacity(0.3),
                width: 1.5,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.map_outlined,
                      size: 40,
                      color: Colors.blue.withOpacity(0.5),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Carte (Google Maps à intégrer)',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildImagePicker() {
    return SizedBox(
      height: 110,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          // Bouton pour ajouter des photos
          GestureDetector(
            onTap: () => _showImageSourceDialog(),
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.blue.withOpacity(0.3),
                  width: 2,
                  strokeAlign: BorderSide.strokeAlignCenter,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_photo_alternate_outlined,
                    size: 32,
                    color: Colors.blue,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Ajouter',
                    style: TextStyle(
                      color: Colors.blue,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Aperçu des images
          ...List.generate(_images.length, (index) {
            return Padding(
              padding: const EdgeInsets.only(left: 12),
              child: Stack(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      image: DecorationImage(
                        image: _images[index] is File
                            ? FileImage(_images[index] as File)
                            : NetworkImage(_images[index].toString()) as ImageProvider,
                        fit: BoxFit.cover,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    right: -8,
                    top: -8,
                    child: GestureDetector(
                      onTap: () => _removeImage(index),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.red.shade400,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.close,
                          size: 16,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildModernDropdown({
    required String? value,
    required String hint,
    required List<Map<String, String>> items,
    required Function(String?) onChanged,
    required ThemeData theme,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      hint: Text(hint),
      decoration: InputDecoration(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Colors.blue.withOpacity(0.3),
            width: 1.5,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Colors.blue.withOpacity(0.2),
            width: 1.5,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Colors.blue,
            width: 2,
          ),
        ),
        filled: true,
        fillColor: Colors.grey[50],
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        prefixIcon: Icon(Icons.category_outlined, color: Colors.blue),
      ),
      items: items.map((type) {
        return DropdownMenuItem<String>(
          value: type['id'],
          child: Text(type['name']!),
        );
      }).toList(),
      onChanged: onChanged,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Veuillez sélectionner un type d\'alerte';
        }
        return null;
      },
    );
  }

  void _showImageSourceDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ajouter une photo'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Prendre une photo'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choisir depuis la galerie'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }
}
