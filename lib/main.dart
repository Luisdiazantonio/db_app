import 'package:db_app/sqlite_helper.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.deepPurple)),
      home: const ProductsPage(),
    );
  }
}

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  final List<Map<String, dynamic>> _products = [];

  Map<String, dynamic>? _selectedProduct;

  // Controladores para los campos
  final TextEditingController _descCtrl = TextEditingController();
  final TextEditingController _nombreCtrl = TextEditingController();
  final TextEditingController _precioCtrl = TextEditingController();
  final TextEditingController _cantCtrl = TextEditingController();

  bool isLoadig = true;

  bool _showForm = false;

  @override
  void initState() {
    super.initState();
    _refreshProducts();
  }

  void _refreshProducts() async {
    final data = await DatabaseHelper.instance.getAll();
    setState(() {
      _products.clear();
      _products.addAll(data);
      isLoadig = false;
    });
  }

  Widget build(BuildContext contex) {
    return Scaffold(
      appBar: AppBar(title: Text("Base de productos")),
      body: Stack(
        children: [
          isLoadig
              ? Center(child: CircularProgressIndicator())
              : ListView.builder(
                  itemCount: _products.length,
                  itemBuilder: (context, index) {
                    final prod = _products[index];
                    return ListTile(
                      title: Text(prod['descipcion']),
                      subtitle: Text(
                        '${prod['Nombre corto']} \$${prod['precio']}',
                      ),
                      trailing: Row(
                        children: [
                          IconButton(
                            onPressed: () => _openForm(prod),
                            icon: Icon(Icons.edit, color: Colors.blue),
                          ),
                          IconButton(
                            onPressed: () => _deleteProduct(prod['id']),
                            icon: Icon(Icons.delete),
                          ),
                        ],
                      ),
                    );
                  },
                ),

          if (_showForm)
            Container(
              color: Colors.blueGrey,
              child: Center(
                child: Card(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _selectedProduct == null
                          ? Text('Nuevo producto')
                          : Text('Editar producto'),
                      TextField(
                        controller: _descCtrl,
                        decoration: InputDecoration(labelText: 'Description'),
                      ),
                      TextField(
                        controller: _nombreCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Nombre Corto',
                        ),
                      ),
                      TextField(
                        controller: _precioCtrl,
                        decoration: const InputDecoration(labelText: 'Precio'),
                        keyboardType: TextInputType.number,
                      ),
                      TextField(
                        controller: _cantCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Cantidad',
                        ),
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          ElevatedButton.icon(
                            onPressed: _closeForm,
                            icon: const Icon(Icons.cancel),
                            label: const Text('Cancelar'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.grey,
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: _saveProduct,
                            icon: const Icon(Icons.save),
                            label: const Text('Guardar'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Abre el formulario (overlay) para agregar o editar.
  void _openForm(Map<String, dynamic>? product) {
    if (product != null) {
      _selectedProduct = product;
      _descCtrl.text = product['descripcion'];
      _nombreCtrl.text = product['nombre_corto'];
      _precioCtrl.text = product['precio'].toString();
      _cantCtrl.text = product['cantidad'].toString();
    } else {
      _selectedProduct = null;
      _descCtrl.clear();
      _nombreCtrl.clear();
      _precioCtrl.clear();
      _cantCtrl.clear();
    }
    setState(() => _showForm = true);
  }

  /// Elimina un producto.
  void _deleteProduct(int id) async {
    await DatabaseHelper.instance.delete(id);
    _refreshProducts();
  }

  void _closeForm() {
    setState(() => _showForm = false);
  }

  void _saveProduct() async {
    final product = {
      'descripcion': _descCtrl.text,
      'nombre_corto': _nombreCtrl.text,
      'precio': double.tryParse(_precioCtrl.text) ?? 0.0,
      'cantidad': int.tryParse(_cantCtrl.text) ?? 0,
    };

    if (_selectedProduct == null) {
      await DatabaseHelper.instance.insert(product);
    } else {
      product['id'] = _selectedProduct!['id'];
      await DatabaseHelper.instance.update(product);
    }

    _closeForm();
    _refreshProducts();
  }
}
