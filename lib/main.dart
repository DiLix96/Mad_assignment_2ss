import 'package:flutter/material.dart';

void main() {
  runApp(const FlashcardApp());
}

class Flashcard {
  final String question;
  final String answer;
  bool learned;
  bool revealed;

  Flashcard({
    required this.question,
    required this.answer,
    this.learned = false,
    this.revealed = false,
  });
}

class FlashcardApp extends StatelessWidget {
  const FlashcardApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Quiz - 3 Flashcards',
      theme: ThemeData(primarySwatch: Colors.indigo),
      home: const FlashcardHomePage(),
    );
  }
}

class FlashcardHomePage extends StatefulWidget {
  const FlashcardHomePage({Key? key}) : super(key: key);

  @override
  State<FlashcardHomePage> createState() => _FlashcardHomePageState();
}

class _FlashcardHomePageState extends State<FlashcardHomePage> {
  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();
  final ScrollController _innerScrollController = ScrollController();

  List<Flashcard> _cards = [];
  int _totalCount =
      0; // number of cards in current quiz set (learned + remaining)
  int _learnedCountLocal =
      0; // learned count for progress (separate from items in _cards)

  @override
  void initState() {
    super.initState();
    _loadInitialCards();
  }

  void _loadInitialCards() {
    // Sample set
    final initial = List.generate(
      8,
      (i) => Flashcard(
          question: 'Question ${i + 1}',
          answer: 'Answer for question ${i + 1}'),
    );
    setState(() {
      _cards = initial;
      _totalCount = _cards.length;
      _learnedCountLocal = 0;
    });
  }

  Future<void> _refresh() async {
    // Simulate network / new quiz set delay
    await Future.delayed(const Duration(milliseconds: 500));
    // Replace with a new randomized sample set
    final newSet = List.generate(
      10,
      (i) => Flashcard(question: 'New Q ${i + 1}', answer: 'New A ${i + 1}'),
    );

    // For AnimatedList we will rebuild by clearing with animation then inserting new items
    final current = List<Flashcard>.from(_cards);
    for (int i = current.length - 1; i >= 0; i--) {
      final removed = _cards.removeAt(i);
      _listKey.currentState?.removeItem(
        i,
        (context, animation) => _buildItem(removed, i, animation),
        duration: const Duration(milliseconds: 250),
      );
    }

    // short delay then insert new ones
    await Future.delayed(const Duration(milliseconds: 250));
    for (int i = 0; i < newSet.length; i++) {
      _cards.insert(i, newSet[i]);
      _listKey.currentState
          ?.insertItem(i, duration: const Duration(milliseconds: 300));
    }

    // reset totals for new quiz set
    setState(() {
      _totalCount = newSet.length;
      _learnedCountLocal = 0;
    });
  }

  int get _learnedCount => _learnedCountLocal;

  void _markLearned(int index) {
    // Remove from visible list and animate removal via AnimatedList
    final removed = _cards.removeAt(index);
    removed.learned = true;
    _listKey.currentState?.removeItem(
      index,
      (context, animation) => _buildItem(removed, index, animation),
      duration: const Duration(milliseconds: 300),
    );
    // Update learned counter that is separate from remaining list
    _learnedCountLocal += 1;
    setState(() {});
  }

  void _addCard(String question, String answer) {
    final newCard = Flashcard(question: question, answer: answer);
    _cards.insert(0, newCard);
    _listKey.currentState
        ?.insertItem(0, duration: const Duration(milliseconds: 350));
    // Keep state
    setState(() {
      _totalCount += 1;
    });
  }

  Widget _buildItem(Flashcard card, int index, Animation<double> animation) {
    return SizeTransition(
      sizeFactor: animation,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Dismissible(
          key: ValueKey(card.question + card.answer + index.toString()),
          direction: DismissDirection.endToStart,
          // Intercept dismissal so AnimatedList can animate removal and we can
          // keep a separate learned counter. Return false to prevent Dismissible
          // from removing the widget itself.
          confirmDismiss: (direction) async {
            // find current index in _cards (it may have shifted)
            final pos = _cards.indexWhere((c) => c == card);
            final removeIndex = pos == -1 ? index : pos;
            _markLearned(removeIndex);
            return false;
          },
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            color: Colors.green,
            child: const Icon(Icons.check, color: Colors.white),
          ),
          onDismissed: (_) {},
          child: Card(
            elevation: 2,
            child: InkWell(
              onTap: () {
                setState(() {
                  card.revealed = !card.revealed;
                });
              },
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            card.question,
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w600),
                          ),
                        ),
                        if (card.learned)
                          const Chip(
                              label: Text('Learned'),
                              backgroundColor: Colors.greenAccent)
                      ],
                    ),
                    const SizedBox(height: 8),
                    AnimatedCrossFade(
                      firstChild: const SizedBox.shrink(),
                      secondChild: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          card.answer,
                          style: const TextStyle(
                              fontSize: 16, color: Colors.black87),
                        ),
                      ),
                      crossFadeState: card.revealed
                          ? CrossFadeState.showSecond
                          : CrossFadeState.showFirst,
                      duration: const Duration(milliseconds: 250),
                    )
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showAddDialog() {
    final qCtrl = TextEditingController();
    final aCtrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add new flashcard'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: qCtrl,
                decoration: const InputDecoration(labelText: 'Question')),
            TextField(
                controller: aCtrl,
                decoration: const InputDecoration(labelText: 'Answer')),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
              onPressed: () {
                final q = qCtrl.text.trim();
                final a = aCtrl.text.trim();
                if (q.isNotEmpty && a.isNotEmpty) {
                  Navigator.pop(ctx);
                  _addCard(q, a);
                }
              },
              child: const Text('Add'))
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = _totalCount;
    final learned = _learnedCount;

    return Scaffold(
      body: NestedScrollView(
        controller: _innerScrollController,
        headerSliverBuilder: (context, innerScrolled) {
          return [
            SliverAppBar(
              pinned: true,
              expandedHeight: 120,
              flexibleSpace: FlexibleSpaceBar(
                titlePadding: const EdgeInsets.only(left: 16, bottom: 16),
                title: Text('$learned of $total learned'),
                background: Container(
                  alignment: Alignment.bottomCenter,
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: LinearProgressIndicator(
                    value: total == 0 ? 0 : (learned / total),
                    backgroundColor: Colors.indigo.shade100,
                    color: Colors.indigoAccent,
                  ),
                ),
              ),
            )
          ];
        },
        body: RefreshIndicator(
          onRefresh: _refresh,
          child: AnimatedList(
            key: _listKey,
            initialItemCount: _cards.length,
            physics: const AlwaysScrollableScrollPhysics(),
            itemBuilder: (context, index, animation) {
              final card = _cards[index];
              return _buildItem(card, index, animation);
            },
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}
