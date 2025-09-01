import 'package:flutter/material.dart';
import 'package:epidemiologia_app/db_helper.dart';


class FormPage extends StatefulWidget {
  @override
  _FormPageState createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  final _formKey = GlobalKey<FormState>();
  final _numeroCasaController = TextEditingController();
  final _jefeFamiliaController = TextEditingController();
  final _habitantesController = TextEditingController();
  final _depositosController = TextEditingController();
  final _casasVisitadasController = TextEditingController();
  
  String _estadoCasa = 'abierta';
  bool _isLoading = false;
  Map<String, dynamic>? _inspectorData;

  @override
  void initState() {
    super.initState();
    _loadInspectorData();
  }

  void _loadInspectorData() async {
    final inspectorData = await DBHelper.getInspectorData();
    setState(() {
      _inspectorData = inspectorData;
    });
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate() && _inspectorData != null) {
      setState(() {
        _isLoading = true;
      });
      
      try {
        Map<String, dynamic> data = {
          "numero_casa": int.parse(_numeroCasaController.text),
          "jefe_familia": _jefeFamiliaController.text,
          "numero_habitantes": int.parse(_habitantesController.text),
          "estado_casa": _estadoCasa,
          "depositos_inspeccionados": int.parse(_depositosController.text),
          "casas_visitadas": int.parse(_casasVisitadasController.text),
          "inspector_id": _inspectorData!['id'],
        };
        
        await DBHelper.registrarCasa(data);
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ Casa registrada exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
        
        // Limpiar formulario
        _formKey.currentState!.reset();
        _estadoCasa = 'abierta';
        
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Error al registrar casa: $e'),
            backgroundColor: Colors.red,
          ),
        );
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _logout() async {
    await DBHelper.logout();
    Navigator.pushReplacementNamed(context, '/');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Registro de Visita'),
        backgroundColor: Colors.blue.shade700,
        actions: [
          IconButton(
            icon: Icon(Icons.bar_chart),
            onPressed: () {
              Navigator.pushNamed(context, '/stats');
            },
          ),
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : Padding(
              padding: EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    if (_inspectorData != null)
                      Card(
                        child: Padding(
                          padding: EdgeInsets.all(12),
                          child: Row(
                            children: [
                              Icon(Icons.person, color: Colors.blue),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Inspector: ${_inspectorData!['nombre']}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blue.shade700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    SizedBox(height: 16),
                    TextFormField(
                      controller: _numeroCasaController,
                      decoration: InputDecoration(
                        labelText: 'Número de Casa',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.home),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Por favor ingrese el número de casa';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16),
                    TextFormField(
                      controller: _jefeFamiliaController,
                      decoration: InputDecoration(
                        labelText: 'Jefe de Familia',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.person),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Por favor ingrese el nombre del jefe de familia';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16),
                    TextFormField(
                      controller: _habitantesController,
                      decoration: InputDecoration(
                        labelText: 'Número de Habitantes',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.people),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Por favor ingrese el número de habitantes';
                        }
                        if (int.tryParse(value) == null || int.parse(value) <= 0) {
                          return 'Ingrese un número válido';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16),
                    TextFormField(
                      controller: _casasVisitadasController,
                      decoration: InputDecoration(
                        labelText: 'Casas Visitadas Hoy',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.assignment_turned_in),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Por favor ingrese el número de casas visitadas';
                        }
                        if (int.tryParse(value) == null || int.parse(value) < 0) {
                          return 'Ingrese un número válido';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16),
                    TextFormField(
                      controller: _depositosController,
                      decoration: InputDecoration(
                        labelText: 'Depósitos Inspeccionados',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.search),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Por favor ingrese el número de depósitos';
                        }
                        if (int.tryParse(value) == null || int.parse(value) < 0) {
                          return 'Ingrese un número válido';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 20),
                    Text(
                      'Estado de la Casa:',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue.shade700,
                      ),
                    ),
                    SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: ListTile(
                            title: Text('Abierta ✅'),
                            leading: Radio<String>(
                              value: 'abierta',
                              groupValue: _estadoCasa,
                              onChanged: (String? value) {
                                setState(() {
                                  _estadoCasa = value!;
                                });
                              },
                            ),
                          ),
                        ),
                        Expanded(
                          child: ListTile(
                            title: Text('Cerrada 🔒'),
                            leading: Radio<String>(
                              value: 'cerrada',
                              groupValue: _estadoCasa,
                              onChanged: (String? value) {
                                setState(() {
                                  _estadoCasa = value!;
                                });
                              },
                            ),
                          ),
                        ),
                        Expanded(
                          child: ListTile(
                            title: Text('Renuente ❌'),
                            leading: Radio<String>(
                              value: 'renuente',
                              groupValue: _estadoCasa,
                              onChanged: (String? value) {
                                setState(() {
                                  _estadoCasa = value!;
                                });
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 30),
                    ElevatedButton(
                      onPressed: _submitForm,
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: Colors.blue.shade700,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        '📋 Registrar Visita',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                    SizedBox(height: 20),
                    Divider(),
                    Text(
                      '💡 Recuerde:',
                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 5),
                    Text(
                      '• Verifique todos los datos antes de registrar\n'
                      '• Sea preciso en el conteo de depósitos\n'
                      '• Registre el estado real de la vivienda',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}