import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../app/pet_match_theme.dart';

enum HomeSection { explore, animals, favorites, organizations }

class HomeTopBar extends StatelessWidget {
  const HomeTopBar({
    super.key,
    required this.isMobile,
    required this.selectedSection,
    required this.favoriteCount,
    required this.onProfile,
    required this.onExplore,
    required this.onAnimals,
    required this.onFavorites,
    required this.onOrganizations,
    required this.onFilters,
  });

  final bool isMobile;
  final HomeSection selectedSection;
  final int favoriteCount;
  final VoidCallback onProfile;
  final VoidCallback onExplore;
  final VoidCallback onAnimals;
  final VoidCallback onFavorites;
  final VoidCallback onOrganizations;
  final VoidCallback onFilters;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: PetMatchColors.line)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1290),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 18 : 36,
              vertical: 13,
            ),
            child: Row(
              children: [
                const PetMatchWordmark(),
                if (!isMobile) ...[
                  const SizedBox(width: 50),
                  HomeHeaderLink(
                    label: 'Découvrir',
                    selected: selectedSection == HomeSection.explore,
                    onTap: onExplore,
                  ),
                  const SizedBox(width: 26),
                  HomeHeaderLink(
                    label: 'Animaux',
                    selected: selectedSection == HomeSection.animals,
                    onTap: onAnimals,
                  ),
                  const SizedBox(width: 20),
                  HomeHeaderLink(
                    label: 'Mes coups de cœur',
                    selected: selectedSection == HomeSection.favorites,
                    count: favoriteCount,
                    onTap: onFavorites,
                  ),
                  const SizedBox(width: 26),
                  HomeHeaderLink(
                    label: 'Associations',
                    selected: selectedSection == HomeSection.organizations,
                    onTap: onOrganizations,
                  ),
                ],
                const Spacer(),
                if (!isMobile)
                  const Row(
                    children: [
                      Icon(
                        Icons.place_outlined,
                        size: 17,
                        color: PetMatchColors.muted,
                      ),
                      SizedBox(width: 5),
                      Text(
                        'Profils de démonstration',
                        style: TextStyle(
                          color: PetMatchColors.muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                const SizedBox(width: 12),
                IconButton(
                  tooltip: 'Mon profil',
                  onPressed: onProfile,
                  icon: const Icon(Icons.account_circle_outlined),
                ),
                IconButton(
                  tooltip: 'Affiner la recherche',
                  onPressed: onFilters,
                  icon: const Icon(Icons.tune_rounded),
                  style: IconButton.styleFrom(
                    foregroundColor: PetMatchColors.forest,
                    backgroundColor: PetMatchColors.sage,
                    fixedSize: const Size(40, 40),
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

class PetMatchWordmark extends StatelessWidget {
  const PetMatchWordmark({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.pets_rounded, size: 31, color: PetMatchColors.forest),
        const SizedBox(width: 7),
        Text(
          'Pet’Match',
          style: GoogleFonts.dmSerifDisplay(
            color: PetMatchColors.forest,
            fontSize: 23,
            height: 1,
          ),
        ),
      ],
    );
  }
}

class HomeHeaderLink extends StatelessWidget {
  const HomeHeaderLink({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.count,
  });

  final String label;
  final bool selected;
  final int? count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                color: selected ? PetMatchColors.forest : PetMatchColors.muted,
                fontSize: 13,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
            if (count != null && count! > 0) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: PetMatchColors.sage,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  '$count',
                  style: const TextStyle(
                    color: PetMatchColors.forest,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class AnimalFilterRow extends StatelessWidget {
  const AnimalFilterRow({
    super.key,
    required this.selectedKind,
    required this.radiusKm,
    required this.counts,
    required this.onKindSelected,
    required this.onFilters,
    this.compact = false,
  });

  final String selectedKind;
  final int radiusKm;
  final Map<String, int> counts;
  final ValueChanged<String> onKindSelected;
  final VoidCallback onFilters;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final kind in const [
          'Ma sélection',
          'Tous',
          'Chiens',
          'Chats',
          'Lapins',
          'Rongeurs',
          'Autres',
        ])
          ChoiceChip(
            label: Text('${kind == 'Tous' ? 'Tout' : kind}  ${counts[kind]}'),
            selected: selectedKind == kind,
            onSelected: (_) => onKindSelected(kind),
            showCheckmark: false,
            labelStyle: TextStyle(
              color: selectedKind == kind
                  ? PetMatchColors.white
                  : PetMatchColors.ink,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
            backgroundColor: PetMatchColors.white,
            selectedColor: PetMatchColors.forest,
            side: BorderSide(
              color: selectedKind == kind
                  ? PetMatchColors.forest
                  : PetMatchColors.line,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 5),
          ),
        if (!compact) ...[
          const SizedBox(width: 5),
          TextButton.icon(
            onPressed: onFilters,
            icon: const Icon(Icons.place_outlined, size: 16),
            label: Text('Démo · $radiusKm km'),
            style: TextButton.styleFrom(
              foregroundColor: PetMatchColors.muted,
              textStyle: const TextStyle(fontSize: 12),
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
          ),
        ],
      ],
    );
  }
}

class HomeBottomBar extends StatelessWidget {
  const HomeBottomBar({
    super.key,
    required this.selectedSection,
    required this.favoriteCount,
    required this.onExplore,
    required this.onAnimals,
    required this.onFavorites,
    required this.onOrganizations,
  });

  final HomeSection selectedSection;
  final int favoriteCount;
  final VoidCallback onExplore;
  final VoidCallback onAnimals;
  final VoidCallback onFavorites;
  final VoidCallback onOrganizations;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 66,
      decoration: const BoxDecoration(
        color: PetMatchColors.paper,
        border: Border(top: BorderSide(color: PetMatchColors.line)),
      ),
      child: Row(
        children: [
          HomeBottomBarItem(
            icon: Icons.explore_outlined,
            selectedIcon: Icons.explore_rounded,
            label: 'Découvrir',
            selected: selectedSection == HomeSection.explore,
            onTap: onExplore,
          ),
          HomeBottomBarItem(
            icon: Icons.pets_outlined,
            selectedIcon: Icons.pets_rounded,
            label: 'Animaux',
            selected: selectedSection == HomeSection.animals,
            onTap: onAnimals,
          ),
          HomeBottomBarItem(
            icon: Icons.favorite_border_rounded,
            selectedIcon: Icons.favorite_rounded,
            label: 'Favoris',
            count: favoriteCount,
            selected: selectedSection == HomeSection.favorites,
            onTap: onFavorites,
          ),
          HomeBottomBarItem(
            icon: Icons.volunteer_activism_outlined,
            selectedIcon: Icons.volunteer_activism_rounded,
            label: 'Associations',
            selected: selectedSection == HomeSection.organizations,
            onTap: onOrganizations,
          ),
        ],
      ),
    );
  }
}

class HomeBottomBarItem extends StatelessWidget {
  const HomeBottomBarItem({
    super.key,
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.count = 0,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? PetMatchColors.forest : PetMatchColors.muted;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(selected ? selectedIcon : icon, size: 21, color: color),
                if (count > 0)
                  Positioned(
                    right: -9,
                    top: -6,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: PetMatchColors.coral,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '$count',
                        style: const TextStyle(
                          color: PetMatchColors.white,
                          fontSize: 8,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 10,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
