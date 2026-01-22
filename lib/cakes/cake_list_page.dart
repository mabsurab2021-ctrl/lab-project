import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CakeListPage extends StatelessWidget {
  const CakeListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cakeStream = Supabase.instance.client
        .from('cakes')
        .stream(primaryKey: ['id'])
        .order('position', ascending: true);

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: cakeStream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final cakes = snapshot.data!;
        if (cakes.isEmpty) {
          return const Center(child: Text("No cakes found"));
        }

        return ListView.builder(
          itemCount: cakes.length,
          itemBuilder: (context, index) {
            final cake = cakes[index];

            
            final String imageName =
                (cake['image'] as String?) ?? 'vanila.jpeg';

            final String imageUrl = Supabase.instance.client.storage
                .from('cake-images')
                .getPublicUrl(imageName);

            return ListTile(
              leading: Image.network(
                imageUrl,
                width: 60,
                height: 60,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(Icons.image_not_supported, size: 40);
                },
              ),
              title: Text(
                cake['name'] ?? 'No name',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              subtitle: Text("৳${cake['price'] ?? 0}"),
            );
          },
        );
      },
    );
  }
}
