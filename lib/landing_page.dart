import 'package:flutter/material.dart';
import 'core/theme.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FlowlyTheme.darkBg,
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildNav(context),
            _buildHero(context),
            _buildFeatures(),
            _buildPricing(context),
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildNav(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final isDesktop = constraints.maxWidth > 700;
      return Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 24, vertical: 16),
        color: FlowlyTheme.darkSurface,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
          Row(children: [
            Container(
              width: 10, height: 10,
              decoration: const BoxDecoration(
                color: FlowlyTheme.blue,
                shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
            const Text('Flowly', style: TextStyle(
              fontSize: 20, fontWeight: FontWeight.w500,
              color: FlowlyTheme.blue)),
          ]),
          if (isDesktop) Row(children: [
            _navLink('Fonctionnalités'),
            const SizedBox(width: 24),
            _navLink('Tarifs'),
            const SizedBox(width: 24),
            _navLink('À propos'),
          ]),
          Row(children: [
            OutlinedButton(
              onPressed: () =>
                Navigator.pushNamed(context, '/login'),
              style: OutlinedButton.styleFrom(
                foregroundColor: FlowlyTheme.blueLight,
                side: const BorderSide(
                  color: FlowlyTheme.darkBorder, width: 0.5),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 8),
              ),
              child: const Text('Se connecter',
                style: TextStyle(fontSize: 13)),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () =>
                Navigator.pushNamed(context, '/register'),
              style: ElevatedButton.styleFrom(
                backgroundColor: FlowlyTheme.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 8),
              ),
              child: const Text('Essai gratuit',
                style: TextStyle(fontSize: 13)),
            ),
          ]),
        ]),
      );
    });
  }

  Widget _buildHero(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: 64, horizontal: 24),
      color: FlowlyTheme.darkBg,
      child: Column(children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: FlowlyTheme.blueDim,
            border: Border.all(
              color: const Color(0xFF1A3A5C), width: 0.5),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Text(
            'Fait pour les freelances & équipes tech',
            style: TextStyle(fontSize: 12,
              color: FlowlyTheme.blueLight)),
        ),
        const SizedBox(height: 24),
        const Text('Gérez vos projets.\nLivrez sans stress.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 36,
            fontWeight: FontWeight.w500,
            color: FlowlyTheme.darkText, height: 1.3)),
        const SizedBox(height: 16),
        const Text(
          'Flowly connecte designers, développeurs et chefs'
          ' de projet dans un seul espace fluide.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 15,
            color: FlowlyTheme.darkTextSub, height: 1.6)),
        const SizedBox(height: 32),
        Wrap(
          spacing: 16, runSpacing: 12,
          alignment: WrapAlignment.center,
          children: [
          ElevatedButton(
            onPressed: () =>
              Navigator.pushNamed(context, '/register'),
            style: ElevatedButton.styleFrom(
              backgroundColor: FlowlyTheme.blue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 24, vertical: 14),
            ),
            child: const Text('Commencer gratuitement'),
          ),
          OutlinedButton(
            onPressed: () {},
            style: OutlinedButton.styleFrom(
              foregroundColor: FlowlyTheme.darkTextSub,
              side: const BorderSide(
                color: FlowlyTheme.darkBorder, width: 0.5),
              padding: const EdgeInsets.symmetric(
                horizontal: 24, vertical: 14),
            ),
            child: const Text('Voir la démo'),
          ),
        ]),
      ]),
    );
  }

  Widget _buildFeatures() {
    final features = [
      {'icon': Icons.view_kanban_outlined,
        'title': 'Tableau Kanban',
        'desc': 'Visualisez le flux de travail en temps réel.'},
      {'icon': Icons.timer_outlined,
        'title': 'Suivi du temps',
        'desc': 'Mesurez le temps par tâche pour facturer avec précision.'},
      {'icon': Icons.description_outlined,
        'title': 'Rapports clients',
        'desc': 'Générez un rapport d\'avancement en un clic.'},
      {'icon': Icons.folder_outlined,
        'title': 'Assets centralisés',
        'desc': 'Figma, GitHub, Drive au même endroit.'},
      {'icon': Icons.people_outline,
        'title': 'Portail client',
        'desc': 'Partagez l\'avancement sans exposer votre espace.'},
      {'icon': Icons.notifications_outlined,
        'title': 'Notifications ciblées',
        'desc': 'Chaque membre reçoit uniquement ce qui le concerne.'},
    ];

    return Container(
      color: FlowlyTheme.darkSurface,
      padding: const EdgeInsets.symmetric(
        vertical: 64, horizontal: 24),
      child: Column(children: [
        const Text('Tout ce dont votre équipe a besoin',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 28,
            fontWeight: FontWeight.w500,
            color: FlowlyTheme.darkText)),
        const SizedBox(height: 8),
        const Text(
          'Un hub unique pour designers, développeurs et managers.',
          textAlign: TextAlign.center,
          style: TextStyle(color: FlowlyTheme.darkTextSub)),
        const SizedBox(height: 40),
        LayoutBuilder(builder: (context, constraints) {
          final cols = constraints.maxWidth > 700 ? 3 : 1;
          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate:
              SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: cols,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: cols == 3 ? 1.8 : 5.0,
              ),
            itemCount: features.length,
            itemBuilder: (_, i) => Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: FlowlyTheme.darkCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: FlowlyTheme.darkBorder, width: 0.5),
              ),
              child: Row(children: [
                Icon(features[i]['icon'] as IconData,
                  color: FlowlyTheme.blueLight, size: 24),
                const SizedBox(width: 16),
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                  Text(features[i]['title'] as String,
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 13,
                      color: FlowlyTheme.darkText)),
                  const SizedBox(height: 2),
                  Text(features[i]['desc'] as String,
                    style: const TextStyle(fontSize: 12,
                      color: FlowlyTheme.darkTextSub)),
                ])),
              ]),
            ),
          );
        }),
      ]),
    );
  }

  Widget _buildPricing(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 64, horizontal: 24),
      color: FlowlyTheme.darkBg,
      child: Column(children: [
        const Text('Tarifs simples et transparents',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 28,
            fontWeight: FontWeight.w500,
            color: FlowlyTheme.darkText)),
        const SizedBox(height: 8),
        const Text(
          'Commencez gratuitement. Évoluez quand vous êtes prêt.',
          textAlign: TextAlign.center,
          style: TextStyle(color: FlowlyTheme.darkTextSub)),
        const SizedBox(height: 40),
        LayoutBuilder(builder: (context, constraints) {
          final isDesktop = constraints.maxWidth > 700;
          final cards = [
            _pricingCard('Gratuit', '0', 'FCFA', false,
              ['3 projets', '5 membres',
                'Kanban de base', 'Portail client'],
              context),
            _pricingCard('Pro', '5 000', 'FCFA/mois', true,
              ['Projets illimités', '20 membres',
                'Suivi du temps', 'Rapports PDF', 'GitHub'],
              context),
            _pricingCard('Agence', '15 000', 'FCFA/mois', false,
              ['Tout en Pro', 'Membres illimités',
                'Multi-workspaces', 'Support prioritaire'],
              context),
          ];
          if (isDesktop) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
              Expanded(child: cards[0]),
              const SizedBox(width: 16),
              Expanded(child: cards[1]),
              const SizedBox(width: 16),
              Expanded(child: cards[2]),
            ]);
          }
          return Column(children: [
            cards[0], const SizedBox(height: 16),
            cards[1], const SizedBox(height: 16),
            cards[2],
          ]);
        }),
      ]),
    );
  }

  Widget _pricingCard(String plan, String price,
      String period, bool featured,
      List<String> features, BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: FlowlyTheme.darkSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: featured
            ? FlowlyTheme.blue : FlowlyTheme.darkBorder,
          width: featured ? 2 : 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
        if (featured)
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10, vertical: 3),
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: FlowlyTheme.blueDim,
              border: Border.all(
                color: const Color(0xFF1A3A5C), width: 0.5),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text('Le plus populaire',
              style: TextStyle(fontSize: 11,
                color: FlowlyTheme.blueLight)),
          ),
        Text(plan, style: const TextStyle(
          fontWeight: FontWeight.w500, fontSize: 16,
          color: FlowlyTheme.darkText)),
        const SizedBox(height: 8),
        Text(price, style: const TextStyle(
          fontSize: 28, fontWeight: FontWeight.w500,
          color: FlowlyTheme.blueLight)),
        Text(period, style: const TextStyle(
          fontSize: 12, color: FlowlyTheme.darkTextSub)),
        const SizedBox(height: 16),
        ...features.map((f) => Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(children: [
            const Icon(Icons.check, size: 14,
              color: FlowlyTheme.blueLight),
            const SizedBox(width: 6),
            Expanded(child: Text(f, style: const TextStyle(
              fontSize: 13,
              color: FlowlyTheme.darkTextSub))),
          ]),
        )),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: featured
            ? ElevatedButton(
                onPressed: () => Navigator.pushNamed(
                  context, '/register'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: FlowlyTheme.blue,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Choisir Pro'),
              )
            : OutlinedButton(
                onPressed: () => Navigator.pushNamed(
                  context, '/register'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: FlowlyTheme.darkTextSub,
                  side: const BorderSide(
                    color: FlowlyTheme.darkBorder,
                    width: 0.5),
                ),
                child: Text(plan == 'Gratuit'
                  ? 'Démarrer' : 'Nous contacter'),
              ),
        ),
      ]),
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.all(24),
      color: FlowlyTheme.darkSurface,
      child: const Center(
        child: Text(
          'Flowly — Fait avec soin pour les équipes tech'
          ' d\'Afrique et d\'ailleurs · contact@flowly.io',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12,
            color: FlowlyTheme.darkTextSub),
        ),
      ),
    );
  }

  Widget _navLink(String label) {
    return Text(label, style: const TextStyle(
      color: FlowlyTheme.darkTextSub, fontSize: 14));
  }
}