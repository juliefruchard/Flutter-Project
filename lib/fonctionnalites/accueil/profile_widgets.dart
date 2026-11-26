import 'package:flutter/material.dart';

import '../../donnees/pet_match_api.dart';

class ProfileLoadError extends StatelessWidget {
  const ProfileLoadError({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_outlined, color: colors.primary, size: 32),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onRetry, child: const Text('Réessayer')),
          ],
        ),
      ),
    );
  }
}

class AdopterProfileSheet extends StatelessWidget {
  const AdopterProfileSheet({
    super.key,
    required this.user,
    required this.onSignOut,
  });

  final AdopterAccount user;
  final Future<void> Function() onSignOut;

  @override
  Widget build(BuildContext context) {
    final questionnaire = user.questionnaire;
    final species = questionnaire.desiredSpecies
        .map(
          (item) => switch (item) {
            'chien' => 'Chien',
            'chat' => 'Chat',
            'lapin' => 'Lapin',
            'rongeur' => 'Rongeur',
            'peu importe' => 'Peu importe',
            _ => item,
          },
        )
        .join(', ');
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 22, 24, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Mon profil',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            ProfileDetail(label: 'Nom', value: user.name),
            ProfileDetail(label: 'E-mail', value: user.email),
            ProfileDetail(label: 'Identifiant du compte', value: user.id),
            const Divider(height: 28),
            Text(
              'Questionnaire d’adoption',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            ProfileDetail(label: 'Logement', value: questionnaire.housingType),
            ProfileDetail(
              label: 'Jardin ou extérieur',
              value: questionnaire.hasGarden ? 'Oui' : 'Non',
            ),
            ProfileDetail(
              label: 'Enfants au foyer',
              value: questionnaire.childrenAtHome ? 'Oui' : 'Non',
            ),
            ProfileDetail(
              label: 'Autres animaux',
              value: questionnaire.otherAnimals.isEmpty
                  ? 'Aucun renseigné'
                  : questionnaire.otherAnimals,
            ),
            ProfileDetail(
              label: 'Heures seul par jour',
              value: '${questionnaire.hoursAlone} h',
            ),
            ProfileDetail(label: 'Espèces recherchées', value: species),
            ProfileDetail(
              label: 'Expérience',
              value: questionnaire.experience.isEmpty
                  ? 'Aucune renseignée'
                  : questionnaire.experience,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () async {
                  Navigator.of(context).pop();
                  await onSignOut();
                },
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Se déconnecter'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileDetail extends StatelessWidget {
  const ProfileDetail({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 2),
          SelectableText(value),
        ],
      ),
    );
  }
}
