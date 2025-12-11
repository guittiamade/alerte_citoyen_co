import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'alert_details_screen.dart';
import '../../theme/app_theme.dart';

class AlertHistoryScreen extends StatefulWidget {
  const AlertHistoryScreen({super.key});

  @override
  State<AlertHistoryScreen> createState() => _AlertHistoryScreenState();
}

class _AlertHistoryScreenState extends State<AlertHistoryScreen> {
  String? _selectedStatus;
  String? _selectedCategory;
  
  final List<String> _statuses = ['Tous', 'En cours', 'Résolu', 'En attente'];
  final List<String> _categories = ['Tous', 'Voirie', 'Éclairage', 'Propreté'];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Données factices pour la démo
    final List<Map<String, dynamic>> alerts = [
      {
        'id': '1',
        'title': 'Nid de poule Rue des Artisans',
        'date': '2024-03-12',
        'status': 'En cours',
        'statusIcon': Icons.construction,
        'statusColor': AppTheme.primaryColor,
        'image': 'assets/images/placeholder_alert_1.jpg',
        'address': 'Rue des Artisans, Sidi Bennour',
        'description': 'Gros nid de poule dangereux pour la circulation, situé à hauteur du numéro 45.',
        'category': 'Voirie',
        'categoryIcon': Icons.traffic,
        'latitude': 32.6509,
        'longitude': -8.4324,
        'images': [
          'assets/images/placeholder_alert_1.jpg',
          'assets/images/placeholder_alert_2.jpg',
        ],
      },
      {
        'id': '2',
        'title': 'Éclairage public défectueux',
        'date': '2024-03-10',
        'status': 'Résolu',
        'statusIcon': Icons.check_circle_outline,
        'statusColor': AppTheme.successColor,
        'image': 'assets/images/placeholder_alert_2.jpg',
        'address': 'Avenue Hassan II, Sidi Bennour',
        'description': 'L\'éclairage public ne fonctionne plus depuis plusieurs jours, ce qui rend la zone dangereuse la nuit.',
        'category': 'Éclairage',
        'categoryIcon': Icons.lightbulb_outline,
        'latitude': 32.6515,
        'longitude': -8.4312,
        'images': [
          'assets/images/placeholder_alert_2.jpg',
        ],
      },
      {
        'id': '3',
        'title': 'Dépôt sauvage de déchets',
        'date': '2024-03-08',
        'status': 'En attente',
        'statusIcon': Icons.schedule,
        'statusColor': const Color(0xFFFFA000), // Orange
        'image': 'assets/images/placeholder_alert_3.jpg',
        'address': 'Rue Ibn Khaldoun, Sidi Bennour',
        'description': 'Dépôt sauvage de déchets ménagers et encombrants qui s\'accumulent depuis plusieurs jours.',
        'category': 'Propreté',
        'categoryIcon': Icons.delete_outline,
        'latitude': 32.6521,
        'longitude': -8.4298,
        'images': [
          'assets/images/placeholder_alert_3.jpg',
        ],
      },
    ];

