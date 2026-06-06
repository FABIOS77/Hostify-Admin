import 'package:app_vendedor/models/reserva.dart';
import 'package:app_vendedor/repositories/reserva_repository.dart';
import 'package:app_vendedor/viewmodes/reservas_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ReservasScreen extends StatelessWidget {
  final String lugarId;
  final String lugarNombre;

  const ReservasScreen({
    Key? key, 
    required this.lugarId, 
    required this.lugarNombre
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ReservasViewModel(
        context.read<ReservaRepository>(),
      )..fetchReservas(lugarId),
      child: Scaffold(
        appBar: AppBar(
          title: Text('Reservas de "$lugarNombre"'),
          backgroundColor: Colors.black.withOpacity(0.3),
          elevation: 0,
        ),
        backgroundColor: Colors.transparent,
        body: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/images/home_bg.png'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
              ),
            ),
            Consumer<ReservasViewModel>(
              builder: (context, viewModel, child) {
                if (viewModel.isLoading) {
                  return Center(child: CircularProgressIndicator());
                }

                if (viewModel.errorMessage != null) {
                  return Center(
                    child: Text(
                      'Error: ${viewModel.errorMessage}',
                      style: TextStyle(color: Colors.red),
                      textAlign: TextAlign.center,
                    ),
                  );
                }

                if (viewModel.reservas.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.night_shelter, color: Colors.white70, size: 80),
                        SizedBox(height: 16),
                        Text(
                          'Aún no hay reservas',
                          style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'Cuando lleguen, aparecerán aquí.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white70, fontSize: 16),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: EdgeInsets.only(top: 8, bottom: 80),
                  itemCount: viewModel.reservas.length,
                  itemBuilder: (context, index) {
                    final reserva = viewModel.reservas[index];
                    return ReservaListItem(reserva: reserva);
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}


class ReservaListItem extends StatelessWidget {
  final Reserva reserva;
  const ReservaListItem({Key? key, required this.reserva}) : super(key: key);
  
String _getCantidadNoches() {
    if (reserva.fechaLlegada == null || reserva.fechaSalida == null) {
      return '0';
    }
    try {
      final fechaInicio = DateTime.parse(reserva.fechaLlegada.toString());
      final fechaFin = DateTime.parse(reserva.fechaSalida.toString());
      final diferencia = fechaFin.difference(fechaInicio).inDays;

      return diferencia.toString();
    } catch (e) {
      return '-';
    }
  }
  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.grey[900],
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              reserva.cliente?.nombreCompleto ?? 'Cliente no registrado',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 4),
            Text(
              reserva.cliente?.email ?? 'Sin email',
              style: TextStyle(fontSize: 14, color: Colors.grey[400]),
            ),
            Divider(color: Colors.grey[700], height: 24),
            
            _buildInfoRow(
              Icons.date_range_outlined, 
              'Llegada: ${reserva.fechaLlegada ?? 'N/A'}'
            ),
            SizedBox(height: 8),
            _buildInfoRow(
              Icons.date_range, 
              'Salida: ${reserva.fechaSalida ?? 'N/A'}'
            ),
            SizedBox(height: 8),
            _buildInfoRow(
              Icons.nights_stay_outlined,
            'Cantidad noches: ${_getCantidadNoches()}'),

              SizedBox(height: 12),
            
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                'Total: \$${reserva.montoTotal?.toStringAsFixed(2) ?? '0.00'}',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: Colors.grey[400], size: 18),
        SizedBox(width: 8),
        Text(text, style: TextStyle(color: Colors.white70, fontSize: 15)),
      ],
    );
  }
}