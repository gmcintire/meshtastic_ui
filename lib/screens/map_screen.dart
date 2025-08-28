import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../providers/node_provider.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Node Map'),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: _centerOnNodes,
          ),
          IconButton(
            icon: const Icon(Icons.layers),
            onPressed: () {},
          ),
        ],
      ),
      body: Consumer<NodeProvider>(
        builder: (context, nodeProvider, child) {
          final nodesWithPosition = nodeProvider.nodes
              .where((node) => node.hasPosition)
              .toList();
              
          if (nodesWithPosition.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.map_outlined,
                    size: 64,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No node positions available',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Node locations will appear here when available',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            );
          }
          
          return Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: _calculateCenter(nodesWithPosition),
                  initialZoom: 13,
                  minZoom: 3,
                  maxZoom: 18,
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.meshtastic.ui',
                  ),
                  MarkerLayer(
                    markers: nodesWithPosition.map((node) {
                      return Marker(
                        point: LatLng(node.latitude!, node.longitude!),
                        width: 40,
                        height: 40,
                        child: GestureDetector(
                          onTap: () => _showNodeInfo(context, node),
                          child: Container(
                            decoration: BoxDecoration(
                              color: _getNodeColor(node),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.3),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Text(
                                node.name?.substring(0, 1).toUpperCase() ?? '?',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  if (nodesWithPosition.length > 1)
                    PolylineLayer(
                      polylines: [
                        Polyline(
                          points: nodesWithPosition
                              .map((node) => LatLng(node.latitude!, node.longitude!))
                              .toList(),
                          color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                          strokeWidth: 2,
                          isDotted: true,
                        ),
                      ],
                    ),
                ],
              ),
              Positioned(
                top: 16,
                right: 16,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Nodes: ${nodesWithPosition.length}',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 8),
                        ...nodesWithPosition.take(5).map((node) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    color: _getNodeColor(node),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  node.name ?? 'Node ${node.nodeId}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          );
                        }),
                        if (nodesWithPosition.length > 5)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              '... and ${nodesWithPosition.length - 5} more',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
  
  LatLng _calculateCenter(List nodes) {
    if (nodes.isEmpty) {
      return const LatLng(37.7749, -122.4194);
    }
    
    double sumLat = 0;
    double sumLng = 0;
    
    for (final node in nodes) {
      sumLat += node.latitude!;
      sumLng += node.longitude!;
    }
    
    return LatLng(sumLat / nodes.length, sumLng / nodes.length);
  }
  
  Color _getNodeColor(node) {
    final isOnline = DateTime.now().difference(node.lastHeard).inMinutes < 15;
    if (isOnline) {
      return Colors.green;
    } else {
      return Colors.grey;
    }
  }
  
  void _centerOnNodes() {
    final nodes = context.read<NodeProvider>().nodes
        .where((node) => node.hasPosition)
        .toList();
        
    if (nodes.isNotEmpty) {
      final center = _calculateCenter(nodes);
      _mapController.move(center, 13);
    }
  }
  
  void _showNodeInfo(BuildContext context, node) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(node.name ?? 'Node ${node.nodeId}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ID: ${node.nodeId}'),
            Text('Lat: ${node.latitude!.toStringAsFixed(6)}'),
            Text('Lng: ${node.longitude!.toStringAsFixed(6)}'),
            if (node.altitude != null)
              Text('Alt: ${node.altitude!.toStringAsFixed(1)} m'),
            if (node.batteryLevel != null)
              Text('Battery: ${node.batteryLevel}%'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}