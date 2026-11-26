import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../app/pet_match_theme.dart';
import '../../donnees/pet_profile.dart';
import 'pet_portrait.dart';

class AdoptionPetCard extends StatelessWidget {
  const AdoptionPetCard({
    super.key,
    required this.profile,
    required this.onDetails,
  });

  final PetProfile profile;
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Stack(
        fit: StackFit.expand,
        children: [
          PetPortrait(profile: profile),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0, .36, 1],
                colors: [
                  Color(0x080D2119),
                  Color(0x000D2119),
                  Color(0xE611211B),
                ],
              ),
            ),
          ),
          Positioned(
            top: 16,
            left: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: PetMatchColors.white.withValues(alpha: .94),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.verified_rounded,
                    color: PetMatchColors.forest,
                    size: 14,
                  ),
                  SizedBox(width: 5),
                  Text(
                    'PROFIL DE DÉMONSTRATION',
                    style: TextStyle(
                      color: PetMatchColors.forest,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      letterSpacing: .65,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 12,
            right: 12,
            child: IconButton(
              tooltip: 'En savoir plus sur ${profile.name}',
              onPressed: onDetails,
              icon: const Icon(Icons.info_outline_rounded, size: 20),
              style: IconButton.styleFrom(
                backgroundColor: PetMatchColors.white.withValues(alpha: .94),
                foregroundColor: PetMatchColors.forest,
                fixedSize: const Size(40, 40),
              ),
            ),
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 19,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Text(
                        profile.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.dmSerifDisplay(
                          color: PetMatchColors.white,
                          fontSize: 34,
                          height: 1.08,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      profile.age,
                      style: const TextStyle(
                        color: PetMatchColors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  profile.breed,
                  style: const TextStyle(
                    color: Color(0xFFF0EEE6),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 9),
                Row(
                  children: [
                    const Icon(
                      Icons.place_outlined,
                      size: 15,
                      color: Color(0xFFE4C789),
                    ),
                    const SizedBox(width: 3),
                    Text(
                      'Démo · ${profile.distanceKm} km',
                      style: const TextStyle(
                        color: PetMatchColors.white,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ShelterLabel(shelter: profile.shelter, onDarkBackground: true),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 7,
                  runSpacing: 6,
                  children: profile.traits
                      .take(3)
                      .map((trait) => DarkTraitChip(label: trait))
                      .toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DarkTraitChip extends StatelessWidget {
  const DarkTraitChip({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: PetMatchColors.white.withValues(alpha: .18),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: PetMatchColors.white.withValues(alpha: .28)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: PetMatchColors.white,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class ShelterLabel extends StatelessWidget {
  const ShelterLabel({
    super.key,
    required this.shelter,
    this.onDarkBackground = false,
  });

  final AdoptionShelter shelter;
  final bool onDarkBackground;

  @override
  Widget build(BuildContext context) {
    final color = onDarkBackground
        ? PetMatchColors.white
        : PetMatchColors.muted;
    return Row(
      children: [
        Icon(Icons.home_work_outlined, size: 13, color: color),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            shelter.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 4),
        Icon(Icons.star_rounded, size: 13, color: PetMatchColors.butter),
        Text(
          shelter.rating.toStringAsFixed(1),
          style: TextStyle(color: color, fontSize: 10),
        ),
      ],
    );
  }
}

class PetDetailSection extends StatelessWidget {
  const PetDetailSection({
    super.key,
    required this.title,
    required this.body,
    this.bulletPrefix = false,
  });

  final String title;
  final String body;
  final bool bulletPrefix;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: PetMatchColors.ink,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            bulletPrefix ? '• $body' : body,
            style: const TextStyle(color: PetMatchColors.muted, height: 1.5),
          ),
        ],
      ),
    );
  }
}

class ShelterCard extends StatelessWidget {
  const ShelterCard({
    super.key,
    required this.shelter,
    required this.onContact,
  });

  final AdoptionShelter shelter;
  final VoidCallback onContact;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: PetMatchColors.sage,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'SON REFUGE · PROFIL DE DÉMONSTRATION',
            style: TextStyle(
              color: PetMatchColors.muted,
              fontSize: 9,
              fontWeight: FontWeight.w700,
              letterSpacing: .8,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.home_work_rounded, color: PetMatchColors.forest),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  shelter.name,
                  style: GoogleFonts.dmSerifDisplay(
                    color: PetMatchColors.ink,
                    fontSize: 20,
                  ),
                ),
              ),
              const Icon(Icons.star_rounded, color: PetMatchColors.butter),
              Text(
                '${shelter.rating.toStringAsFixed(1)} (${shelter.reviewCount})',
                style: const TextStyle(
                  color: PetMatchColors.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            '${shelter.city} · ${shelter.responseTime}',
            style: const TextStyle(color: PetMatchColors.muted, fontSize: 11),
          ),
          const SizedBox(height: 10),
          Text(
            'Avis de l’équipe : « ${shelter.staffNote} »',
            style: const TextStyle(
              color: PetMatchColors.ink,
              height: 1.45,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onContact,
              icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
              label: const Text('Écrire au refuge'),
              style: FilledButton.styleFrom(
                backgroundColor: PetMatchColors.forest,
                foregroundColor: PetMatchColors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class TraitChip extends StatelessWidget {
  const TraitChip({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: PetMatchColors.sage,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: PetMatchColors.forest,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class SwipeActionButton extends StatelessWidget {
  const SwipeActionButton({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.size,
    required this.background,
    required this.foreground,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final double size;
  final Color background;
  final Color foreground;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: background,
        shape: const CircleBorder(),
        elevation: size > 60 ? 3 : 1,
        shadowColor: PetMatchColors.forest.withValues(alpha: .12),
        child: SizedBox.square(
          dimension: size,
          child: IconButton(
            onPressed: onPressed,
            tooltip: tooltip,
            icon: Icon(icon, size: size > 60 ? 28 : 23),
            color: foreground,
            style: IconButton.styleFrom(
              shape: const CircleBorder(),
              foregroundColor: foreground,
              disabledForegroundColor: foreground.withValues(alpha: .3),
            ),
          ),
        ),
      ),
    );
  }
}

class SwipeStamp extends StatelessWidget {
  const SwipeStamp({super.key, required this.liked});

  final bool liked;

  @override
  Widget build(BuildContext context) {
    final color = liked ? PetMatchColors.butter : PetMatchColors.coral;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
      decoration: BoxDecoration(
        border: Border.all(color: color, width: 2.5),
        borderRadius: BorderRadius.circular(5),
        color: PetMatchColors.deepForest.withValues(alpha: .68),
      ),
      child: Text(
        liked ? 'COUP DE CŒUR' : 'ON CONTINUE',
        style: TextStyle(
          color: color,
          fontSize: 13,
          fontWeight: FontWeight.w800,
          letterSpacing: 1,
        ),
      ),
    );
  }
}

class EmptyPetDeck extends StatelessWidget {
  const EmptyPetDeck({super.key, required this.onRestart});

  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: PetMatchColors.sage,
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.pets_rounded,
            size: 48,
            color: PetMatchColors.forest,
          ),
          const SizedBox(height: 18),
          Text(
            'C’est tout pour aujourd’hui.',
            textAlign: TextAlign.center,
            style: GoogleFonts.dmSerifDisplay(
              fontSize: 27,
              color: PetMatchColors.ink,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'De nouveaux compagnons arrivent bientôt près de chez vous.',
            textAlign: TextAlign.center,
            style: TextStyle(color: PetMatchColors.muted, height: 1.5),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: onRestart,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Revoir les profils'),
            style: OutlinedButton.styleFrom(
              foregroundColor: PetMatchColors.forest,
              side: const BorderSide(color: PetMatchColors.forest),
            ),
          ),
        ],
      ),
    );
  }
}
