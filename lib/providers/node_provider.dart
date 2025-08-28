import 'package:flutter/foundation.dart';
import '../models/node.dart';

class NodeProvider extends ChangeNotifier {
  List<Node> _nodes = [];
  
  List<Node> get nodes => _nodes;
  
  NodeProvider() {
    // Start with empty nodes - will be populated when connected to a device
  }
  
  void addNode(Node node) {
    _nodes.add(node);
    notifyListeners();
  }
  
  void updateNode(String nodeId, Node updatedNode) {
    final index = _nodes.indexWhere((node) => node.nodeId == nodeId);
    if (index != -1) {
      _nodes[index] = updatedNode;
      notifyListeners();
    }
  }
  
  void removeNode(String nodeId) {
    _nodes.removeWhere((node) => node.nodeId == nodeId);
    notifyListeners();
  }
  
  Future<void> refreshNodes() async {
    await Future.delayed(const Duration(seconds: 1));
    
    for (int i = 0; i < _nodes.length; i++) {
      _nodes[i] = _nodes[i].copyWith(
        lastHeard: DateTime.now(),
        rssi: -50 - (i * 10),
      );
    }
    
    notifyListeners();
  }
}