import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/channel.dart';

class ChannelConfigScreen extends StatefulWidget {
  const ChannelConfigScreen({super.key});

  @override
  State<ChannelConfigScreen> createState() => _ChannelConfigScreenState();
}

class _ChannelConfigScreenState extends State<ChannelConfigScreen> {
  final List<Channel> _channels = [
    Channel(index: 0, name: 'Primary', role: ChannelRole.primary),
  ];
  
  int _selectedChannelIndex = 0;
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Channel Configuration'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveConfiguration,
          ),
        ],
      ),
      body: Row(
        children: [
          // Channel list
          SizedBox(
            width: 300,
            child: Card(
              margin: EdgeInsets.zero,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.zero,
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        const Text(
                          'Channels',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.add),
                          onPressed: _channels.length < 8 ? _addChannel : null,
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: ListView.builder(
                      itemCount: _channels.length,
                      itemBuilder: (context, index) {
                        final channel = _channels[index];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: channel.role == ChannelRole.primary
                                ? Theme.of(context).colorScheme.primary
                                : channel.role == ChannelRole.secondary
                                    ? Theme.of(context).colorScheme.secondary
                                    : Theme.of(context).colorScheme.surfaceVariant,
                            child: Text(
                              '${channel.index}',
                              style: TextStyle(
                                color: channel.role == ChannelRole.disabled
                                    ? Theme.of(context).colorScheme.onSurfaceVariant
                                    : Theme.of(context).colorScheme.onPrimary,
                              ),
                            ),
                          ),
                          title: Text(channel.name),
                          subtitle: Text(channel.role.name),
                          selected: _selectedChannelIndex == index,
                          onTap: () {
                            setState(() {
                              _selectedChannelIndex = index;
                            });
                          },
                          trailing: channel.index > 0
                              ? IconButton(
                                  icon: const Icon(Icons.delete),
                                  onPressed: () => _removeChannel(index),
                                )
                              : null,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Channel editor
          Expanded(
            child: _ChannelEditor(
              channel: _channels[_selectedChannelIndex],
              onChanged: (updatedChannel) {
                setState(() {
                  _channels[_selectedChannelIndex] = updatedChannel;
                });
              },
            ),
          ),
        ],
      ),
    );
  }
  
  void _addChannel() {
    if (_channels.length >= 8) return;
    
    setState(() {
      _channels.add(Channel(
        index: _channels.length,
        name: 'Channel ${_channels.length}',
        role: ChannelRole.disabled,
      ));
      _selectedChannelIndex = _channels.length - 1;
    });
  }
  
  void _removeChannel(int index) {
    if (index == 0) return; // Can't remove primary channel
    
    setState(() {
      _channels.removeAt(index);
      // Reindex channels
      for (int i = 0; i < _channels.length; i++) {
        _channels[i] = _channels[i].copyWith(index: i);
      }
      if (_selectedChannelIndex >= _channels.length) {
        _selectedChannelIndex = _channels.length - 1;
      }
    });
  }
  
  void _saveConfiguration() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Channel configuration saved')),
    );
  }
}

class _ChannelEditor extends StatefulWidget {
  final Channel channel;
  final ValueChanged<Channel> onChanged;
  
  const _ChannelEditor({
    required this.channel,
    required this.onChanged,
  });
  
  @override
  State<_ChannelEditor> createState() => _ChannelEditorState();
}

class _ChannelEditorState extends State<_ChannelEditor> {
  late TextEditingController _nameController;
  late TextEditingController _pskController;
  late ChannelRole _role;
  bool _showPsk = false;
  
  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.channel.name);
    _pskController = TextEditingController(text: widget.channel.psk ?? '');
    _role = widget.channel.role;
  }
  
  @override
  void didUpdateWidget(_ChannelEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.channel != widget.channel) {
      _nameController.text = widget.channel.name;
      _pskController.text = widget.channel.psk ?? '';
      _role = widget.channel.role;
    }
  }
  
  @override
  void dispose() {
    _nameController.dispose();
    _pskController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Channel ${widget.channel.index} Settings',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Channel Name',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      widget.onChanged(widget.channel.copyWith(name: value));
                    },
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<ChannelRole>(
                    value: _role,
                    decoration: const InputDecoration(
                      labelText: 'Channel Role',
                      border: OutlineInputBorder(),
                    ),
                    items: ChannelRole.values.map((role) {
                      return DropdownMenuItem(
                        value: role,
                        child: Text(role.name),
                      );
                    }).toList(),
                    onChanged: widget.channel.index == 0 && _role == ChannelRole.primary
                        ? null // Can't change primary channel role
                        : (value) {
                            if (value != null) {
                              setState(() {
                                _role = value;
                              });
                              widget.onChanged(widget.channel.copyWith(role: value));
                            }
                          },
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _pskController,
                    obscureText: !_showPsk,
                    decoration: InputDecoration(
                      labelText: 'Pre-Shared Key (PSK)',
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: Icon(_showPsk ? Icons.visibility_off : Icons.visibility),
                        onPressed: () {
                          setState(() {
                            _showPsk = !_showPsk;
                          });
                        },
                      ),
                    ),
                    onChanged: (value) {
                      widget.onChanged(widget.channel.copyWith(psk: value));
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      ElevatedButton.icon(
                        onPressed: _generatePsk,
                        icon: const Icon(Icons.key),
                        label: const Text('Generate PSK'),
                      ),
                      const SizedBox(width: 8),
                      TextButton.icon(
                        onPressed: () {
                          _pskController.clear();
                          widget.onChanged(widget.channel.copyWith(psk: ''));
                        },
                        icon: const Icon(Icons.clear),
                        label: const Text('Clear PSK'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Advanced Settings',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    title: const Text('Uplink Enabled'),
                    subtitle: const Text('Allow sending messages on this channel'),
                    value: widget.channel.uplinkEnabled == 1,
                    onChanged: (value) {
                      widget.onChanged(widget.channel.copyWith(
                        uplinkEnabled: value ? 1 : 0,
                      ));
                    },
                  ),
                  SwitchListTile(
                    title: const Text('Downlink Enabled'),
                    subtitle: const Text('Allow receiving messages on this channel'),
                    value: widget.channel.downlinkEnabled == 1,
                    onChanged: (value) {
                      widget.onChanged(widget.channel.copyWith(
                        downlinkEnabled: value ? 1 : 0,
                      ));
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  void _generatePsk() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
    final random = List.generate(32, (index) {
      return chars[(DateTime.now().millisecondsSinceEpoch + index) % chars.length];
    }).join();
    
    _pskController.text = random;
    widget.onChanged(widget.channel.copyWith(psk: random));
  }
}