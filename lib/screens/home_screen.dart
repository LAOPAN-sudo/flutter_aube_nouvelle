import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Image.asset('assets/images/UAUBEN.png', height: 50),
        backgroundColor: const Color.fromARGB(255, 99, 33, 153),
        foregroundColor: const Color.fromARGB(255, 179, 176, 176),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF7F7FB), Color(0xFFE8E8F5)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            // permet de scroller si contenu long
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 24),

                  // Texte d’accueil
                  Text(
                    'Bienvenue',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Gérez vos cours et votre emploi du temps',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyLarge?.copyWith(color: Colors.grey[600]),
                  ),

                  const SizedBox(height: 32),

                  // Menu principal
                  GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    physics:
                        const NeverScrollableScrollPhysics(), // évite conflit scroll
                    shrinkWrap: true, // adapte la taille au contenu
                    children: [
                      _buildMenuCard(
                        context,
                        icon: Icons.school,
                        title: 'Cours',
                        color: Colors.blue,
                        onTap: () => Navigator.pushNamed(context, '/courses'),
                      ),
                      _buildMenuCard(
                        context,
                        icon: Icons.schedule,
                        title: 'Emploi du temps',
                        color: Colors.green,
                        onTap: () => Navigator.pushNamed(context, '/schedule'),
                      ),
                      _buildMenuCard(
                        context,
                        icon: Icons.person,
                        title: 'Enseignants',
                        color: Colors.orange,
                        onTap: () => Navigator.pushNamed(context, '/teachers'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMenuCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.all(8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 32, color: color),
              ),
              Flexible(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
