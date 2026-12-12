import 'package:flutter/material.dart';
import '../data/bible_data.dart';
import '../models/bible_passage.dart';
import '../theme/app_theme.dart';
import '../widgets/bible_passage_sheet.dart';

/// Lecteur biblique hors ligne (Louis Segond 1910) :
/// - Passages commentés avec verset, contexte et commentaire
/// - Index complet des 66 livres de la Bible (39 AT + 27 NT)
class BibleReaderScreen extends StatefulWidget {
  const BibleReaderScreen({super.key});

  @override
  State<BibleReaderScreen> createState() => _BibleReaderScreenState();
}

class _BibleReaderScreenState extends State<BibleReaderScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String _testamentFilter = 'Tous'; // 'Tous', 'Ancien Testament', 'Nouveau Testament'

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final passages = BibleData.searchPassages(_query);
    final books = BibleData.allBooks.where((b) {
      final matchesTestament =
          _testamentFilter == 'Tous' || b.testament == _testamentFilter;
      final q = _query.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          b.nom.toLowerCase().contains(q) ||
          b.themePrincipal.toLowerCase().contains(q);
      return matchesTestament && matchesQuery;
    }).toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppTheme.ivoire,
        appBar: AppBar(
          title: const Text('Bible & Commentaires (LSG 1910)'),
          bottom: const TabBar(
            labelColor: AppTheme.orClair,
            unselectedLabelColor: Colors.white70,
            indicatorColor: AppTheme.orDoux,
            tabs: [
              Tab(
                icon: Icon(Icons.auto_stories_outlined),
                text: 'Passages & Contextes',
              ),
              Tab(
                icon: Icon(Icons.menu_book_rounded),
                text: 'Les 66 Livres',
              ),
            ],
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  hintText: 'Rechercher un livre, une référence (ex: Jean 3:16)...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: AppTheme.blancCasse,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppTheme.orDoux),
                  ),
                ),
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _buildPassagesTab(passages),
                  _buildBooksTab(books),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPassagesTab(List<BiblePassageEntry> passages) {
    if (passages.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Aucun passage trouvé pour cette recherche.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15),
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
      itemCount: passages.length,
      itemBuilder: (context, index) {
        final entry = passages[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => BiblePassageSheet.show(
              context,
              reference: entry.reference,
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppTheme.vertProfond,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          entry.reference,
                          style: const TextStyle(
                            color: AppTheme.ivoire,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        entry.livre,
                        style: const TextStyle(
                          color: AppTheme.bleuRoyal,
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                        ),
                      ),
                      const Spacer(),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: AppTheme.boisClair,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    entry.texteVerset,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13.8,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.texteSombre,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    entry.commentaire,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: AppTheme.texteSombre.withOpacity(0.8),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBooksTab(List<BibleBookInfo> books) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final label in const [
                  'Tous',
                  'Ancien Testament',
                  'Nouveau Testament',
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(label),
                      selected: _testamentFilter == label,
                      onSelected: (_) =>
                          setState(() => _testamentFilter = label),
                    ),
                  ),
              ],
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
            itemCount: books.length,
            itemBuilder: (context, index) {
              final b = books[index];
              final bookPassages = BibleData.passagesForBook(b.nom);
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: b.testament == 'Ancien Testament'
                        ? AppTheme.ocreTerritoire
                        : AppTheme.bleuRoyal,
                    child: Text(
                      '${b.chapitres}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(
                    b.nom,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${b.testament} • ${b.chapitres} chap.',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppTheme.vertProfond,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        b.themePrincipal,
                        style: const TextStyle(fontSize: 12.5),
                      ),
                    ],
                  ),
                  trailing: bookPassages.isNotEmpty
                      ? Chip(
                          label: Text(
                            '${bookPassages.length}',
                            style: const TextStyle(fontSize: 11),
                          ),
                          backgroundColor: AppTheme.orClair.withOpacity(0.5),
                        )
                      : null,
                  onTap: bookPassages.isNotEmpty
                      ? () => BiblePassageSheet.show(
                            context,
                            reference: bookPassages.first.reference,
                          )
                      : null,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
