// lib/features/books/presentation/pages/books_page.dart
//
// ✅ Scaffold de la UI — estructura completa provista.
// ✅ IMPLEMENTACIÓN COMPLETADA
//
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../controllers/books_controller.dart';
import '../widgets/book_card.dart';

class BooksPage extends ConsumerWidget {
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // TODO Q completado: Cambiado a filteredBooksProvider para que el filtro funcione
    final booksAsync = ref.watch(filteredBooksProvider);
    
    // TODO R completado (parte 1): Obtenido el availableCountProvider
    final availableCount = ref.watch(availableCountProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F4EF),
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('BiblioTrack 📚', style: TextStyle(fontWeight: FontWeight.bold)),
            // TODO R completado (parte 2): Mostrar "N disponibles" en el subtítulo
            Text('$availableCount disponibles en mi biblioteca', style: const TextStyle(fontSize: 12)),
          ],
        ),
        backgroundColor: const Color(0xFF2C4A7C),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark_outline),
            tooltip: 'Préstamos activos',
            onPressed: () => context.push('/loans'),
          ),
        ],
      ),
      body: Column(
        children: [
          const GenreFilter(), //  provisto completo
          Expanded(
            child: booksAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, color: Colors.red, size: 48),
                    const SizedBox(height: 8),
                    Text('Error: $e'),
                    TextButton(
                      onPressed: () =>
                          ref.read(booksControllerProvider.notifier).refresh(),
                      child: const Text('Reintentar'),
                    ),
                  ],
                ),
              ),
              data: (books) {
                if (books.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.menu_book, size: 64, color: Colors.grey),
                        SizedBox(height: 12),
                        Text('No hay libros aún.\nAgrega el primero con el botón +',
                            textAlign: TextAlign.center),
                      ],
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: books.length,
                  itemBuilder: (ctx, i) => BookCard(book: books[i]),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showDialog(
          context: context,
          builder: (_) => const AddBookDialog(),
        ),
        backgroundColor: const Color(0xFF2C4A7C),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Agregar libro'),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────
// lib/features/books/presentation/pages/loans_page.dart
// ─────────────────────────────────────────────────────
class LoansPage extends ConsumerWidget {
  const LoansPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loansAsync = ref.watch(loansStreamProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F4EF),
      appBar: AppBar(
        title: const Text('Préstamos Activos'),
        backgroundColor: const Color(0xFF2C4A7C),
        foregroundColor: Colors.white,
      ),
      body: loansAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (loans) {
          final active = loans.where((l) => l.status == 'active').toList();
          if (active.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle_outline, size: 64, color: Colors.green),
                  SizedBox(height: 12),
                  Text('No hay préstamos activos 🎉'),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: active.length,
            itemBuilder: (ctx, i) {
              final loan = active[i];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: loan.isOverdue
                        ? Colors.red
                        : const Color(0xFF2C4A7C),
                    child: const Icon(Icons.person, color: Colors.white),
                  ),
                  title: Text(loan.borrower,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                    'Libro #${loan.bookId} · ${loan.isOverdue ? "⚠️ VENCIDO" : "En plazo"}',
                  ),
                  trailing: TextButton(
                    onPressed: () {
                      // TODO S completado: Ejecuta el método para devolver el libro mediante ref.read
                      ref.read(loansControllerProvider.notifier).returnBook(loan.id, loan.bookId);
                    },
                    child: const Text('Devolver'),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}