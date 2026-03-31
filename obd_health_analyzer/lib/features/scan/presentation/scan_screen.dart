import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/bluetooth/bluetooth_manager.dart';
import '../../core/providers.dart';
import '../data/scan_controller.dart';

class ScanScreen extends ConsumerWidget {
  const ScanScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scanStatus = ref.watch(scanStatusProvider);
    final scannedDevices = ref.watch(scannedDevicesProvider);
    final scanError = ref.watch(scanErrorProvider);
    final useMockData = ref.watch(useMockDataProvider);
    final connectedDevice = ref.watch(connectedDeviceProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('OBD Health Analyzer'),
        elevation: 0,
        backgroundColor: Colors.blueAccent,
      ),
      body: CustomScrollView(
        slivers: [
          // Header section
          SliverToBoxAdapter(
            child: Container(
              color: Colors.blueAccent,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    connectedDevice != null
                        ? 'Connected: ${connectedDevice.name}'
                        : 'Not Connected',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Find and connect to your OBD-II adapter',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Mock data toggle
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Use Mock Data (for testing)',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                      Switch(
                        value: useMockData,
                        onChanged: (value) {
                          ref.read(useMockDataProvider.notifier).toggle();
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Error message
          if (scanError != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Card(
                  color: Colors.red.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        const Icon(Icons.error, color: Colors.red),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            scanError,
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

          // Scan button
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton.icon(
                onPressed: scanStatus == ScanStatus.scanning
                    ? null
                    : () {
                  ref.read(scanControllerProvider).scanForDevices();
                },
                icon: scanStatus == ScanStatus.scanning
                    ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation(
                      Colors.blue.shade600,
                    ),
                  ),
                )
                    : const Icon(Icons.bluetooth_searching),
                label: Text(
                  scanStatus == ScanStatus.scanning ? 'Scanning...' : 'Scan for Devices',
                ),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  backgroundColor: Colors.blueAccent,
                ),
              ),
            ),
          ),

          // Device list
          if (scannedDevices.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Available Devices',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),

          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final device = scannedDevices[index];
                  final isConnected = connectedDevice?.id == device.id;

                  return DeviceListTile(
                    device: device,
                    isConnected: isConnected,
                    onTap: () async {
                      if (isConnected) {
                        await ref.read(scanControllerProvider).disconnectDevice();
                      } else {
                        final connected = await ref
                            .read(scanControllerProvider)
                            .connectToDevice(device);

                        if (connected && context.mounted) {
                          _navigateToScanPage(context);
                        }
                      }
                    },
                  );
                },
                childCount: scannedDevices.length,
              ),
            ),
          ),

          // Empty state
          if (scannedDevices.isEmpty && scanStatus != ScanStatus.scanning)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.bluetooth_disabled,
                      size: 64,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No devices found',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tap "Scan for Devices" to find OBD adapters',
                      style: Theme.of(context).textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _navigateToScanPage(BuildContext context) {
    Navigator.of(context).pushNamed('/scan-in-progress');
  }
}

class DeviceListTile extends StatelessWidget {
  final BTDevice device;
  final bool isConnected;
  final VoidCallback onTap;

  const DeviceListTile({
    Key? key,
    required this.device,
    required this.isConnected,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(
          Icons.bluetooth_audio,
          color: isConnected ? Colors.green : Colors.grey,
        ),
        title: Text(device.name),
        subtitle: Text(
          device.id,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        trailing: ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
            backgroundColor: isConnected ? Colors.red : Colors.blue,
          ),
          child: Text(isConnected ? 'Disconnect' : 'Connect'),
        ),
      ),
    );
  }
}
