import 'package:flutter/material.dart';

import '../../domain/watchlist_item.dart';

class WatchlistTile extends StatelessWidget {
  const WatchlistTile({
    super.key,
    required this.item,
    required this.onToggleWatched,
    required this.onRemove,
  });

  final WatchlistItem item;
  final VoidCallback onToggleWatched;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),

      child: ListTile(
        contentPadding: const EdgeInsets.all(10),

        leading: item.posterPath != null && item.posterPath!.isNotEmpty
            ? Image.network(
                item.posterPath!,
                width: 60,
                height: 85,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) {
                  return const SizedBox(
                    width: 60,
                    height: 85,
                    child: Icon(Icons.movie),
                  );
                },
              )
            : const SizedBox(width: 60, height: 85, child: Icon(Icons.movie)),

        title: Text(item.title, maxLines: 2, overflow: TextOverflow.ellipsis),

        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${item.year ?? 'Unknown year'} • ★ ${item.rating?.toStringAsFixed(1) ?? 'N/A'}',),
            Text(item.mediaType.toUpperCase()),
            Text(item.isWatched ? 'Watched' : 'Unwatched'),
          ],
        ),

        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(
                item.isWatched
                    ? Icons.check_circle
                    : Icons.radio_button_unchecked,
                color: item.isWatched ? Colors.green : Colors.grey,
              ),
              onPressed: onToggleWatched,
            ),

            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: onRemove,
            ),
          ],
        ),
      ),
    );
  }
}
