import 'package:flutter/material.dart';
import 'package:epidemiologia_app/db_helper.dart';


class StatsPage extends StatefulWidget {
  @override
  _StatsPageState createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  Map<String, dynamic> _stats = {};
  bool _isLoading = true;
  List<dynamic> _misCasas = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final inspectorData = await DBHelper.getInspectorData();
      final estadisticas = await DBHelper.obtenerEstadisticas();
      
      if (inspectorData != null) {
        final misCasas = await DBHelper.obtenerMisCasas(inspectorData['id']);
        setState(() {
          _stats = estadisticas;
          _misCasas = misCasas;
          _isLoading = false;
        });
      } else {
        Navigator.pushReplacementNamed(context, '/');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al cargar estadísticas: $e')),
      );
      setState(() {
        _isLoading = false;
      });
    }
  }

  int _obtenerCantidadPorEstado(String estado) {
    if (_stats['por_estado'] != null) {
      for (var item in _stats['por_estado']) {
        if (item['estado_casa'] == estado) {
          return item['cantidad'];
        }
      }
    }
    return 0;
  }

  int _obtenerMisCasasPorEstado(String estado) {
    return _misCasas.where((casa) => casa['estado_casa'] == estado).length;
  }

  int _calcularTotalDepositos() {
    int total = 0;
    for (var casa in _misCasas) {
      total += (casa['depositos_inspeccionados'] as int?) ?? 0;
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Estadísticas'),
        backgroundColor: Colors.blue.shade700,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _loadData,
          ),
          IconButton(
            icon: Icon(Icons.home),
            onPressed: () {
              Navigator.pushReplacementNamed(context, '/form');
            },
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: ListView(
                padding: EdgeInsets.all(16),
                children: [
                  // Estadísticas del inspector
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '👤 Tu Desempeño',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue.shade700,
                            ),
                          ),
                          SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: _buildStatCard(
                                  'Tus Visitas',
                                  _misCasas.length.toString(),
                                  Colors.blue,
                                ),
                              ),
                              Expanded(
                                child: _buildStatCard(
                                  'Tus Depósitos',
                                  _calcularTotalDepositos().toString(),
                                  Colors.green,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 16),

                  // Estadísticas generales
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '📊 Estadísticas Generales',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue.shade700,
                            ),
                          ),
                          SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: _buildStatCard(
                                  'Total Casas',
                                  '${_stats['total_casas'] ?? 0}',
                                  Colors.purple,
                                ),
                              ),
                              Expanded(
                                child: _buildStatCard(
                                  'Total Depósitos',
                                  '${_stats['total_depositos'] ?? 0}',
                                  Colors.orange,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 16),

                  // Distribución por estado
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '🏠 Estado de Casas (Tus visitas)',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: _buildEstadoCard(
                                  'Abiertas',
                                  _obtenerMisCasasPorEstado('abierta'),
                                  Colors.green,
                                ),
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: _buildEstadoCard(
                                  'Cerradas',
                                  _obtenerMisCasasPorEstado('cerrada'),
                                  Colors.red,
                                ),
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: _buildEstadoCard(
                                  'Renuentes',
                                  _obtenerMisCasasPorEstado('renuente'),
                                  Colors.orange,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 16),

                  // Porcentajes
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '📈 Distribución General',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 10),
                          _buildPorcentajeBar(
                            'Abiertas',
                            _obtenerCantidadPorEstado('abierta'),
                            (_stats['total_casas'] ?? 1) as int,
                            Colors.green,
                          ),
                          SizedBox(height: 8),
                          _buildPorcentajeBar(
                            'Cerradas',
                            _obtenerCantidadPorEstado('cerrada'),
                            (_stats['total_casas'] ?? 1) as int,
                            Colors.red,
                          ),
                          SizedBox(height: 8),
                          _buildPorcentajeBar(
                            'Renuentes',
                            _obtenerCantidadPorEstado('renuente'),
                            (_stats['total_casas'] ?? 1) as int,
                            Colors.orange,
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Últimas visitas
                  if (_misCasas.isNotEmpty) ...[
                    SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '🕐 Tus Últimas Visitas',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 10),
                            ..._misCasas.take(5).map((casa) => ListTile(
                              leading: Icon(Icons.home, color: Colors.blue),
                              title: Text('Casa #${casa['numero_casa']} - ${casa['jefe_familia']}'),
                              subtitle: Text('${casa['estado_casa']} - ${casa['depositos_inspeccionados']} depósitos'),
                              trailing: Text(
                                _formatDate(casa['fecha_visita']),
                                style: TextStyle(fontSize: 12),
                              ),
                            )).toList(),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Card(
      color: color.withOpacity(0.1),
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: color,
                fontSize: 12,
              ),
            ),
            SizedBox(height: 5),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEstadoCard(String titulo, int cantidad, Color color) {
    return Card(
      color: color.withOpacity(0.1),
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          children: [
            Text(
              titulo,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            SizedBox(height: 5),
            Text(
              '$cantidad',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPorcentajeBar(String label, int valor, int total, Color color) {
    double porcentaje = total > 0 ? (valor / total) * 100 : 0;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('$label: $valor'),
            Text('${porcentaje.toStringAsFixed(1)}%'),
          ],
        ),
        SizedBox(height: 4),
        LinearProgressIndicator(
          value: porcentaje / 100,
          backgroundColor: color.withOpacity(0.2),
          valueColor: AlwaysStoppedAnimation<Color>(color),
          minHeight: 8,
          borderRadius: BorderRadius.circular(4),
        ),
      ],
    );
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateString;
    }
  }
}