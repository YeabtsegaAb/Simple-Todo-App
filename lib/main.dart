
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

void main() => runApp(const ProviderScope(child: TodoApp()));

class Todo {
  const Todo({
    required this.id,
    required this.title,
    this.description = '',
    this.isDone = false,
  });

  final String id;
  final String title;
  final String description;
  final bool isDone;

  Todo copyWith({bool? isDone}) => Todo(
        id: id,
        title: title,
        description: description,
        isDone: isDone ?? this.isDone,
      );
}

class TodoNotifier extends StateNotifier<List<Todo>> {
  TodoNotifier() : super(const []);

  void add(String title, String description) {
    state = [
      Todo(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: title,
        description: description,
      ),
      ...state,
    ];
  }

  void toggle(String id) {
    state = [
      for (final task in state)
        task.id == id
            ? task.copyWith(isDone: !task.isDone)
            : task,
    ];
  }

  void delete(String id) {
    state = state.where((task) => task.id != id).toList();
  }
}

final todoProvider =
    StateNotifierProvider<TodoNotifier, List<Todo>>(
  (ref) => TodoNotifier(),
);

final routerProvider = Provider<GoRouter>(
  (ref) => GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/task/:id',
        builder: (context, state) => TaskDetailsScreen(
          taskId: state.pathParameters['id']!,
        ),
      ),
    ],
  ),
);

class TodoApp extends ConsumerWidget {
  const TodoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Plain Todo',
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
        brightness: Brightness.light,
      ),
      routerConfig: ref.watch(routerProvider),
    );
  }
}

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  void _showAddDialog(BuildContext context, WidgetRef ref) {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('New task'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Title *',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final title = titleController.text.trim();

              if (title.isEmpty) return;

              ref.read(todoProvider.notifier).add(
                    title,
                    descriptionController.text.trim(),
                  );

              Navigator.pop(dialogContext);
            },
            child: const Text('Add task'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todos = ref.watch(todoProvider);

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'My Tasks',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 650),
          child: todos.isEmpty
              ? const Center(
                  child: Text('No tasks yet. Add your first task.'),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: todos.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final task = todos[index];

                    return Card(
                      child: ListTile(
                        leading: Checkbox(
                          value: task.isDone,
                          onChanged: (_) {
                            ref
                                .read(todoProvider.notifier)
                                .toggle(task.id);
                          },
                        ),
                        title: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 180),
                          child: Text(
                            task.title,
                            key: ValueKey('${task.id}-${task.isDone}'),
                            style: TextStyle(
                              decoration: task.isDone
                                  ? TextDecoration.lineThrough
                                  : null,
                              color: task.isDone
                                  ? Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant
                                  : null,
                            ),
                          ),
                        ),
                        subtitle: task.description.isEmpty
                            ? null
                            : Text(
                                task.description,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                          ),
                          onPressed: () {
                            ref
                                .read(todoProvider.notifier)
                                .delete(task.id);
                          },
                        ),
                        onTap: () {
                          context.push('/task/${task.id}');
                        },
                      ),
                    );
                  },
                ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        tooltip: 'Add task',
        onPressed: () => _showAddDialog(context, ref),
        child: const Icon(Icons.add, size: 30),
      ),
    );
  }
}

class TaskDetailsScreen extends ConsumerWidget {
  const TaskDetailsScreen({
    super.key,
    required this.taskId,
  });

  final String taskId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final task = ref
        .watch(todoProvider)
        .where((item) => item.id == taskId)
        .firstOrNull;

    if (task == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(
          child: Text('To do not found'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Task details'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 650),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: Theme.of(context)
                      .textTheme
                      .headlineMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 20),
                Text(
                  task.description.isEmpty
                      ? 'No description provided.'
                      : task.description,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Icon(
                      task.isDone
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      task.isDone ? 'Completed' : 'Not completed',
                    ),
                  ],
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      ref
                          .read(todoProvider.notifier)
                          .toggle(task.id);
                    },
                    icon: Icon(
                      task.isDone ? Icons.undo : Icons.check,
                    ),
                    label: Text(
                      task.isDone
                          ? 'Mark as not completed'
                          : 'Mark as completed',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

extension FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
