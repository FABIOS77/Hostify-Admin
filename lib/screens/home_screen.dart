import 'package:app_vendedor/models/edificio.dart';
import 'package:app_vendedor/repositories/auth_repository.dart';
import 'package:app_vendedor/screens/login_screen.dart';
import 'package:app_vendedor/screens/place_form_screen.dart';
import 'package:app_vendedor/screens/reservas_screen..dart';
import 'package:app_vendedor/viewmodes/auth_viewmodel.dart';
import 'package:app_vendedor/viewmodes/home_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Mis Lugares'),
        backgroundColor: Colors.black.withOpacity(0.3),
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: () {
              Provider.of<HomeViewModel>(context, listen: false).fetchMisLugares();
            },
          ),
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () {
              _confirmAndLogout(context);
            },
          )
        ],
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
          Consumer<HomeViewModel>(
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

              if (viewModel.lugares.isEmpty) {
                return Center(
                  child: Text(
                    'Aún no tienes lugares.\nPresiona (+) para agregar uno nuevo.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                );
              }

              return ListView.builder(
                padding: EdgeInsets.only(top: 8, bottom: 80),
                itemCount: viewModel.lugares.length,
                itemBuilder: (context, index) {
                  final lugar = viewModel.lugares[index];
                  return LugarListItem(lugar: lugar);
                },
              );
            },
          ),
        ],
      ),
      
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final authRepo = Provider.of<AuthRepository>(context, listen: false);
          final String? arrendatarioId = await authRepo.getUserId();

          if (arrendatarioId != null && context.mounted) {
            await Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => PlaceFormScreen(
                  arrendatarioId: arrendatarioId,
                ),
              ),
            );
            Provider.of<HomeViewModel>(context, listen: false).fetchMisLugares();
          }
        },
        backgroundColor: Theme.of(context).colorScheme.primary,
        child: Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
Future<void> _confirmAndLogout(BuildContext context) async {
    final bool? didConfirm = await showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text('Cerrar Sesión'),
          content: Text('¿Estás seguro de que quieres salir?'),
          backgroundColor: Colors.grey[900],
          actions: [
            TextButton(
              child: Text('Cancelar', style: TextStyle(color: Colors.white70)),
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
            ),
            TextButton(
              child: Text('Salir', style: TextStyle(color: Theme.of(context).colorScheme.primary)),
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
            ),
          ],
        );
      },
    );
    if (didConfirm == true && context.mounted) {
      await Provider.of<AuthViewModel>(context, listen: false).logout();
      
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (Route<dynamic> route) => false,
      );
    }
  }



class LugarListItem extends StatelessWidget {
  final Edificio lugar;
  const LugarListItem({Key? key, required this.lugar}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    String? primeraFotoUrl;
    if (lugar.fotos != null && lugar.fotos!.isNotEmpty) {
      primeraFotoUrl = lugar.fotos![0].url;
    }

    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => ReservasScreen(
              lugarId: lugar.id.toString(),
              lugarNombre: lugar.nombre ?? 'Reservas',
            ),
          ),
        );
      },
      child: Card(
        color: Colors.grey[900],
        margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.0),
        ),
        child: Stack(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (primeraFotoUrl != null)
                  Image.network(
                    primeraFotoUrl,
                    height: 110,
                    width: 120,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return _buildPlaceholder();
                    },
                  )
                else
                  _buildPlaceholder(),

                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12.0, 12.0, 40.0, 12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lugar.nombre ?? 'Sin Nombre',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 4),
                        Text(
                          lugar.ciudad ?? 'Sin Ciudad',
                          style: TextStyle(fontSize: 14, color: Colors.grey[400]),
                        ),
                        SizedBox(height: 8),
                        Text(
                          '\$${lugar.precioNoche ?? '0.00'} por noche',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            Positioned(
              top: 8,
              right: 8,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(50),
                  onTap: () async {
                    final authRepo = Provider.of<AuthRepository>(context, listen: false);
                    final String? arrendatarioId = await authRepo.getUserId();

                    if (arrendatarioId != null && context.mounted) {
                      await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => PlaceFormScreen(
                            arrendatarioId: arrendatarioId,
                            lugarParaEditar: lugar,
                          ),
                        ),
                      );
                      if (context.mounted) {
                        Provider.of<HomeViewModel>(context, listen: false).fetchMisLugares();
                      }
                    }
                  },
                  child: Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.6), // Fondo oscuro semitransparente
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white24, width: 1),
                    ),
                    child: Icon(
                      Icons.edit,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      height: 110,
      width: 120,
      color: Colors.grey[800],
      child: Center(child: Icon(Icons.house, color: Colors.grey, size: 50)),
    );
  }
}