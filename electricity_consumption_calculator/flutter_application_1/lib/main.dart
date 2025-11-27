import 'package:flutter/material.dart';
import 'device.dart';

void main() => runApp(const ElectricityConsumptionApp());

class ElectricityConsumptionApp extends StatelessWidget {
  const ElectricityConsumptionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Electricity Consumption Calculator',
      theme: ThemeData(
        primarySwatch: Colors.orange,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.orange,
        ),
        useMaterial3: true,
      ),
      home: const ConsumptionCalculatorScreen(),
      debugShowCheckedModeBanner: false,
    );  
  }
}

class ConsumptionCalculatorScreen extends StatefulWidget {
  const ConsumptionCalculatorScreen({super.key});

  @override
  State<ConsumptionCalculatorScreen> createState() => _ConsumptionCalculatorScreenState();
}

class _ConsumptionCalculatorScreenState extends State<ConsumptionCalculatorScreen> {
  final List<ElectricalDevice> _devices = [];
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _wattageController = TextEditingController();
  final TextEditingController _hoursController = TextEditingController();
  double _electricityRate = 0.15;

  void _addDevice() {
    final name = _nameController.text.trim();
    final wattage = double.tryParse(_wattageController.text) ?? 0;
    final hours = double.tryParse(_hoursController.text) ?? 0;

    if (name.isEmpty || wattage <= 0 || hours <= 0) {
      _showErrorDialog('Please enter valid values for all fields.');
      return; // 2za fadyi
    }

    if (hours > 24) {
      _showErrorDialog('Hours per day cannot exceed 24.');
      return; // 2za user 7at 24+ hours
    }

    setState(() {
      _devices.add(ElectricalDevice(
        name: name,
        wattage: wattage,
        hoursPerDay: hours,
      ));
    });

    _nameController.clear();
    _wattageController.clear();
    _hoursController.clear();
    FocusScope.of(context).unfocus();
  }

  void _removeDevice(int index) {
    setState(() {
      _devices.removeAt(index);
    });
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Invalid Input'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  ElectricalDevice? _getMostExpensiveDevice() {
    if (_devices.isEmpty) return null;
    
    ElectricalDevice mostExpensive = _devices[0];
    for (var device in _devices) {
      if (device.calculateMonthlyCost(_electricityRate) > 
          mostExpensive.calculateMonthlyCost(_electricityRate)) {
        mostExpensive = device;
      }
    }
    return mostExpensive;
  }

  double _getTotalMonthlyKWh() {
    return _devices.fold(0, (sum, device) => sum + device.calculateMonthlyKWh());
  }

  double _getTotalMonthlyCost() {
    return _devices.fold(0, (sum, device) => sum + device.calculateMonthlyCost(_electricityRate));
  }

  @override
  Widget build(BuildContext context) {
    final mostExpensiveDevice = _getMostExpensiveDevice();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Electricity Consumption Calculator'),
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const Text(
                      'Electricity Rate',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Slider(
                            value: _electricityRate,
                            min: 0.05,
                            max: 0.50,
                            divisions: 45,
                            label: '\$${_electricityRate.toStringAsFixed(2)}/kWh',
                            onChanged: (value) {
                              setState(() {
                                _electricityRate = value;
                              });
                            },
                          ),
                        ),
                        Text(
                          '\$${_electricityRate.toStringAsFixed(2)}/kWh',
                          style: const TextStyle(fontWeight: FontWeight.bold),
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
                  children: [
                    const Text(
                      'Add Electrical Device',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Device Name',
                        border: OutlineInputBorder(),
                        hintText: 'e.g., Air Conditioner, TV',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _wattageController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Wattage (W)',
                              border: OutlineInputBorder(),
                              hintText: 'e.g., 1500',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _hoursController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Hours/Day',
                              border: OutlineInputBorder(),
                              hintText: 'e.g., 8',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _addDevice,
                      child: const Text('Add Device'),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            if (_devices.isNotEmpty) ...[
              Card(
                color: Colors.green[50],
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Text(
                        'Monthly Summary',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Column(
                            children: [
                              Text(
                                '${_getTotalMonthlyKWh().toStringAsFixed(1)} kWh',
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              const Text('Total Consumption'),
                            ],
                          ),
                          Column(
                            children: [
                              Text(
                                '\$${_getTotalMonthlyCost().toStringAsFixed(2)}',
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.red),
                              ),
                              const Text('Total Cost'),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            Expanded(
              child: _devices.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.bolt, size: 64, color: Colors.grey),
                          SizedBox(height: 16),
                          Text(
                            'No devices added yet.\nAdd your first device to see consumption data.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: _devices.length,
                      itemBuilder: (context, index) {
                        final device = _devices[index];
                        final isMostExpensive = device == mostExpensiveDevice;
                        final monthlyKWh = device.calculateMonthlyKWh();
                        final monthlyCost = device.calculateMonthlyCost(_electricityRate);

                        return Card(
                          color: isMostExpensive ? Colors.orange[50] : null,
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: Icon(
                              Icons.electrical_services,
                              color: isMostExpensive ? Colors.orange : Colors.blue,
                            ),
                            title: Row(
                              children: [
                                Text(
                                  device.name,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: isMostExpensive ? Colors.orange : null,
                                  ),
                                ),
                                if (isMostExpensive) ...[
                                  const SizedBox(width: 8),
                                  const Icon(Icons.warning, color: Colors.orange, size: 16),
                                  const Text(
                                    'Most Expensive',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.orange,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            subtitle: Text(
                              '${device.wattage}W × ${device.hoursPerDay}h/day = ${monthlyKWh.toStringAsFixed(1)} kWh/month • \$${monthlyCost.toStringAsFixed(2)}',
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _removeDevice(index),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}