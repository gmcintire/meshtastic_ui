import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../models/waypoint.dart';

class WaypointsScreen extends StatefulWidget {
  const WaypointsScreen({super.key});

  @override
  State<WaypointsScreen> createState() => _WaypointsScreenState();
}

class _WaypointsScreenState extends State<WaypointsScreen> {
  final List<Waypoint> _waypoints = [];
  
  String _searchQuery = '';
  WaypointIcon? _filterIcon;
  
  List<Waypoint> get _filteredWaypoints {
    return _waypoints.where((waypoint) {
      final matchesSearch = waypoint.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (waypoint.description?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false);
      final matchesFilter = _filterIcon == null || waypoint.icon == _filterIcon;
      return matchesSearch && matchesFilter;
    }).toList();
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Waypoints'),
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: _exportWaypoints,
          ),
          IconButton(
            icon: const Icon(Icons.upload),
            onPressed: _importWaypoints,
          ),
        ],
      ),
      body: Column(
        children: [
          // Search and filter bar
          Card(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Search waypoints...',
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        filled: true,
                      ),
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  DropdownButton<WaypointIcon?>(
                    value: _filterIcon,
                    hint: const Text('Filter by icon'),
                    items: [
                      const DropdownMenuItem(
                        value: null,
                        child: Text('All'),
                      ),
                      ...WaypointIcon.values.map((icon) {
                        return DropdownMenuItem(
                          value: icon,
                          child: Row(
                            children: [
                              Icon(_getIconData(icon), size: 20),
                              const SizedBox(width: 8),
                              Text(icon.name),
                            ],
                          ),
                        );
                      }),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _filterIcon = value;
                      });
                    },
                  ),
                ],
              ),
            ),
          ),
          // Waypoints list
          Expanded(
            child: _filteredWaypoints.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.location_off,
                          size: 64,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No waypoints found',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Add waypoints from the map or import from a file',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _filteredWaypoints.length,
                    itemBuilder: (context, index) {
                      final waypoint = _filteredWaypoints[index];
                      return _WaypointCard(
                        waypoint: waypoint,
                        onEdit: () => _editWaypoint(waypoint),
                        onDelete: () => _deleteWaypoint(waypoint),
                        onShare: () => _shareWaypoint(waypoint),
                        onNavigate: () => _navigateToWaypoint(waypoint),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addWaypoint,
        icon: const Icon(Icons.add_location),
        label: const Text('Add Waypoint'),
      ),
    );
  }
  
  IconData _getIconData(WaypointIcon icon) {
    switch (icon) {
      case WaypointIcon.pin:
        return Icons.location_on;
      case WaypointIcon.flag:
        return Icons.flag;
      case WaypointIcon.home:
        return Icons.home;
      case WaypointIcon.work:
        return Icons.work;
      case WaypointIcon.star:
        return Icons.star;
      case WaypointIcon.heart:
        return Icons.favorite;
      case WaypointIcon.warning:
        return Icons.warning;
      case WaypointIcon.info:
        return Icons.info;
      case WaypointIcon.camping:
        return Icons.cabin;
      case WaypointIcon.parking:
        return Icons.local_parking;
      case WaypointIcon.food:
        return Icons.restaurant;
      case WaypointIcon.water:
        return Icons.water_drop;
      case WaypointIcon.shelter:
        return Icons.house;
      case WaypointIcon.medical:
        return Icons.medical_services;
      case WaypointIcon.danger:
        return Icons.dangerous;
      case WaypointIcon.summit:
        return Icons.terrain;
    }
  }
  
  void _addWaypoint() {
    _showWaypointDialog();
  }
  
  void _editWaypoint(Waypoint waypoint) {
    if (waypoint.isLocked) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This waypoint is locked and cannot be edited')),
      );
      return;
    }
    _showWaypointDialog(waypoint: waypoint);
  }
  
  void _deleteWaypoint(Waypoint waypoint) {
    if (waypoint.isLocked) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This waypoint is locked and cannot be deleted')),
      );
      return;
    }
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Waypoint'),
        content: Text('Are you sure you want to delete "${waypoint.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _waypoints.removeWhere((w) => w.id == waypoint.id);
              });
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Waypoint "${waypoint.name}" deleted')),
              );
            },
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
  
  void _shareWaypoint(Waypoint waypoint) {
    final coordinates = '${waypoint.position.latitude}, ${waypoint.position.longitude}';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Sharing: ${waypoint.name} at $coordinates')),
    );
  }
  
  void _navigateToWaypoint(Waypoint waypoint) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Navigating to ${waypoint.name}')),
    );
  }
  
  void _exportWaypoints() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Exporting waypoints to file...')),
    );
  }
  
  void _importWaypoints() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Importing waypoints from file...')),
    );
  }
  
  void _showWaypointDialog({Waypoint? waypoint}) {
    showDialog(
      context: context,
      builder: (context) => _WaypointDialog(
        waypoint: waypoint,
        onSave: (newWaypoint) {
          setState(() {
            if (waypoint != null) {
              final index = _waypoints.indexWhere((w) => w.id == waypoint.id);
              if (index != -1) {
                _waypoints[index] = newWaypoint;
              }
            } else {
              _waypoints.add(newWaypoint);
            }
          });
        },
      ),
    );
  }
}

class _WaypointCard extends StatelessWidget {
  final Waypoint waypoint;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onShare;
  final VoidCallback onNavigate;
  
