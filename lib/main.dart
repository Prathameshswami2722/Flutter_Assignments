import 'package:flutter/material.dart';

void main() => runApp(const TodoApp());

class TodoApp extends StatelessWidget {
  const TodoApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Focus Flow',
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF7C3AED),
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: const Color(0xFFF8F7FC),
    ),
    home: const TodoPage(),
  );
}

enum TaskFilter { all, active, completed }

enum Priority { high, medium, low }

class Todo {
  Todo({required this.title, required this.priority, this.isComplete = false});
  final String title;
  final Priority priority;
  bool isComplete;
}

class TodoPage extends StatefulWidget {
  const TodoPage({super.key});

  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  final _controller = TextEditingController();
  final List<Todo> _todos = [];
  TaskFilter _filter = TaskFilter.all;
  Priority _newTaskPriority = Priority.medium;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _addTodo([String? quickTask]) {
    final title = (quickTask ?? _controller.text).trim();
    if (title.isEmpty) return;
    setState(() {
      _todos.insert(0, Todo(title: title, priority: _newTaskPriority));
      _controller.clear();
    });
  }

  void _toggleTodo(Todo todo, bool? value) {
    setState(() => todo.isComplete = value ?? false);
  }

  void _deleteTodo(Todo todo) {
    setState(() => _todos.remove(todo));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text('Removed “${todo.title}”'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => setState(() => _todos.insert(0, todo)),
        ),
      ),
    );
  }

  void _clearCompleted() =>
      setState(() => _todos.removeWhere((task) => task.isComplete));

  @override
  Widget build(BuildContext context) {
    final completed = _todos.where((task) => task.isComplete).length;
    final active = _todos.length - completed;
    final visibleTodos = _todos.where((task) {
      return switch (_filter) {
        TaskFilter.all => true,
        TaskFilter.active => !task.isComplete,
        TaskFilter.completed => task.isComplete,
      };
    }).toList();
    final progress = _todos.isEmpty ? 0.0 : completed / _todos.length;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2E1065),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Icon(Icons.bolt_rounded, color: Colors.white),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Focus Flow',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const Text('Make today count'),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Clear completed tasks',
                    onPressed: completed == 0 ? null : _clearCompleted,
                    icon: const Icon(Icons.auto_delete_outlined),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF5B21B6), Color(0xFF9333EA)],
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TODAY’S PROGRESS',
                      style: Theme.of(context).textTheme.labelMedium
                          ?.copyWith(color: Colors.white70, letterSpacing: 1.2),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      active == 0 && _todos.isNotEmpty
                          ? 'You’re all caught up!'
                          : '$active task${active == 1 ? '' : 's'} left',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 18),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: progress),
                        duration: const Duration(milliseconds: 450),
                        builder: (_, value, __) => LinearProgressIndicator(
                          value: value,
                          minHeight: 9,
                          color: Colors.white,
                          backgroundColor: Colors.white24,
                        ),
                      ),
                    ),
                    const SizedBox(height: 9),
                    Text(
                      '$completed of ${_todos.length} tasks complete',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _controller,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _addTodo(),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  hintText: 'Add a task and hit enter…',
                  prefixIcon: const Icon(Icons.add_circle_outline),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.arrow_upward_rounded),
                    tooltip: 'Add task',
                    onPressed: _addTodo,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: Priority.values
                      .map(
                        (priority) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(
                              '${_priorityIcon(priority)} ${priority.name[0].toUpperCase()}${priority.name.substring(1)}',
                            ),
                            selected: _newTaskPriority == priority,
                            onSelected: (_) =>
                                setState(() => _newTaskPriority = priority),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(
                    'Your tasks',
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const Spacer(),
                  _FilterMenu(
                    value: _filter,
                    onChanged: (value) => setState(() => _filter = value),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: visibleTodos.isEmpty
                    ? _EmptyState(onSuggestionTap: _addTodo)
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 16),
                        itemCount: visibleTodos.length,
                        itemBuilder: (context, index) => _TaskCard(
                          todo: visibleTodos[index],
                          onChanged: (value) =>
                              _toggleTodo(visibleTodos[index], value),
                          onDelete: () => _deleteTodo(visibleTodos[index]),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _priorityIcon(Priority priority) => switch (priority) {
    Priority.high => '🔴',
    Priority.medium => '🟡',
    Priority.low => '🟢',
  };
}

class _FilterMenu extends StatelessWidget {
  const _FilterMenu({required this.value, required this.onChanged});
  final TaskFilter value;
  final ValueChanged<TaskFilter> onChanged;
  @override
  Widget build(BuildContext context) => DropdownButton<TaskFilter>(
    value: value,
    underline: const SizedBox(),
    borderRadius: BorderRadius.circular(12),
    items: TaskFilter.values
        .map(
          (filter) => DropdownMenuItem(
            value: filter,
            child: Text(
              filter.name[0].toUpperCase() + filter.name.substring(1),
            ),
          ),
        )
        .toList(),
    onChanged: (filter) {
      if (filter != null) onChanged(filter);
    },
  );
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({
    required this.todo,
    required this.onChanged,
    required this.onDelete,
  });
  final Todo todo;
  final ValueChanged<bool?> onChanged;
  final VoidCallback onDelete;
  @override
  Widget build(BuildContext context) {
    final color = switch (todo.priority) {
      Priority.high => const Color(0xFFEF4444),
      Priority.medium => const Color(0xFFF59E0B),
      Priority.low => const Color(0xFF10B981),
    };
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 220),
      opacity: todo.isComplete ? .58 : 1,
      child: Card(
        elevation: 0,
        color: Colors.white,
        margin: const EdgeInsets.only(bottom: 9),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 4,
          ),
          leading: Checkbox(
            value: todo.isComplete,
            onChanged: onChanged,
            shape: const CircleBorder(),
          ),
          title: Text(
            todo.title,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              decoration: todo.isComplete ? TextDecoration.lineThrough : null,
            ),
          ),
          subtitle: Row(
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              Text('${todo.priority.name} priority'),
            ],
          ),
          trailing: IconButton(
            onPressed: onDelete,
            tooltip: 'Delete task',
            icon: const Icon(Icons.close_rounded),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onSuggestionTap});
  final ValueChanged<String> onSuggestionTap;
  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.rocket_launch_outlined,
          size: 48,
          color: Color(0xFF7C3AED),
        ),
        const SizedBox(height: 10),
        Text(
          'A clear list, a clear mind.',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        ActionChip(
          avatar: const Icon(Icons.lightbulb_outline, size: 18),
          label: const Text('Plan tomorrow'),
          onPressed: () => onSuggestionTap('Plan tomorrow'),
        ),
      ],
    ),
  );
}
