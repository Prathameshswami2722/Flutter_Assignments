import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const PulseApp());

class PulseApp extends StatelessWidget {
  const PulseApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Pulse',
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF4F46E5)),
      scaffoldBackgroundColor: const Color(0xFFF8FAFC),
    ),
    home: const PostsPage(),
  );
}

class Post {
  const Post({required this.id, required this.title, required this.body});
  final int id;
  final String title;
  final String body;

  factory Post.fromJson(Map<String, dynamic> json) => Post(
    id: json['id'] as int,
    title: json['title'] as String,
    body: json['body'] as String,
  );

  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'body': body};
}

class PostsResult {
  const PostsResult({
    required this.posts,
    required this.isCached,
    this.cachedAt,
  });
  final List<Post> posts;
  final bool isCached;
  final DateTime? cachedAt;
}

class PostsRepository {
  static const _postsKey = 'cached_posts';
  static const _cachedAtKey = 'cached_posts_at';
  static final _uri = Uri.parse(
    'https://jsonplaceholder.typicode.com/posts?_limit=20',
  );

  Future<PostsResult> getPosts() async {
    try {
      final response = await http
          .get(_uri)
          .timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) {
        throw Exception('Server status ${response.statusCode}');
      }
      final posts = (jsonDecode(response.body) as List<dynamic>)
          .map((item) => Post.fromJson(item as Map<String, dynamic>))
          .toList();
      await _save(posts);
      return PostsResult(posts: posts, isCached: false);
    } catch (_) {
      final cached = await _readCache();
      if (cached != null) return cached;
      throw Exception(
        'Could not load stories. Check your connection and try again.',
      );
    }
  }

  Future<void> _save(List<Post> posts) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _postsKey,
      jsonEncode(posts.map((post) => post.toJson()).toList()),
    );
    await prefs.setString(_cachedAtKey, DateTime.now().toIso8601String());
  }

  Future<PostsResult?> _readCache() async {
    final prefs = await SharedPreferences.getInstance();
    final rawPosts = prefs.getString(_postsKey);
    if (rawPosts == null) return null;
    try {
      final posts = (jsonDecode(rawPosts) as List<dynamic>)
          .map((item) => Post.fromJson(item as Map<String, dynamic>))
          .toList();
      return PostsResult(
        posts: posts,
        isCached: true,
        cachedAt: DateTime.tryParse(prefs.getString(_cachedAtKey) ?? ''),
      );
    } catch (_) {
      return null;
    }
  }
}

class PostsPage extends StatefulWidget {
  const PostsPage({super.key});
  @override
  State<PostsPage> createState() => _PostsPageState();
}

class _PostsPageState extends State<PostsPage> {
  final _repository = PostsRepository();
  late Future<PostsResult> _future;

  @override
  void initState() {
    super.initState();
    _future = _repository.getPosts();
  }

  Future<void> _refresh() async {
    setState(() => _future = _repository.getPosts());
    await _future;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: FutureBuilder<PostsResult>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const _LoadingView();
          }
          if (snapshot.hasError) return _ErrorView(onRetry: _refresh);
          return _PostsList(result: snapshot.requireData, onRefresh: _refresh);
        },
      ),
    ),
  );
}

class _PostsList extends StatelessWidget {
  const _PostsList({required this.result, required this.onRefresh});
  final PostsResult result;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: onRefresh,
    child: ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      itemCount: result.posts.length + 1,
      separatorBuilder: (_, index) => SizedBox(height: index == 0 ? 18 : 10),
      itemBuilder: (context, index) => index == 0
          ? _Header(result: result, onRefresh: onRefresh)
          : _PostCard(post: result.posts[index - 1]),
    ),
  );
}

class _Header extends StatelessWidget {
  const _Header({required this.result, required this.onRefresh});
  final PostsResult result;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final label = result.cachedAt == null
        ? 'Showing saved stories'
        : 'Saved ${_timeAgo(result.cachedAt!)}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: const Color(0xFF4F46E5),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.bolt_rounded, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Text(
              'PULSE',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800, letterSpacing: 1.8),
            ),
            const Spacer(),
            IconButton(
              onPressed: () => onRefresh(),
              icon: const Icon(Icons.refresh_rounded),
              tooltip: 'Refresh',
            ),
          ],
        ),
        const SizedBox(height: 28),
        Text(
          'Latest stories',
          style: Theme.of(context).textTheme.headlineMedium
              ?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -1),
        ),
        const SizedBox(height: 6),
        Text(
          'A small feed from JSONPlaceholder',
          style: Theme.of(context).textTheme.bodyLarge
              ?.copyWith(color: const Color(0xFF64748B)),
        ),
        if (result.isCached) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF7ED),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.cloud_off_outlined,
                  size: 18,
                  color: Color(0xFFB45309),
                ),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFF92400E),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _PostCard extends StatelessWidget {
  const _PostCard({required this.post});
  final Post post;

  @override
  Widget build(BuildContext context) => Card(
    elevation: 0,
    color: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: const BorderSide(color: Color(0xFFE8EDF4)),
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => PostDetailPage(post: post))),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFEEF2FF),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Text(
                '${post.id}',
                style: const TextStyle(
                  color: Color(0xFF4338CA),
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    post.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700, height: 1.25),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    post.body,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFF64748B),
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right_rounded, color: Color(0xFF94A3B8)),
          ],
        ),
      ),
    ),
  );
}

class PostDetailPage extends StatelessWidget {
  const PostDetailPage({super.key, required this.post});
  final Post post;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Story'),
      backgroundColor: Colors.transparent,
    ),
    body: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'STORY ${post.id.toString().padLeft(2, '0')}',
            style: const TextStyle(
              color: Color(0xFF4F46E5),
              fontWeight: FontWeight.w800,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            post.title,
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800, height: 1.15),
          ),
          const SizedBox(height: 20),
          Text(
            post.body,
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(height: 1.6, color: const Color(0xFF475569)),
          ),
        ],
      ),
    ),
  );
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();
  @override
  Widget build(BuildContext context) => const Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircularProgressIndicator(),
        SizedBox(height: 18),
        Text('Finding the latest stories…'),
      ],
    ),
  );
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.onRetry});
  final Future<void> Function() onRetry;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            size: 52,
            color: Color(0xFF94A3B8),
          ),
          const SizedBox(height: 16),
          Text(
            'Couldn’t load stories',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          const Text(
            'Connect to the internet and try again.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () => onRetry(),
            icon: const Icon(Icons.refresh),
            label: const Text('Try again'),
          ),
        ],
      ),
    ),
  );
}

String _timeAgo(DateTime time) {
  final difference = DateTime.now().difference(time);
  if (difference.inMinutes < 1) return 'just now';
  if (difference.inHours < 1) return '${difference.inMinutes}m ago';
  if (difference.inDays < 1) return '${difference.inHours}h ago';
  return '${difference.inDays}d ago';
}