    // Filter alerts based on selected status and category
    final filteredAlerts = alerts.where((alert) {
      final statusMatch = _selectedStatus == null || 
        _selectedStatus == 'Tous' || 
        alert['status'] == _selectedStatus;
      final categoryMatch = _selectedCategory == null || 
        _selectedCategory == 'Tous' || 
        alert['category'] == _selectedCategory;
      return statusMatch && categoryMatch;
    }).toList();

    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      body: Column(
        children: [
          // En-tête avec filtres
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${filteredAlerts.length} alerte${filteredAlerts.length > 1 ? 's' : ''}',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.7),
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(
                    Icons.filter_list_rounded,
                    color: (_selectedStatus != null && _selectedStatus != 'Tous') || 
                           (_selectedCategory != null && _selectedCategory != 'Tous')
                        ? Colors.blue
                        : null,
                  ),
                  onPressed: () => _showFilterDialog(),
                  tooltip: 'Filtrer',
                ),
              ],
            ),
          ),
          
          // Filter chips display
          if (_selectedStatus != null && _selectedStatus != 'Tous' || 
              _selectedCategory != null && _selectedCategory != 'Tous')
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  if (_selectedStatus != null && _selectedStatus != 'Tous')
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Chip(
                        label: Text(_selectedStatus!),
                        onDeleted: () => setState(() => _selectedStatus = 'Tous'),
                        backgroundColor: Colors.blue.withOpacity(0.1),
                        labelStyle: const TextStyle(color: Colors.blue),
                      ),
                    ),
                  if (_selectedCategory != null && _selectedCategory != 'Tous')
                    Chip(
                      label: Text(_selectedCategory!),
                      onDeleted: () => setState(() => _selectedCategory = 'Tous'),
                      backgroundColor: Colors.blue.withOpacity(0.1),
                      labelStyle: const TextStyle(color: Colors.blue),
                    ),
                ],
              ),
            ),
          
          // Liste des alertes
          Expanded(
            child: filteredAlerts.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.inbox_outlined,
                          size: 64,
                          color: Colors.grey.shade300,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Aucune alerte trouvée',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16.0),
                    physics: const BouncingScrollPhysics(),
                    itemCount: filteredAlerts.length,
                    itemBuilder: (context, index) {
                      final alert = filteredAlerts[index];
                      final date = DateFormat('dd MMM yyyy', 'fr_FR').format(DateTime.parse(alert['date']));
                      
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.06),
                                blurRadius: 10,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => AlertDetailsScreen(alert: alert),
                                  ),
                                );
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Row(
                                  children: [
                                    // Icône colorée à gauche
                                    Container(
                                      width: 56,
                                      height: 56,
                                      decoration: BoxDecoration(
                                        color: (alert['statusColor'] as Color).withOpacity(0.15),
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Center(
                                        child: Icon(
                                          alert['categoryIcon'] as IconData,
                                          color: alert['statusColor'] as Color,
                                          size: 28,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    // Contenu principal
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            alert['title'] as String,
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.black87,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 6),
                                          Row(
                                            children: [
                                              Icon(
                                                Icons.location_on_outlined,
                                                size: 13,
                                                color: Colors.grey[500],
                                              ),
                                              const SizedBox(width: 4),
                                              Expanded(
                                                child: Text(
                                                  alert['address'] as String,
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.grey[600],
                                                  ),
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          Row(
                                            children: [
                                              Container(
                                                padding: const EdgeInsets.symmetric(
                                                  horizontal: 10,
                                                  vertical: 4,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: (alert['statusColor'] as Color).withOpacity(0.15),
                                                  borderRadius: BorderRadius.circular(8),
                                                ),
                                                child: Text(
                                                  alert['status'] as String,
                                                  style: TextStyle(
                                                    color: alert['statusColor'] as Color,
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Container(
                                                padding: const EdgeInsets.symmetric(
                                                  horizontal: 10,
                                                  vertical: 4,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: Colors.blue.withOpacity(0.15),
                                                  borderRadius: BorderRadius.circular(8),
                                                ),
                                                child: Text(
                                                  alert['category'] as String,
                                                  style: const TextStyle(
                                                    color: Colors.blue,
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                              const Spacer(),
                                              Text(
                                                date,
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  color: Colors.grey[500],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Icon(
                                      Icons.chevron_right,
                                      color: Colors.grey[400],
                                      size: 24,
                                    ),
                                  ],
                                ),
                              ),
                            ),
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

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Filtrer les alertes'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Statut',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Colors.blue,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: _statuses.map((status) {
                  return FilterChip(
                    label: Text(status),
                    selected: _selectedStatus == status,
                    onSelected: (selected) {
                      setState(() {
                        _selectedStatus = selected ? status : 'Tous';
                      });
                      Navigator.pop(context);
                    },
                    selectedColor: Colors.blue.withOpacity(0.3),
                    labelStyle: TextStyle(
                      color: _selectedStatus == status ? Colors.blue : Colors.grey,
                      fontWeight: _selectedStatus == status ? FontWeight.bold : FontWeight.normal,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              Text(
                'Catégorie',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Colors.blue,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: _categories.map((category) {
                  return FilterChip(
                    label: Text(category),
                    selected: _selectedCategory == category,
                    onSelected: (selected) {
                      setState(() {
                        _selectedCategory = selected ? category : 'Tous';
                      });
                      Navigator.pop(context);
                    },
                    selectedColor: Colors.blue.withOpacity(0.3),
                    labelStyle: TextStyle(
                      color: _selectedCategory == category ? Colors.blue : Colors.grey,
                      fontWeight: _selectedCategory == category ? FontWeight.bold : FontWeight.normal,
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                setState(() {
                  _selectedStatus = 'Tous';
                  _selectedCategory = 'Tous';
                });
                Navigator.pop(context);
              },
              child: const Text('Réinitialiser', style: TextStyle(color: Colors.red)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Fermer', style: TextStyle(color: Colors.blue)),
            ),
          ],
        );
      },
    );
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return DateFormat('dd MMMM yyyy', 'fr_FR').format(date);
    } catch (e) {
      return dateString;
    }
  }
}
