import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const GroupieApp());
}

class GroupieApp extends StatelessWidget {
  const GroupieApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Groupie',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.deepPurple,
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final Random _random = Random();

  bool _isPairing = false;
  List<String>? _currentGroup;

  // Fake pool of names to simulate "random people" until you wire up a backend.
  final List<String> _samplePool = const [
    'Ama', 'Kwame', 'Efua', 'Yaw', 'Akosua', 'Kofi', 'Abena', 'Kojo',
    'Adjoa', 'Kwabena', 'Nana', 'Esi', 'Fiifi', 'Adwoa', 'Kwaku',
  ];

  Future<void> _findGroup() async {
    setState(() {
      _isPairing = true;
      _currentGroup = null;
    });

    // Simulate a network/matchmaking delay. Replace with a real API call.
    await Future.delayed(const Duration(seconds: 2));

    // Group size is random, but always between 2 and 5 (inclusive).
    final int groupSize = 2 + _random.nextInt(4); // 4 possible values: 2,3,4,5

    final pool = List<String>.from(_samplePool)..shuffle(_random);
    final group = pool.take(groupSize).toList();

    setState(() {
      _isPairing = false;
      _currentGroup = group;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('You\'ve been paired with ${group.length} people!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Groupie',
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            tooltip: 'Notifications',
            icon: const Icon(Icons.notifications_none_rounded),
            onPressed: () {
              // TODO: hook up to a notifications screen
            },
          ),
          IconButton(
            tooltip: 'Account',
            icon: const CircleAvatar(
              radius: 14,
              child: Icon(Icons.person, size: 18),
            ),
            onPressed: () {
              // TODO: navigate to account/profile screen
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 24),
              Text(
                'Welcome back 👋',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Ready to meet new people?',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 32),

              // Main content area: shows either an empty state, a loading
              // state, or the resulting group.
              Expanded(
                child: Center(
                  child: _isPairing
                      ? const _PairingLoadingState()
                      : _currentGroup == null
                      ? const _EmptyState()
                      : _GroupResult(group: _currentGroup!),
                ),
              ),

              const SizedBox(height: 16),
              // The core action: pair with a random group of 2-5 people.
              SizedBox(
                height: 56,
                child: FilledButton.icon(
                  onPressed: _isPairing ? null : _findGroup,
                  icon: _isPairing
                      ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                      : const Icon(Icons.shuffle_rounded),
                  label: Text(
                    _isPairing ? 'Finding your group...' : 'Get Paired',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.groups_outlined), selectedIcon: Icon(Icons.groups), label: 'Groups'),
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline), selectedIcon: Icon(Icons.chat_bubble), label: 'Chats'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: 'Settings'),
        ],
        onDestinationSelected: (index) {
          // TODO: hook up navigation for other tabs
        },
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.diversity_3_rounded, size: 96, color: Colors.deepPurple[200]),
        const SizedBox(height: 16),
        Text(
          'No group yet',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 6),
        Text(
          'Tap "Get Paired" below to be\nmatched with 2 to 5 random people.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
        ),
      ],
    );
  }
}

class _PairingLoadingState extends StatelessWidget {
  const _PairingLoadingState();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const CircularProgressIndicator(),
        const SizedBox(height: 20),
        Text(
          'Matching you with new people...',
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ],
    );
  }
}

class _GroupResult extends StatelessWidget {
  final List<String> group;

  const _GroupResult({required this.group});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.celebration_rounded, size: 48, color: Colors.deepPurple[400]),
            const SizedBox(height: 12),
            Text(
              'You\'re grouped with ${group.length} people!',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: group
                  .map((name) => Chip(
                avatar: CircleAvatar(child: Text(name[0])),
                label: Text(name),
              ))
                  .toList(),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () {
                // TODO: navigate to the created group chat/screen
              },
              icon: const Icon(Icons.arrow_forward_rounded),
              label: const Text('Go to group chat'),
            ),
          ],
        ),
      ),
    );
  }
}


