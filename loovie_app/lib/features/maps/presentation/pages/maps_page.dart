import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loovie_app/shared/providers/location_provider.dart';

class MapsPage extends ConsumerWidget {
  const MapsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locationState = ref.watch(locationStateProvider);
    final sharedLocationsAsync = ref.watch(sharedLocationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Maps'),
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(
              locationState.isSharing ? Icons.location_on : Icons.location_off,
              color: locationState.isSharing ? Colors.red : Colors.grey,
            ),
            onPressed: () async {
              await ref
                  .read(locationStateProvider.notifier)
                  .toggleLocationSharing(
                    isSharing: !locationState.isSharing,
                  );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Status Bar
          Container(
            padding: const EdgeInsets.all(16),
            color: locationState.isSharing
                ? Colors.green.withOpacity(0.1)
                : Colors.grey.withOpacity(0.1),
            child: Row(
              children: [
                Icon(
                  locationState.isSharing
                      ? Icons.location_on
                      : Icons.location_off,
                  color: locationState.isSharing ? Colors.green : Colors.grey,
                ),
                const SizedBox(width: 8),
                Text(
                  locationState.isSharing
                      ? 'Sharing lokasi: ON'
                      : 'Sharing lokasi: OFF',
                  style: TextStyle(
                    color: locationState.isSharing ? Colors.green : Colors.grey,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          // Map Placeholder (Google Maps akan diintegrasikan nanti)
          Expanded(
            flex: 2,
            child: Container(
              color: Colors.grey.shade100,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.map, size: 64, color: Colors.grey.shade300),
                    const SizedBox(height: 16),
                    const Text('Google Maps akan ditampilkan di sini'),
                  ],
                ),
              ),
            ),
          ),

          // Shared Locations List
          Expanded(
            flex: 1,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: const Text('Lokasi Teman',
                      style:
                          TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                ),
                Expanded(
                  child: sharedLocationsAsync.when(
                    data: (locations) {
                      if (locations.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.person_off,
                                  size: 48, color: Colors.grey.shade300),
                              const SizedBox(height: 8),
                              const Text('Belum ada teman yang berbagi lokasi',
                                  style: TextStyle(
                                      fontSize: 12, color: Colors.grey)),
                            ],
                          ),
                        );
                      }

                      return ListView.builder(
                        itemCount: locations.length,
                        itemBuilder: (context, index) {
                          final loc = locations[index];
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: const Color(0xFF6366F1),
                              child: Icon(Icons.person, color: Colors.white),
                            ),
                            title: const Text('User'),
                            subtitle: Text(
                              loc.address ??
                                  '${loc.latitude}, ${loc.longitude}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: Text(
                              'Diupdate ${Duration(milliseconds: DateTime.now().difference(loc.updatedAt).inMilliseconds)} lalu',
                              style: const TextStyle(
                                  fontSize: 10, color: Colors.grey),
                            ),
                          );
                        },
                      );
                    },
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (err, stack) => Center(child: Text('Error: $err')),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

