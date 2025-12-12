import 'package:flutter/material.dart';

void main() {
  runApp(const MaterialApp(
    home: NewsFeedScreen(),
    debugShowCheckedModeBanner: false,
  ));
}

class NewsItem {
  final int id;
  final String title;
  final String description;

  NewsItem({required this.id, required this.title, required this.description});
}

class NewsFeedScreen extends StatefulWidget {
  const NewsFeedScreen({super.key});

  @override
  State<NewsFeedScreen> createState() => _NewsFeedScreenState();
}

class _NewsFeedScreenState extends State<NewsFeedScreen> {
  final ScrollController _scrollController = ScrollController();
  
  final List<NewsItem> _posts = [];

  bool _isLoading = false;
  
  int _currentPage = 0;
  final int _itemsPerPage = 10; 

  @override
  void initState() {
    super.initState();
    _loadMoreData();

    _scrollController.addListener(_scrollListener);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollListener() {

    if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent && !_isLoading) {
      _loadMoreData();
    }
  }


  Future<void> _loadMoreData() async {
    setState(() {
      _isLoading = true; 
    });

    await Future.delayed(const Duration(milliseconds: 1500));

    final List<NewsItem> newItems = List.generate(_itemsPerPage, (index) {
      final absoluteIndex = (_currentPage * _itemsPerPage) + index;
      return NewsItem(
        id: absoluteIndex,
        title: 'Новость №${absoluteIndex + 1}',
        description: 'Это краткое описание новости ${absoluteIndex + 1}',
      );
    });

    setState(() {
      _posts.addAll(newItems); 
      _currentPage++;
      _isLoading = false; 
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Бесконечная лента'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        controller: _scrollController, 

        itemCount: _posts.length + (_isLoading ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == _posts.length) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: CircularProgressIndicator(),
              ),
            );
          }

          final post = _posts[index];
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            elevation: 4,
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.deepPurpleAccent,
                child: Text('${post.id + 1}'),
              ),
              title: Text(
                post.title,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(post.description),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            ),
          );
        },
      ),
    );
  }
}