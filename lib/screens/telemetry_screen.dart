import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/telemetry.dart';

class TelemetryScreen extends StatefulWidget {
  const TelemetryScreen({super.key});

  @override
  State<TelemetryScreen> createState() => _TelemetryScreenState();
}

class _TelemetryScreenState extends State<TelemetryScreen> {
  String? _selectedNodeId;
  String _selectedMetric = 'temperature';
  
  final Map<String, List<Telemetry>> _telemetryData = {};
  
  @override
  void initState() {
    super.initState();
    // Telemetry data will be populated when connected to devices
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Telemetry Data'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshData,
          ),
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: _exportData,
          ),
        ],
      ),
      body: Column(
        children: [
          // Controls
          Card(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String?>(
                      value: _selectedNodeId,
                      decoration: const InputDecoration(
                        labelText: 'Node',
                        border: OutlineInputBorder(),
                      ),
                      items: _telemetryData.isEmpty 
                        ? [] 
                        : _telemetryData.keys.map((nodeId) {
                            return DropdownMenuItem(
                              value: nodeId,
                              child: Text('Node $nodeId'),
                            );
                          }).toList(),
                      onChanged: _telemetryData.isEmpty ? null : (value) {
                        if (value != null) {
                          setState(() {
                            _selectedNodeId = value;
                          });
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _selectedMetric,
                      decoration: const InputDecoration(
                        labelText: 'Metric',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'temperature', child: Text('Temperature')),
                        DropdownMenuItem(value: 'humidity', child: Text('Humidity')),
                        DropdownMenuItem(value: 'pressure', child: Text('Pressure')),
                        DropdownMenuItem(value: 'voltage', child: Text('Voltage')),
                        DropdownMenuItem(value: 'airUtilization', child: Text('Air Utilization')),
                        DropdownMenuItem(value: 'channelUtilization', child: Text('Channel Utilization')),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _selectedMetric = value;
                          });
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Chart
          Expanded(
            child: _telemetryData.isEmpty 
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.analytics_outlined,
                        size: 64,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No telemetry data available',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Connect to a device to view telemetry',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.all(16),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _getMetricTitle(_selectedMetric),
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Last 24 hours',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 24),
                      Expanded(
                        child: LineChart(
                          LineChartData(
                            gridData: FlGridData(
                              show: true,
                              drawVerticalLine: true,
                              horizontalInterval: _getInterval(_selectedMetric),
                              verticalInterval: 1,
                            ),
                            titlesData: FlTitlesData(
                              leftTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  reservedSize: 60,
                                  getTitlesWidget: (value, meta) {
                                    return Text(
                                      _formatValue(value, _selectedMetric),
                                      style: const TextStyle(fontSize: 12),
                                    );
                                  },
                                ),
                              ),
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  reservedSize: 30,
                                  interval: 4,
                                  getTitlesWidget: (value, meta) {
                                    if (value.toInt() % 4 == 0) {
                                      return Text(
                                        '${value.toInt()}h',
                                        style: const TextStyle(fontSize: 12),
                                      );
                                    }
                                    return const SizedBox.shrink();
                                  },
                                ),
                              ),
                              rightTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              topTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                            ),
                            borderData: FlBorderData(
                              show: true,
                              border: Border.all(
                                color: Theme.of(context).dividerColor,
                              ),
                            ),
                            lineBarsData: [
                              LineChartBarData(
                                spots: _getChartData(),
                                isCurved: true,
                                color: Theme.of(context).colorScheme.primary,
                                barWidth: 3,
                                isStrokeCapRound: true,
                                dotData: const FlDotData(show: false),
                                belowBarData: BarAreaData(
                                  show: true,
                                  color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Statistics
          Card(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _StatisticCard(
                    label: 'Current',
                    value: _getCurrentValue(),
                    icon: Icons.trending_flat,
                  ),
                  _StatisticCard(
                    label: 'Average',
                    value: _getAverageValue(),
                    icon: Icons.analytics,
                  ),
                  _StatisticCard(
                    label: 'Min',
                    value: _getMinValue(),
                    icon: Icons.trending_down,
                  ),
                  _StatisticCard(
                    label: 'Max',
                    value: _getMaxValue(),
                    icon: Icons.trending_up,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  List<FlSpot> _getChartData() {
    final data = _telemetryData[_selectedNodeId] ?? [];
    return data.asMap().entries.map((entry) {
      final index = entry.key.toDouble();
      final telemetry = entry.value;
      double value = 0;
      
      switch (_selectedMetric) {
        case 'temperature':
          value = telemetry.temperature ?? 0;
          break;
        case 'humidity':
          value = telemetry.humidity ?? 0;
          break;
        case 'pressure':
          value = telemetry.pressure ?? 0;
          break;
        case 'voltage':
          value = telemetry.voltage ?? 0;
          break;
        case 'airUtilization':
          value = (telemetry.airUtilization ?? 0).toDouble();
          break;
        case 'channelUtilization':
          value = (telemetry.channelUtilization ?? 0).toDouble();
          break;
      }
      
      return FlSpot(index, value);
    }).toList();
  }
  
  String _getMetricTitle(String metric) {
    switch (metric) {
      case 'temperature':
        return 'Temperature (°C)';
      case 'humidity':
        return 'Humidity (%)';
      case 'pressure':
        return 'Pressure (hPa)';
      case 'voltage':
        return 'Voltage (V)';
      case 'airUtilization':
        return 'Air Utilization (%)';
      case 'channelUtilization':
        return 'Channel Utilization (%)';
      default:
        return '';
    }
  }
  
  double _getInterval(String metric) {
    switch (metric) {
      case 'temperature':
        return 5;
      case 'humidity':
        return 10;
      case 'pressure':
        return 5;
      case 'voltage':
        return 0.5;
      case 'airUtilization':
      case 'channelUtilization':
        return 20;
      default:
        return 10;
    }
  }
  
  String _formatValue(double value, String metric) {
    switch (metric) {
      case 'temperature':
        return '${value.toStringAsFixed(0)}°';
      case 'humidity':
      case 'airUtilization':
      case 'channelUtilization':
        return '${value.toStringAsFixed(0)}%';
      case 'pressure':
        return value.toStringAsFixed(0);
      case 'voltage':
        return '${value.toStringAsFixed(1)}V';
      default:
        return value.toStringAsFixed(1);
    }
  }
  
  String _getCurrentValue() {
    final data = _telemetryData[_selectedNodeId];
    if (data == null || data.isEmpty) return '--';
    final last = data.last;
    
    switch (_selectedMetric) {
      case 'temperature':
        return '${last.temperature?.toStringAsFixed(1) ?? '--'}°C';
      case 'humidity':
        return '${last.humidity?.toStringAsFixed(0) ?? '--'}%';
      case 'pressure':
        return '${last.pressure?.toStringAsFixed(0) ?? '--'} hPa';
      case 'voltage':
        return '${last.voltage?.toStringAsFixed(2) ?? '--'} V';
      case 'airUtilization':
        return '${last.airUtilization ?? '--'}%';
      case 'channelUtilization':
        return '${last.channelUtilization ?? '--'}%';
      default:
        return '--';
    }
  }
  
  String _getAverageValue() {
    final data = _telemetryData[_selectedNodeId];
    if (data == null || data.isEmpty) return '--';
    
    double sum = 0;
    int count = 0;
    
    for (final telemetry in data) {
      double? value;
      switch (_selectedMetric) {
        case 'temperature':
          value = telemetry.temperature;
          break;
        case 'humidity':
          value = telemetry.humidity;
          break;
        case 'pressure':
          value = telemetry.pressure;
          break;
        case 'voltage':
          value = telemetry.voltage;
          break;
        case 'airUtilization':
          value = telemetry.airUtilization?.toDouble();
          break;
        case 'channelUtilization':
          value = telemetry.channelUtilization?.toDouble();
          break;
      }
      
      if (value != null) {
        sum += value;
        count++;
      }
    }
    
    if (count == 0) return '--';
    final avg = sum / count;
    
    return _formatValue(avg, _selectedMetric);
  }
  
  String _getMinValue() {
    final values = _getChartData().map((spot) => spot.y).toList();
    if (values.isEmpty) return '--';
    final min = values.reduce((a, b) => a < b ? a : b);
    return _formatValue(min, _selectedMetric);
  }
  
  String _getMaxValue() {
    final values = _getChartData().map((spot) => spot.y).toList();
    if (values.isEmpty) return '--';
    final max = values.reduce((a, b) => a > b ? a : b);
    return _formatValue(max, _selectedMetric);
  }
  
  void _refreshData() {
    setState(() {
      // Refresh telemetry data
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Telemetry data refreshed')),
    );
  }
  
  void _exportData() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Exporting telemetry data...')),
    );
  }
}

class _StatisticCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  
  const _StatisticCard({
    required this.label,
    required this.value,
    required this.icon,
  });
  
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 24, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}