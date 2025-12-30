import 'package:flutter/material.dart';

class AboutUs extends StatefulWidget {
  const AboutUs({super.key});

  @override
  State<AboutUs> createState() => _AboutUsState();
}

class _AboutUsState extends State<AboutUs> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'About Us',
          style: TextStyle(color: Colors.white), // Set text color to white
        ),
        backgroundColor: const Color(0xFF041e3f),
        iconTheme: const IconThemeData(color: Colors.white), // Also makes back button white
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeaderImage(),
              SizedBox(height: 16),
              _buildSectionTitle('Our Story'),
              _buildSectionText(
                  'We are a team of passionate individuals dedicated to creating innovative solutions that make a difference. Our journey started in 2015, and since then, we have been committed to delivering excellence in everything we do.'),
              SizedBox(height: 16),
              _buildSectionTitle('Our Mission'),
              _buildSectionText(
                  'Our mission is to empower people through technology. We strive to create products that are not only useful but also easy to use, making technology accessible to everyone.'),
              SizedBox(height: 16),
              _buildSectionTitle('Our Team'),
              _buildTeamMember('Rajiv Chunawala', 'BCom, LLB, Certified Financial Planner', 'assets/daddy.jpg'),
              _buildTeamMember('Manan Mankad', 'BBA, AMFI Certified', 'assets/mananuncle.jpg'),
              SizedBox(height: 16),
              _buildSectionTitle('Our Services'),
              _buildServiceList(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderImage() {
    return Center(
      child: CircleAvatar(
        radius: 60,
        child: Image.asset(
          'assets/sam1.png',
          height: 200,
          width: double.infinity,
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: Colors.black,
      ),
    );
  }

  Widget _buildSectionText(String text) {
    return Text(
      text,
      style: TextStyle(fontSize: 16, height: 1.5),
    );
  }

  Widget _buildTeamMember(String name, String role, String imagePath) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 40,
            backgroundImage: AssetImage(imagePath),
            // Placeholder image or error handling if imagePath is invalid
            backgroundColor: Colors.grey, // Placeholder color
            foregroundImage: AssetImage('assets/image/placeholder_image.png'), // Placeholder image
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 4),
                Text(
                  role,
                  style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceList() {
    final services = [
      'Customized Financial Planning',
      'Mutual Funds Investment',
      'Tax Advisory',
      'Insurance Planning',
      'NRI Services',
      'Retirement Planning',
      'FD, Bond, PMS',
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: services.map((service) => _buildServiceItem(service)).toList(),
    );
  }

  Widget _buildServiceItem(String service) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(Icons.check, color: Colors.black),
          SizedBox(width: 8),
          Text(
            service,
            style: TextStyle(fontSize: 16),
          ),
        ],
      ),
    );
  }
}