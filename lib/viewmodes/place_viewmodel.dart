import 'dart:io';

import 'package:app_vendedor/models/edificio.dart';
import 'package:app_vendedor/models/foto.dart';
import 'package:app_vendedor/repositories/place_repository.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';

class PlaceViewModel with ChangeNotifier {
  final PlaceRepository _placeRepository;

  bool _isLoading = false;
  String? _errorMessage;
  List<File> _selectedImages = [];
  List<Foto> _existingImages = [];
  LatLng? _selectedLocation;



  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<File> get selectedImages => _selectedImages;
  List<Foto> get existingImages => _existingImages;
  LatLng? get selectedLocation => _selectedLocation;
  bool get isEditing => _isEditing;

  bool _isEditing = false;
  int? _editingId;

  final ImagePicker _picker = ImagePicker();

  PlaceViewModel(this._placeRepository);

  void setLocation(LatLng location) {
    _selectedLocation = location;
    notifyListeners();
  }

  Future<void> pickImages() async {
    final List<XFile> images = await _picker.pickMultiImage();
    _selectedImages = images.map((xfile) => File(xfile.path)).toList();
    notifyListeners();
  }
  
  void removeImage(int index) {
    _selectedImages.removeAt(index);
    notifyListeners();
  }

  Future<bool> guardarLugar(Map<String, dynamic> lugarData) async {
    _setLoading(true);
    _errorMessage = null;

    if (_selectedLocation == null) {
      _errorMessage = 'Por favor, selecciona una ubicación en el mapa';
      _setLoading(false);
      return false;
    }
    
    if (_selectedImages.isEmpty && _existingImages.isEmpty) {
      _errorMessage = 'Por favor, el lugar debe tener al menos una foto';
      _setLoading(false);
      return false;
    }
    lugarData['latitud'] = _selectedLocation!.latitude.toString();
    lugarData['longitud'] = _selectedLocation!.longitude.toString();

    if (_isEditing && _editingId != null) {
      lugarData['id'] = _editingId;
    } else {
      lugarData.remove('id');
    }

    try {
      await _placeRepository.crearNuevoLugar(lugarData, _selectedImages);
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _setLoading(false);
      return false;
    }
  }

void loadPlaceForEdit(Edificio lugar) {
    _isEditing = true;
    _editingId = lugar.id;
    _errorMessage = null;
    _selectedImages = [];

    if (lugar.latitud != null && lugar.longitud != null) {
      try {
        double lat = double.parse(lugar.latitud.toString());
        double lng = double.parse(lugar.longitud.toString());
        _selectedLocation = LatLng(lat, lng);
      } catch (e) {
        print("Error parseando coordenadas: $e");
      }
    }
    _existingImages = List.from(lugar.fotos ?? []); 

    notifyListeners();
  }

  void removeNewImage(int index) {
      _selectedImages.removeAt(index);
      notifyListeners();
    }

  void removeExistingImage(int index) {
    _existingImages.removeAt(index);
    notifyListeners();
  }

  void clearForm() {
    _isEditing = false;
    _editingId = null;
    _selectedLocation = null;
    _selectedImages = [];
    _existingImages = [];
    _errorMessage = null;
    notifyListeners();
  }


  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
}