import 'package:app_vendedor/models/edificio.dart'; // Importar modelo
import 'package:app_vendedor/viewmodes/place_viewmodel.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';

class PlaceFormScreen extends StatefulWidget {
  final String arrendatarioId;
  final Edificio? lugarParaEditar;

  const PlaceFormScreen({
    super.key,
    required this.arrendatarioId,
    this.lugarParaEditar,
  });

  @override
  _PlaceFormScreenState createState() => _PlaceFormScreenState();
}

class _PlaceFormScreenState extends State<PlaceFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nombreController = TextEditingController();
  final _descController = TextEditingController();
  final _personasController = TextEditingController();
  final _camasController = TextEditingController();
  final _baniosController = TextEditingController();
  final _habController = TextEditingController();
  final _parqueoController = TextEditingController();
  final _precioController = TextEditingController();
  final _limpiezaController = TextEditingController();
  final _ciudadController = TextEditingController();
  
  bool _tieneWifi = false;
  GoogleMapController? _mapController;
  
  LatLng _posicionInicial = LatLng(-17.783333, -63.183333); 
  Set<Marker> _markers = {};

  @override
  void initState() {
    super.initState();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final viewModel = Provider.of<PlaceViewModel>(context, listen: false);

      if (widget.lugarParaEditar != null) {
        final lugar = widget.lugarParaEditar!;
        
        _nombreController.text = lugar.nombre ?? '';
        _descController.text = lugar.descripcion ?? '';
        _personasController.text = lugar.cantPersonas?.toString() ?? '';
        _camasController.text = lugar.cantCamas?.toString() ?? '';
        _baniosController.text = lugar.cantBanios?.toString() ?? '';
        _habController.text = lugar.cantHabitaciones?.toString() ?? '';
        _parqueoController.text = lugar.cantVehiculosParqueo?.toString() ?? '';
        _precioController.text = lugar.precioNoche ?? '';
        _limpiezaController.text = lugar.costoLimpieza ?? '';
        _ciudadController.text = lugar.ciudad ?? '';
        _tieneWifi = (lugar.tieneWifi == 1);

        if (lugar.latitud != null && lugar.longitud != null) {
           try {
             double lat = double.parse(lugar.latitud.toString());
             double lng = double.parse(lugar.longitud.toString());
             _posicionInicial = LatLng(lat, lng);
             _markers = { 
               Marker(markerId: MarkerId('selected'), position: _posicionInicial) 
             };
           } catch(e) {
             print("Error parseando coordenadas iniciales: $e");
           }
        }
        viewModel.loadPlaceForEdit(lugar);

      } else {
        viewModel.clearForm();
      }
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final placeViewModel = Provider.of<PlaceViewModel>(context);
    final esEdicion = widget.lugarParaEditar != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(esEdicion ? 'Editar Lugar' : 'Agregar Nuevo Lugar'),
        actions: [
          if (placeViewModel.isLoading)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: CircularProgressIndicator(color: Colors.white),
            )
          else
            IconButton(
              icon: Icon(Icons.save),
              onPressed: _handleGuardar,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.all(16.0),
          children: [
            _buildTextFormField(_nombreController, 'Nombre', Icons.title),
            _buildTextFormField(_descController, 'Descripción', Icons.description),
            _buildTextFormField(_ciudadController, 'Ciudad', Icons.location_city),
            Row(
              children: [
                Expanded(child: _buildTextFormField(_precioController, 'Precio/Noche', Icons.attach_money, isNumber: true)),
                SizedBox(width: 10),
                Expanded(child: _buildTextFormField(_limpiezaController, 'Costo Limpieza', Icons.cleaning_services, isNumber: true)),
              ],
            ),
            Row(
               children: [
                 Expanded(child: _buildTextFormField(_personasController, 'Personas', Icons.people, isNumber: true)),
                 SizedBox(width: 10),
                 Expanded(child: _buildTextFormField(_camasController, 'Camas', Icons.bed, isNumber: true)),
               ],
             ),
             Row(
               children: [
                 Expanded(child: _buildTextFormField(_baniosController, 'Baños', Icons.bathtub, isNumber: true)),
                 SizedBox(width: 10),
                 Expanded(child: _buildTextFormField(_habController, 'Habitaciones', Icons.meeting_room, isNumber: true)),
               ],
             ),
            _buildTextFormField(_parqueoController, 'N° Parqueos', Icons.directions_car, isNumber: true),
            
            SwitchListTile(
              title: Text('Tiene Wi-Fi'),
              value: _tieneWifi,
              onChanged: (bool value) {
                setState(() { _tieneWifi = value; });
              },
            ),
            Divider(height: 20),

            Text('Fotos', style: Theme.of(context).textTheme.titleLarge),
            ElevatedButton.icon(
              icon: Icon(Icons.photo_library),
              label: Text('Agregar Fotos Nuevas'),
              onPressed: () => placeViewModel.pickImages(),
            ),
            _buildImagePreview(placeViewModel),
            
            Divider(height: 20),

            Text('Ubicación', style: Theme.of(context).textTheme.titleLarge),
            Text('Toca el mapa para actualizar la ubicación'),
            SizedBox(
              height: 300,
              child: GoogleMap(
                initialCameraPosition: CameraPosition(target: _posicionInicial, zoom: 14),
                onMapCreated: (controller) { 
                  _mapController = controller; 
                  if (esEdicion) {
                     _mapController?.animateCamera(CameraUpdate.newLatLng(_posicionInicial));
                  }
                },
                onTap: _onMapTapped,
                markers: _markers,
                gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
                  Factory<OneSequenceGestureRecognizer>(() => EagerGestureRecognizer()),
                },
              ),
            ),

            if (placeViewModel.errorMessage != null)
              Padding(
                padding: const EdgeInsets.only(top: 16.0),
                child: Text(
                  placeViewModel.errorMessage!,
                  style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePreview(PlaceViewModel viewModel) {
    if (viewModel.selectedImages.isEmpty && viewModel.existingImages.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Text("No hay fotos seleccionadas", style: TextStyle(color: Colors.grey)),
      );
    }
    
    return Container(
      height: 120,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          ...viewModel.existingImages.asMap().entries.map((entry) {
            int idx = entry.key;
            var foto = entry.value;
            return Padding(
              padding: const EdgeInsets.all(4.0),
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      foto.url ?? '', 
                      height: 100, width: 100, fit: BoxFit.cover,
                      errorBuilder: (c,e,s) => Container(color: Colors.grey, width: 100, height: 100, child: Icon(Icons.broken_image)),
                    ),
                  ),
                  Positioned(
                    top: 0, right: 0,
                    child: GestureDetector(
                      onTap: () => viewModel.removeExistingImage(idx),
                      child: CircleAvatar(radius: 12, backgroundColor: Colors.red, child: Icon(Icons.close, size: 14, color: Colors.white)),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),

          ...viewModel.selectedImages.asMap().entries.map((entry) {
            int idx = entry.key;
            var file = entry.value;
            return Padding(
              padding: const EdgeInsets.all(4.0),
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(file, height: 100, width: 100, fit: BoxFit.cover),
                  ),
                  Positioned(
                    bottom: 0, left: 0, right: 0,
                    child: Container(
                      color: Colors.green.withOpacity(0.8),
                      child: Text("NUEVA", textAlign: TextAlign.center, style: TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  Positioned(
                    top: 0, right: 0,
                    child: GestureDetector(
                      onTap: () => viewModel.removeNewImage(idx),
                      child: CircleAvatar(radius: 12, backgroundColor: Colors.red, child: Icon(Icons.close, size: 14, color: Colors.white)),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }
  
  TextFormField _buildTextFormField(TextEditingController controller, String label, IconData icon, {bool isNumber = false}) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      validator: (value) {
        if (value == null || value.isEmpty) return '$label es requerido';
        return null;
      },
    );
  }

  void _onMapTapped(LatLng location) {
    Provider.of<PlaceViewModel>(context, listen: false).setLocation(location);
    setState(() {
      _markers = {
        Marker(markerId: MarkerId('lugar_seleccionado'), position: location),
      };
    });
  }

  Future<void> _handleGuardar() async {
    if (!_formKey.currentState!.validate()) return;
    
    final viewModel = Provider.of<PlaceViewModel>(context, listen: false);

    final Map<String, dynamic> lugarData = {
      "nombre": _nombreController.text,
      "descripcion": _descController.text,
      "cantPersonas": int.parse(_personasController.text),
      "cantCamas": int.parse(_camasController.text),
      "cantBanios": int.parse(_baniosController.text),
      "cantHabitaciones": int.parse(_habController.text),
      "tieneWifi": _tieneWifi ? 1 : 0,
      "cantVehiculosParqueo": int.parse(_parqueoController.text),
      "precioNoche": _precioController.text,
      "costoLimpieza": _limpiezaController.text,
      "ciudad": _ciudadController.text,
      "arrendatario_id": int.parse(widget.arrendatarioId),
    };

    bool exito = await viewModel.guardarLugar(lugarData);

    if (exito && mounted) {
      final esEdicion = widget.lugarParaEditar != null;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(esEdicion ? '¡Lugar actualizado con éxito!' : '¡Lugar creado con éxito!')),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _descController.dispose();
    _personasController.dispose();
    _camasController.dispose();
    _baniosController.dispose();
    _habController.dispose();
    _parqueoController.dispose();
    _precioController.dispose();
    _limpiezaController.dispose();
    _ciudadController.dispose();
    _mapController?.dispose();
    super.dispose();
  }
}