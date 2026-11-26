import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../app/pet_match_theme.dart';
import '../../donnees/pet_profile.dart';
import 'pet_portrait.dart';
import 'pet_profile_widgets.dart';

class EmptyFavoritesNote extends StatelessWidget {
  const EmptyFavoritesNote({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: PetMatchColors.line)),
      ),
      child: const Row(
        children: [
          Icon(Icons.favorite_border_rounded, color: PetMatchColors.coral),
          SizedBox(width: 11),
          Expanded(
            child: Text(
              'Les animaux qui vous touchent apparaîtront ici.',
              style: TextStyle(
                color: PetMatchColors.muted,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class FavoriteRow extends StatelessWidget {
  const FavoriteRow({
    super.key,
    required this.profile,
    required this.onRemove,
    required this.onTap,
  });

  final PetProfile profile;
  final VoidCallback onRemove;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: PetPortrait(profile: profile, width: 48, height: 48),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    profile.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: PetMatchColors.ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${profile.breed} · ${profile.distanceKm} km',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: PetMatchColors.muted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Retirer ${profile.name} des favoris',
              onPressed: onRemove,
              icon: const Icon(Icons.favorite_rounded, size: 18),
              color: PetMatchColors.coral,
            ),
          ],
        ),
      ),
    );
  }
}

class NoFavoritesView extends StatelessWidget {
  const NoFavoritesView({super.key, required this.onExplore});

  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 52),
      decoration: BoxDecoration(
        color: PetMatchColors.sage,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.favorite_border_rounded,
            size: 34,
            color: PetMatchColors.coral,
          ),
          const SizedBox(height: 13),
          Text(
            'Il y a sûrement un regard qui vous attend.',
            textAlign: TextAlign.center,
            style: GoogleFonts.dmSerifDisplay(
              color: PetMatchColors.ink,
              fontSize: 25,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Parcourez les profils et gardez ceux qui vous ressemblent.',
            textAlign: TextAlign.center,
            style: TextStyle(color: PetMatchColors.muted),
          ),
          const SizedBox(height: 17),
          FilledButton.icon(
            onPressed: onExplore,
            icon: const Icon(Icons.pets_rounded, size: 18),
            label: const Text('Découvrir les animaux'),
            style: FilledButton.styleFrom(
              backgroundColor: PetMatchColors.forest,
              foregroundColor: PetMatchColors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class FavoriteAnimalCard extends StatelessWidget {
  const FavoriteAnimalCard({
    super.key,
    required this.profile,
    required this.onRemove,
    required this.onDetails,
  });

  final PetProfile profile;
  final VoidCallback onRemove;
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: PetMatchColors.white,
      borderRadius: BorderRadius.circular(10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onDetails,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  PetPortrait(profile: profile),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: IconButton(
                      tooltip: 'Retirer ${profile.name} des favoris',
                      onPressed: onRemove,
                      icon: const Icon(Icons.favorite_rounded),
                      style: IconButton.styleFrom(
                        backgroundColor: PetMatchColors.white.withValues(
                          alpha: .95,
                        ),
                        foregroundColor: PetMatchColors.coral,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile.name,
                          style: GoogleFonts.dmSerifDisplay(
                            color: PetMatchColors.ink,
                            fontSize: 21,
                          ),
                        ),
                        Text(
                          '${profile.breed} · ${profile.age}',
                          style: const TextStyle(
                            color: PetMatchColors.muted,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(height: 4),
                        ShelterLabel(shelter: profile.shelter),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Ouvrir le profil de ${profile.name}',
                    onPressed: onDetails,
                    icon: const Icon(Icons.arrow_forward_rounded),
                    color: PetMatchColors.forest,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AnimalCard extends StatelessWidget {
  const AnimalCard({
    super.key,
    required this.profile,
    required this.isFavorite,
    required this.onFavorite,
    required this.onDetails,
  });

  final PetProfile profile;
  final bool isFavorite;
  final VoidCallback onFavorite;
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: PetMatchColors.white,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onDetails,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  PetPortrait(profile: profile),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: IconButton(
                      tooltip: isFavorite
                          ? 'Retirer ${profile.name} des coups de cœur'
                          : 'Ajouter ${profile.name} aux coups de cœur',
                      onPressed: onFavorite,
                      icon: Icon(
                        isFavorite
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                      ),
                      style: IconButton.styleFrom(
                        backgroundColor: PetMatchColors.white.withValues(
                          alpha: .95,
                        ),
                        foregroundColor: PetMatchColors.coral,
                      ),
                    ),
                  ),
                  Positioned(
                    left: 11,
                    bottom: 11,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: PetMatchColors.white.withValues(alpha: .95),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        switch (profile.kind) {
                          PetKind.dog => 'CHIEN',
                          PetKind.cat => 'CHAT',
                          PetKind.rabbit => 'LAPIN',
                          PetKind.rodent => 'RONGEUR',
                          PetKind.other => 'AUTRE',
                        },
                        style: const TextStyle(
                          color: PetMatchColors.forest,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          letterSpacing: .7,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 12, 13),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${profile.name} · ${profile.age}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.dmSerifDisplay(
                            color: PetMatchColors.ink,
                            fontSize: 21,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${profile.breed} · Démo ${profile.distanceKm} km',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: PetMatchColors.muted,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(height: 4),
                        ShelterLabel(shelter: profile.shelter),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Voir le profil de ${profile.name}',
                    onPressed: onDetails,
                    icon: const Icon(Icons.arrow_forward_rounded),
                    color: PetMatchColors.forest,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
