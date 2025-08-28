import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/node_provider.dart';
import '../models/node.dart';

class NodesScreen extends StatelessWidget {
  const NodesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mesh Nodes'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<NodeProvider>().refreshNodes();
            },
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {},
          ),
        ],
      ),
      body: Consumer<NodeProvider>(
        builder: (context, nodeProvider, child) {
          if (nodeProvider.nodes.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.device_hub_outlined,
                    size: 64,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No nodes discovered',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Connect to a device to discover mesh nodes',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            );
          }
          
          return LayoutBuilder(
            builder: (context, constraints) {
              final crossAxisCount = (constraints.maxWidth / 400).floor().clamp(1, 4);
              return GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  childAspectRatio: 2.5,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                itemCount: nodeProvider.nodes.length,
                itemBuilder: (context, index) {
                  final node = nodeProvider.nodes[index];
                  return _NodeCard(node: node);
                },
              );
            },
          );
        },
      ),
    );
  }
}

class _NodeCard extends StatelessWidget {
  final Node node;
  
  const _NodeCard({required this.node});
  
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isOnline = DateTime.now().difference(node.lastHeard).inMinutes < 15;
    
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: () {
          _showNodeDetails(context, node);
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isOnline ? Colors.green : Colors.grey,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      node.name ?? 'Node ${node.nodeId}',
                      style: theme.textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (node.batteryLevel != null)
                    _BatteryIndicator(level: node.batteryLevel!),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    _getRoleIcon(node.role),
                    size: 16,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    node.role.name,
                    style: theme.textTheme.bodySmall,
                  ),
                  const Spacer(),
                  if (node.rssi != null) ...[
                    Icon(
                      Icons.signal_cellular_alt,
                      size: 16,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${node.rssi} dBm',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
              const Spacer(),
              Row(
                children: [
                  Icon(
                    Icons.access_time,
                    size: 14,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _formatLastHeard(node.lastHeard),
                    style: theme.textTheme.bodySmall,
                  ),
                  if (node.hasPosition) ...[
                    const Spacer(),
                    Icon(
                      Icons.location_on,
                      size: 16,
                      color: theme.colorScheme.primary,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  IconData _getRoleIcon(NodeRole role) {
    switch (role) {
      case NodeRole.router:
      case NodeRole.routerClient:
        return Icons.router;
      case NodeRole.repeater:
        return Icons.repeat;
      case NodeRole.tracker:
        return Icons.gps_fixed;
      case NodeRole.sensor:
        return Icons.sensors;
      default:
        return Icons.devices;
    }
  }
  
  String _formatLastHeard(DateTime lastHeard) {
    final diff = DateTime.now().difference(lastHeard);
    if (diff.inDays > 0) {
      return '${diff.inDays}d ago';
    } else if (diff.inHours > 0) {
      return '${diff.inHours}h ago';
    } else if (diff.inMinutes > 0) {
      return '${diff.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
  
  void _showNodeDetails(BuildContext context, Node node) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(node.name ?? 'Node ${node.nodeId}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _DetailRow('Node ID', node.nodeId),
            if (node.batteryLevel != null)
              _DetailRow('Battery', '${node.batteryLevel}%'),
            if (node.rssi != null)
              _DetailRow('RSSI', '${node.rssi} dBm'),
            if (node.snr != null)
              _DetailRow('SNR', '${node.snr!.toStringAsFixed(1)} dB'),
            _DetailRow('Role', node.role.name),
            _DetailRow('Last Heard', _formatLastHeard(node.lastHeard)),
            if (node.hasPosition) ...[
              _DetailRow('Latitude', node.latitude!.toStringAsFixed(6)),
              _DetailRow('Longitude', node.longitude!.toStringAsFixed(6)),
              if (node.altitude != null)
                _DetailRow('Altitude', '${node.altitude!.toStringAsFixed(1)} m'),
            ],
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

class _BatteryIndicator extends StatelessWidget {
  final int level;
  
  const _BatteryIndicator({required this.level});
  
  @override
  Widget build(BuildContext context) {
    IconData icon;
    Color color;
    
    if (level > 80) {
      icon = Icons.battery_full;
      color = Colors.green;
    } else if (level > 50) {
      icon = Icons.battery_5_bar;
      color = Colors.green;
    } else if (level > 20) {
      icon = Icons.battery_3_bar;
      color = Colors.orange;
    } else {
      icon = Icons.battery_1_bar;
      color = Colors.red;
    }
    
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 4),
        Text(
          '$level%',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  
  const _DetailRow(this.label, this.value);
  
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}