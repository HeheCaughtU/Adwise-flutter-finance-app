import 'package:ads/webview_screen.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import 'BottomNavBar.dart';
import 'drawer.dart'; // Ensure these imports are correct

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  _HomeState createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final String apiKey = '9daa6b175ccc4ecd84e13e541cb318c6'; // Replace with your API key
  final String apiUrl = 'https://newsapi.org/v2/everything?q=(Indian%20Stock%20Market%20OR%20SIP)&language=en&apiKey=9daa6b175ccc4ecd84e13e541cb318c6';

  List<dynamic> _news = [];
  bool _isLoading = true;
  bool _isLoadingMore = false;
  int _currentPage = 1;
  final int _pageSize = 10;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _fetchNews();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels ==
          _scrollController.position.maxScrollExtent &&
          !_isLoadingMore) {
        _fetchMoreNews();
      }
    });
  }

  Future<void> _fetchNews() async {
    try {
      final response = await http.get(Uri.parse('$apiUrl&page=$_currentPage&pageSize=$_pageSize'));
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        setState(() {
          _news = data['articles'] ?? [];
          _isLoading = false;
        });
      } else {
        throw Exception('Failed to load news');
      }
    } catch (e) {
      print('Error fetching news: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _fetchMoreNews() async {
    setState(() {
      _isLoadingMore = true;
    });

    try {
      _currentPage++;
      final response = await http.get(Uri.parse('$apiUrl&page=$_currentPage&pageSize=$_pageSize'));
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        setState(() {
          _news.addAll(data['articles'] ?? []);
        });
      } else {
        throw Exception('Failed to load more news');
      }
    } catch (e) {
      print('Error fetching more news: $e');
    } finally {
      setState(() {
        _isLoadingMore = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        return await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Exit App'),
            content: const Text('Do you really want to exit the app?'),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('No'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Yes'),
              ),
            ],
          ),
        ) ??
            false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            "Market News",
            style: TextStyle(color: Colors.white), // Set text color to white
          ),
          backgroundColor: const Color(0xFF041e3f),
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : ListView.builder(
          controller: _scrollController,
          itemCount: _news.length + (_isLoadingMore ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == _news.length) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(8.0),
                  child: CircularProgressIndicator(),
                ),
              );
            }

            final article = _news[index];
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              elevation: 5,
              color: Colors.white,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (article['urlToImage'] != null) // Check for image availability
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                      child: Image.network(
                        article['urlToImage'],
                        height: 200,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.broken_image, size: 100),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.newspaper, color: Color(0xFF037ab6)),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                article['title'] ?? "No Title",
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF037ab6),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          article['description'] ?? "No Description",
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.black87,
                            height: 1.4, // Improve readability
                          ),
                        ),
                        const SizedBox(height: 10),
                        GestureDetector(
                          onTap: () {
                            if (article['url'] != null) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => WebViewScreen(
                                    url: article['url']!,
                                    title: article['title'] ?? "News Article",
                                  ),
                                ),
                              );
                            }
                          },
                          child: const Text(
                            "Read More",
                            style: TextStyle(color: Colors.blue),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        bottomNavigationBar: const BottomNavBar(selectedIndex: 0), // Bottom navigation
        drawer: const CustomDrawer(), // Custom Drawer for navigation
      ),
    );
  }

  void _launchURL(String url) async {
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      print('Could not launch $url');
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}
