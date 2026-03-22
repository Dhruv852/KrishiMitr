import 'package:flutter/material.dart';
import 'package:krishimitr/widgets/client_card.dart';

class ClientsScreen extends StatefulWidget {
  const ClientsScreen({Key? key}) : super(key: key);

  @override
  State<ClientsScreen> createState() => _ClientsScreenState();
}

class _ClientsScreenState extends State<ClientsScreen> {
  final List<Map<String, dynamic>> _clients = [
    {
      'name': 'Rajesh Kumar',
      'location': 'Durg, Chhattisgarh',
      'cropsSold': ['Rice', 'Wheat'],
      'totalValue': '₹25,000',
      'lastTransaction': '2023-05-15',
    },
    {
      'name': 'Anita Patel',
      'location': 'Raipur, Chhattisgarh',
      'cropsSold': ['Rice', 'Potato'],
      'totalValue': '₹18,500',
      'lastTransaction': '2023-06-02',
    },
    {
      'name': 'Suresh Verma',
      'location': 'Bilaspur, Chhattisgarh',
      'cropsSold': ['Wheat'],
      'totalValue': '₹12,000',
      'lastTransaction': '2023-04-28',
    },
    {
      'name': 'Priya Singh',
      'location': 'Durg, Chhattisgarh',
      'cropsSold': ['Rice', 'Wheat', 'Potato'],
      'totalValue': '₹32,000',
      'lastTransaction': '2023-05-30',
    },
    {
      'name': 'Mohan Sharma',
      'location': 'Raipur, Chhattisgarh',
      'cropsSold': ['Potato'],
      'totalValue': '₹8,500',
      'lastTransaction': '2023-06-10',
    },
  ];

  List<Map<String, dynamic>> _filteredClients = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _filteredClients = _clients;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterClients(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredClients = _clients;
      } else {
        _filteredClients = _clients
            .where((client) =>
                client['name'].toLowerCase().contains(query.toLowerCase()) ||
                client['location'].toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Search Clients',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _filterClients('');
                        },
                      )
                    : null,
              ),
              onChanged: _filterClients,
            ),
          ),
          Expanded(
            child: _filteredClients.isEmpty
                ? const Center(
                    child: Text('No clients found'),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _filteredClients.length,
                    itemBuilder: (context, index) {
                      final client = _filteredClients[index];
                      return ClientCard(
                        name: client['name'],
                        location: client['location'],
                        cropsSold: List<String>.from(client['cropsSold']),
                        totalValue: client['totalValue'],
                        lastTransaction: client['lastTransaction'],
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Add new client functionality
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Add new client feature coming soon')),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

