import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

/* =======================
   MODEL PRODUIT
======================= */
class Product {
  String name;
  double price;
  bool bought;
  String category;

  Product({
    required this.name,
    required this.price,
    required this.category,
    this.bought = false,
  });

  Map<String, dynamic> toMap() => {
    'name': name,
    'price': price,
    'bought': bought,
    'category': category,
  };

  factory Product.fromMap(Map<String, dynamic> map) => Product(
    name: map['name'] ?? '',
    price: (map['price'] ?? 0).toDouble(),
    bought: map['bought'] ?? false,
    category: map['category'] ?? 'Autre',
  );
}

/* =======================
   APP ROOT
======================= */
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Shopping List',
      theme: ThemeData(
        primarySwatch: Colors.green,
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

/* =======================
   HOME PAGE
======================= */
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Product> products = [];
  String filter = "all";

/* =======================
   INIT
======================= */
  @override
  void initState() {
    super.initState();
    loadData();
  }

/* =======================
   AJOUT PRODUIT
======================= */
  void addProduct(String name, double price) {
    setState(() {
      products.add(Product(
        name: name,
        price: price,
        category: "Autre",
      ));
    });
    saveData();
  }

/* =======================
   TOGGLE ACHAT
======================= */
  void toggleBought(int index) {
    setState(() {
      products[index].bought = !products[index].bought;
    });
    saveData();
  }

/* =======================
   SUPPRESSION
======================= */
  void deleteProduct(int index) {
    setState(() {
      products.removeAt(index);
    });
    saveData();
  }

/* =======================
   TOTAL ACHETE
======================= */
  double get total =>
      products.where((p) => p.bought).fold(0, (s, p) => s + p.price);

/* =======================
   FILTRAGE
======================= */
  List<Product> get filteredProducts {
    return products.where((p) {
      if (filter == "bought") return p.bought;
      if (filter == "not_bought") return !p.bought;
      return true;
    }).toList();
  }

/* =======================
   SAUVEGARDE
======================= */
  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> data =
    products.map((p) => jsonEncode(p.toMap())).toList();
    await prefs.setStringList('products', data);
  }

/* =======================
   CHARGEMENT
======================= */
  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();
    List<String>? data = prefs.getStringList('products');

    if (data != null) {
      setState(() {
        products =
            data.map((e) => Product.fromMap(jsonDecode(e))).toList();
      });
    }
  }

/* =======================
   DIALOG AJOUT
======================= */
  void showAddDialog() {
    String name = '';
    String price = '';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Ajouter produit"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: const InputDecoration(labelText: "Nom"),
              onChanged: (v) => name = v,
            ),
            TextField(
              decoration: const InputDecoration(labelText: "Prix"),
              keyboardType: TextInputType.number,
              onChanged: (v) => price = v,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Annuler"),
          ),
          TextButton(
            onPressed: () {
              final doublePrice = double.tryParse(price);
              if (name.isNotEmpty && doublePrice != null) {
                addProduct(name, doublePrice);
                Navigator.pop(context);
              }
            },
            child: const Text("Ajouter"),
          )
        ],
      ),
    );
  }

/* =======================
   UI
======================= */
  @override
  Widget build(BuildContext context) {
    final currentFiltered = filteredProducts;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("Liste de courses"),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.green,
        onPressed: showAddDialog,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),

          Text(
            "Total acheté: ${total.toStringAsFixed(2)} FCFA",
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 10),

          /* ================= FILTER BUTTONS ================= */
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _FilterButton(
                label: "Tous",
                isActive: filter == "all",
                onPressed: () => setState(() => filter = "all"),
              ),
              _FilterButton(
                label: "Achetés",
                isActive: filter == "bought",
                onPressed: () => setState(() => filter = "bought"),
              ),
              _FilterButton(
                label: "Restants",
                isActive: filter == "not_bought",
                onPressed: () => setState(() => filter = "not_bought"),
              ),
            ],
          ),

          const SizedBox(height: 10),

          /* ================= LIST ================= */
          Expanded(
            child: ListView.builder(
              itemCount: currentFiltered.length,
              itemBuilder: (context, index) {
                final p = currentFiltered[index];

                return Card(
                  margin:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  child: ListTile(
                    title: Text(p.name),
                    subtitle: Text(
                        "${p.price.toStringAsFixed(2)} FCFA • ${p.category}"),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Checkbox(
                          value: p.bought,
                          onChanged: (_) {
                            int realIndex =
                            products.indexOf(p);
                            if (realIndex != -1) {
                              toggleBought(realIndex);
                            }
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () {
                            int realIndex =
                            products.indexOf(p);
                            if (realIndex != -1) {
                              deleteProduct(realIndex);
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterButton extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onPressed;

  const _FilterButton({
    required this.label,
    required this.isActive,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: isActive ? Colors.green : Colors.grey[300],
        foregroundColor: isActive ? Colors.white : Colors.black,
      ),
      onPressed: onPressed,
      child: Text(label),
    );
  }
}