  const _WaypointCard({
    required this.waypoint,
    required this.onEdit,
    required this.onDelete,
    required this.onShare,
    required this.onNavigate,
  });
  
  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: waypoint.isLocked
              ? Theme.of(context).colorScheme.error
              : Theme.of(context).colorScheme.primary,
          child: Icon(
            _getIcon(),
            color: Theme.of(context).colorScheme.onPrimary,
          ),
        ),
        title: Row(
          children: [
            Text(waypoint.name),
            if (waypoint.isLocked) ...[
              const SizedBox(width: 8),
              Icon(
                Icons.lock,
                size: 16,
                color: Theme.of(context).colorScheme.error,
              ),
            ],
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (waypoint.description != null)
              Text(waypoint.description!),
            Text(
              '${waypoint.position.latitude.toStringAsFixed(6)}, ${waypoint.position.longitude.toStringAsFixed(6)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            Text(
              'Created ${_formatDate(waypoint.createdAt)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        trailing: PopupMenuButton(
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'navigate',
              child: ListTile(
                leading: Icon(Icons.navigation),
                title: Text('Navigate'),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            const PopupMenuItem(
              value: 'share',
              child: ListTile(
                leading: Icon(Icons.share),
                title: Text('Share'),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            if (!waypoint.isLocked) ...[
              const PopupMenuItem(
                value: 'edit',
                child: ListTile(
                  leading: Icon(Icons.edit),
                  title: Text('Edit'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: ListTile(
                  leading: Icon(Icons.delete),
                  title: Text('Delete'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ],
          onSelected: (value) {
            switch (value) {
              case 'navigate':
                onNavigate();
                break;
              case 'share':
                onShare();
                break;
              case 'edit':
                onEdit();
                break;
              case 'delete':
                onDelete();
                break;
            }
          },
        ),
      ),
    );
  }
  
  IconData _getIcon() {
    switch (waypoint.icon) {
      case WaypointIcon.pin:
        return Icons.location_on;
      case WaypointIcon.flag:
        return Icons.flag;
      case WaypointIcon.home:
        return Icons.home;
      case WaypointIcon.work:
        return Icons.work;
      case WaypointIcon.star:
        return Icons.star;
      case WaypointIcon.heart:
        return Icons.favorite;
      case WaypointIcon.warning:
        return Icons.warning;
      case WaypointIcon.info:
        return Icons.info;
      case WaypointIcon.camping:
        return Icons.cabin;
      case WaypointIcon.parking:
        return Icons.local_parking;
      case WaypointIcon.food:
        return Icons.restaurant;
      case WaypointIcon.water:
        return Icons.water_drop;
      case WaypointIcon.shelter:
        return Icons.house;
      case WaypointIcon.medical:
        return Icons.medical_services;
      case WaypointIcon.danger:
        return Icons.dangerous;
      case WaypointIcon.summit:
        return Icons.terrain;
    }
  }
  
  String _formatDate(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inDays > 30) {
      return '${date.month}/${date.day}/${date.year}';
    } else if (diff.inDays > 0) {
      return '${diff.inDays} days ago';
    } else if (diff.inHours > 0) {
      return '${diff.inHours} hours ago';
    } else if (diff.inMinutes > 0) {
      return '${diff.inMinutes} minutes ago';
    } else {
      return 'Just now';
    }
  }
}

class _WaypointDialog extends StatefulWidget {
  final Waypoint? waypoint;
  final Function(Waypoint) onSave;
  
  const _WaypointDialog({
    this.waypoint,
    required this.onSave,
  });
  
  @override
  State<_WaypointDialog> createState() => _WaypointDialogState();
}

class _WaypointDialogState extends State<_WaypointDialog> {
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _latitudeController;
  late TextEditingController _longitudeController;
  late TextEditingController _notesController;
  late WaypointIcon _selectedIcon;
  
  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.waypoint?.name ?? '');
    _descriptionController = TextEditingController(text: widget.waypoint?.description ?? '');
    _latitudeController = TextEditingController(
      text: widget.waypoint?.position.latitude.toString() ?? '37.7749',
    );
    _longitudeController = TextEditingController(
      text: widget.waypoint?.position.longitude.toString() ?? '-122.4194',
    );
    _notesController = TextEditingController(text: widget.waypoint?.notes ?? '');
    _selectedIcon = widget.waypoint?.icon ?? WaypointIcon.pin;
  }
  
  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    _notesController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.waypoint == null ? 'Add Waypoint' : 'Edit Waypoint'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _latitudeController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Latitude',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextField(
                    controller: _longitudeController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Longitude',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<WaypointIcon>(
              value: _selectedIcon,
              decoration: const InputDecoration(
                labelText: 'Icon',
                border: OutlineInputBorder(),
              ),
              items: WaypointIcon.values.map((icon) {
                return DropdownMenuItem(
                  value: icon,
                  child: Text(icon.name),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedIcon = value;
                  });
                }
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
  
  void _save() {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a name')),
      );
      return;
    }
    
    final lat = double.tryParse(_latitudeController.text);
    final lng = double.tryParse(_longitudeController.text);
    
    if (lat == null || lng == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter valid coordinates')),
      );
      return;
    }
    
    final waypoint = Waypoint(
      id: widget.waypoint?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text,
      description: _descriptionController.text.isEmpty ? null : _descriptionController.text,
      position: LatLng(lat, lng),
      createdAt: widget.waypoint?.createdAt ?? DateTime.now(),
      icon: _selectedIcon,
      notes: _notesController.text.isEmpty ? null : _notesController.text,
      isLocked: widget.waypoint?.isLocked ?? false,
    );
    
    widget.onSave(waypoint);
    Navigator.of(context).pop();
  }
}