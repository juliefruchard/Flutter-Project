import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../app/pet_match_theme.dart';
import '../donnees/pet_match_api.dart';
import '../donnees/pet_profile.dart';
import '../fonctionnalites/accueil/animal_collection_widgets.dart';
import '../fonctionnalites/accueil/home_navigation.dart';
import '../fonctionnalites/accueil/pet_portrait.dart';
import '../fonctionnalites/accueil/pet_profile_widgets.dart';
import '../fonctionnalites/accueil/profile_widgets.dart';
import 'animal_organization_directory.dart';

class PetMatchHome extends StatefulWidget {
  const PetMatchHome({
    required this.api,
    required this.user,
    required this.onSignOut,
    super.key,
  });

  final PetMatchApi api;
  final AdopterAccount user;
  final Future<void> Function() onSignOut;

  @override
  State<PetMatchHome> createState() => _PetMatchHomeState();
}

class _PetMatchHomeState extends State<PetMatchHome> {
  String _kindFilter = 'Ma sélection';
  int _radiusKm = 25;
  int _deckIndex = 0;
  HomeSection _section = HomeSection.explore;
  bool _isDragging = false;
  bool _isAnimatingOut = false;
  Offset _dragOffset = Offset.zero;
  final Set<String> _favoriteIds = <String>{};
  final Set<String> _pendingFavoriteIds = <String>{};
  List<PetProfile> _profiles = [];
  bool _isLoadingProfiles = true;
  String? _profileError;

  List<PetProfile> get _nearbyProfiles => _profiles
      .where((profile) => profile.distanceKm <= _radiusKm)
      .toList(growable: false);

  List<PetProfile> get _filteredProfiles => _nearbyProfiles
      .where((profile) {
        return switch (_kindFilter) {
          'Ma sélection' => _matchesAdopterPreferences(profile),
          'Chiens' => profile.kind == PetKind.dog,
          'Chats' => profile.kind == PetKind.cat,
          'Lapins' => profile.kind == PetKind.rabbit,
          'Rongeurs' => profile.kind == PetKind.rodent,
          'Autres' => profile.kind == PetKind.other,
          _ => true,
        };
      })
      .toList(growable: false);

  bool _matchesAdopterPreferences(PetProfile profile) {
    final desiredSpecies = widget.user.questionnaire.desiredSpecies;
    if (desiredSpecies.contains('peu importe')) return true;
    final species = switch (profile.kind) {
      PetKind.dog => 'chien',
      PetKind.cat => 'chat',
      PetKind.rabbit => 'lapin',
      PetKind.rodent => 'rongeur',
      PetKind.other => 'autre',
    };
    return desiredSpecies.contains(species);
  }

  List<PetProfile> get _favoriteProfiles => _profiles
      .where((profile) => _favoriteIds.contains(profile.id))
      .toList(growable: false);

  Map<String, int> get _speciesCounts {
    final profiles = _nearbyProfiles;
    return {
      'Ma sélection': profiles.where(_matchesAdopterPreferences).length,
      'Tous': profiles.length,
      'Chiens': profiles.where((profile) => profile.kind == PetKind.dog).length,
      'Chats': profiles.where((profile) => profile.kind == PetKind.cat).length,
      'Lapins': profiles
          .where((profile) => profile.kind == PetKind.rabbit)
          .length,
      'Rongeurs': profiles
          .where((profile) => profile.kind == PetKind.rodent)
          .length,
      'Autres': profiles
          .where((profile) => profile.kind == PetKind.other)
          .length,
    };
  }

  @override
  void initState() {
    super.initState();
    _loadProfiles();
  }

  Future<void> _loadProfiles() async {
    setState(() {
      _isLoadingProfiles = true;
      _profileError = null;
    });
    try {
      final profiles = await widget.api.fetchAnimals();
      final favoriteIds = await widget.api.fetchFavoriteIds();
      if (mounted) {
        setState(() {
          _profiles = profiles;
          _favoriteIds
            ..clear()
            ..addAll(favoriteIds);
        });
      }
    } on Object catch (error) {
      if (mounted) setState(() => _profileError = error.toString());
    } finally {
      if (mounted) setState(() => _isLoadingProfiles = false);
    }
  }

  Future<void> _updateFavorite(
    PetProfile profile,
    bool isFavorite, {
    bool showSuccess = false,
  }) async {
    final wasFavorite = _favoriteIds.contains(profile.id);
    if (wasFavorite == isFavorite || _pendingFavoriteIds.contains(profile.id)) {
      return;
    }

    setState(() {
      _pendingFavoriteIds.add(profile.id);
      if (isFavorite) {
        _favoriteIds.add(profile.id);
      } else {
        _favoriteIds.remove(profile.id);
      }
    });

    try {
      await widget.api.setFavorite(profile.id, isFavorite: isFavorite);
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _pendingFavoriteIds.remove(profile.id);
        if (wasFavorite) {
          _favoriteIds.add(profile.id);
        } else {
          _favoriteIds.remove(profile.id);
        }
      });
      _showMessage('Le favori n’a pas pu être enregistré : $error');
      return;
    }

    if (!mounted) return;
    setState(() => _pendingFavoriteIds.remove(profile.id));
    if (showSuccess) {
      _showMessage(
        isFavorite
            ? '${profile.name} rejoint vos coups de cœur.'
            : '${profile.name} est retiré de vos coups de cœur.',
      );
    }
  }

  Future<void> _signOut() async {
    try {
      await widget.onSignOut();
    } on Object catch (error) {
      if (mounted) _showMessage('Déconnexion locale effectuée : $error');
    }
  }

  Future<void> _openProfile() => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: PetMatchColors.paper,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => AdopterProfileSheet(user: widget.user, onSignOut: _signOut),
  );

  void _selectKind(String kind) {
    setState(() {
      _kindFilter = kind;
      _deckIndex = 0;
      _dragOffset = Offset.zero;
    });
  }

  void _swipeCurrent(bool liked) {
    final profiles = _filteredProfiles;
    if (_isAnimatingOut || _deckIndex >= profiles.length) return;

    final profile = profiles[_deckIndex];
    setState(() {
      _isDragging = false;
      _isAnimatingOut = true;
      _dragOffset = Offset(liked ? 560 : -560, -24);
    });

    if (liked) {
      unawaited(_updateFavorite(profile, true, showSuccess: true));
    }

    Future<void>.delayed(const Duration(milliseconds: 230), () {
      if (!mounted) return;
      setState(() {
        _deckIndex++;
        _isAnimatingOut = false;
        _dragOffset = Offset.zero;
      });
    });
  }

  void _finishDrag() {
    if (_dragOffset.dx.abs() > 105) {
      _swipeCurrent(_dragOffset.dx > 0);
      return;
    }
    setState(() {
      _isDragging = false;
      _dragOffset = Offset.zero;
    });
  }

  Future<void> _openFilters() async {
    var radius = _radiusKm.toDouble();
    final selectedRadius = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: PetMatchColors.paper,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: PetMatchColors.line,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Affiner la recherche',
                  style: GoogleFonts.dmSerifDisplay(
                    fontSize: 29,
                    color: PetMatchColors.ink,
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Rayon de démonstration',
                        style: TextStyle(
                          color: PetMatchColors.ink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      '${radius.round()} km',
                      style: const TextStyle(
                        color: PetMatchColors.forest,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: radius,
                  min: 5,
                  max: 50,
                  divisions: 9,
                  label: '${radius.round()} km',
                  onChanged: (value) => setSheetState(() => radius = value),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () =>
                        Navigator.of(sheetContext).pop(radius.round()),
                    style: FilledButton.styleFrom(
                      backgroundColor: PetMatchColors.forest,
                      foregroundColor: PetMatchColors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text('Voir les profils'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (selectedRadius == null || !mounted) return;
    setState(() {
      _radiusKm = selectedRadius;
      _deckIndex = 0;
    });
  }

  Future<void> _openDetails(PetProfile profile) async {
    final isFavorite = _favoriteIds.contains(profile.id);
    final shelter = profile.shelter;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: PetMatchColors.paper,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: PetMatchColors.line,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: PetPortrait(
                    profile: profile,
                    width: double.infinity,
                    height: 230,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  '${profile.name}, ${profile.age}',
                  style: GoogleFonts.dmSerifDisplay(
                    fontSize: 30,
                    color: PetMatchColors.ink,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${profile.breed} · Démo à ${profile.distanceKm} km',
                  style: const TextStyle(color: PetMatchColors.muted),
                ),
                const SizedBox(height: 14),
                Text(
                  profile.description,
                  style: const TextStyle(
                    color: PetMatchColors.ink,
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: profile.traits
                      .map((trait) => TraitChip(label: trait))
                      .toList(),
                ),
                const SizedBox(height: 22),
                PetDetailSection(
                  title: 'Tempérament',
                  body: profile.temperament,
                ),
                PetDetailSection(title: 'Son histoire', body: profile.history),
                PetDetailSection(
                  title: 'Santé et suivi',
                  body: profile.healthNotes,
                ),
                PetDetailSection(
                  title: 'À savoir pour l’accueillir',
                  body: profile.compatibility.join('\n• '),
                  bulletPrefix: true,
                ),
                const SizedBox(height: 6),
                ShelterCard(
                  shelter: shelter,
                  onContact: () {
                    Navigator.of(sheetContext).pop();
                    _contactShelter(profile);
                  },
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      unawaited(
                        _updateFavorite(
                          profile,
                          !isFavorite,
                          showSuccess: true,
                        ),
                      );
                    },
                    icon: Icon(
                      isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                    ),
                    label: Text(
                      isFavorite
                          ? 'Retirer de mes coups de cœur'
                          : 'Ajouter à mes coups de cœur',
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: PetMatchColors.forest,
                      foregroundColor: PetMatchColors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _contactShelter(PetProfile profile) async {
    final shelter = profile.shelter;
    final message = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        var draft =
            'Bonjour, je souhaiterais en savoir plus sur ${profile.name} '
            'et les modalités d’une rencontre.';
        return StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: Text('Écrire à ${shelter.name}'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Messagerie de démonstration : aucun message ne sera réellement envoyé.',
                ),
                const SizedBox(height: 14),
                TextFormField(
                  autofocus: true,
                  minLines: 3,
                  maxLines: 5,
                  initialValue: draft,
                  onChanged: (value) => setDialogState(() => draft = value),
                  decoration: const InputDecoration(
                    labelText: 'Votre message',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('Annuler'),
              ),
              FilledButton.icon(
                onPressed: draft.trim().isEmpty
                    ? null
                    : () => Navigator.of(dialogContext).pop(draft.trim()),
                icon: const Icon(Icons.send_rounded, size: 18),
                label: const Text('Simuler l’envoi'),
              ),
            ],
          ),
        );
      },
    );
    if (message == null || !mounted) return;
    _showMessage(
      'Aucun message n’a été envoyé : la messagerie est une démonstration.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 800;
        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                HomeTopBar(
                  isMobile: isMobile,
                  selectedSection: _section,
                  favoriteCount: _favoriteIds.length,
                  onProfile: _openProfile,
                  onExplore: () =>
                      setState(() => _section = HomeSection.explore),
                  onAnimals: () =>
                      setState(() => _section = HomeSection.animals),
                  onFavorites: () =>
                      setState(() => _section = HomeSection.favorites),
                  onOrganizations: () =>
                      setState(() => _section = HomeSection.organizations),
                  onFilters: _openFilters,
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, viewport) {
                      if (isMobile &&
                          _section == HomeSection.explore &&
                          viewport.maxHeight > 8) {
                        const verticalPadding = 4.0;
                        return Padding(
                          padding: const EdgeInsets.fromLTRB(
                            18,
                            verticalPadding,
                            18,
                            verticalPadding,
                          ),
                          child: SizedBox(
                            height: viewport.maxHeight - verticalPadding * 2,
                            child: Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 1220,
                                ),
                                child: _buildExplore(
                                  true,
                                  viewport.maxHeight - verticalPadding * 2,
                                ),
                              ),
                            ),
                          ),
                        );
                      }

                      return SingleChildScrollView(
                        padding: EdgeInsets.fromLTRB(
                          isMobile ? 18 : 36,
                          isMobile ? 8 : 14,
                          isMobile ? 18 : 36,
                          28,
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1220),
                            child: switch (_section) {
                              HomeSection.explore => _buildExplore(
                                isMobile,
                                viewport.maxHeight,
                              ),
                              HomeSection.animals => _buildAnimals(isMobile),
                              HomeSection.favorites => _buildFavorites(
                                isMobile,
                              ),
                              HomeSection.organizations =>
                                const AnimalOrganizationDirectoryPage(),
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ),
                if (isMobile)
                  HomeBottomBar(
                    selectedSection: _section,
                    favoriteCount: _favoriteIds.length,
                    onExplore: () =>
                        setState(() => _section = HomeSection.explore),
                    onAnimals: () =>
                        setState(() => _section = HomeSection.animals),
                    onFavorites: () =>
                        setState(() => _section = HomeSection.favorites),
                    onOrganizations: () =>
                        setState(() => _section = HomeSection.organizations),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildExplore(bool isMobile, double viewportHeight) {
    if (_isLoadingProfiles) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_profileError != null) {
      return ProfileLoadError(message: _profileError!, onRetry: _loadProfiles);
    }
    final profiles = _filteredProfiles;
    final currentProfile = _deckIndex < profiles.length
        ? profiles[_deckIndex]
        : null;
    final compact = isMobile;
    final deckHeight = compact
        ? (viewportHeight - 260).clamp(190.0, 420.0)
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: compact ? 2 : 16),
        Text(
          'ADOPTION RESPONSABLE · PRÈS DE CHEZ VOUS',
          style: const TextStyle(
            color: PetMatchColors.muted,
            fontSize: 9,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.35,
          ),
        ),
        SizedBox(height: compact ? 3 : 7),
        if (compact)
          SizedBox(
            width: double.infinity,
            child: FittedBox(
              alignment: Alignment.centerLeft,
              fit: BoxFit.scaleDown,
              child: Text(
                'Une rencontre qui se prépare.',
                style: GoogleFonts.dmSerifDisplay(
                  color: PetMatchColors.ink,
                  fontSize: 32,
                  height: 1.05,
                ),
              ),
            ),
          )
        else
          Text(
            'Une rencontre qui se prépare.',
            style: GoogleFonts.dmSerifDisplay(
              color: PetMatchColors.ink,
              fontSize: 43,
              height: 1.08,
            ),
          ),
        SizedBox(height: compact ? 2 : 7),
        Text(
          'La bonne histoire commence au bon rythme.',
          style: TextStyle(
            color: PetMatchColors.muted,
            fontSize: compact ? 11 : 14,
          ),
        ),
        SizedBox(height: compact ? 6 : 26),
        AnimalFilterRow(
          selectedKind: _kindFilter,
          radiusKm: _radiusKm,
          compact: compact,
          counts: _speciesCounts,
          onKindSelected: _selectKind,
          onFilters: _openFilters,
        ),
        SizedBox(height: compact ? 6 : 22),
        if (isMobile)
          Column(
            children: [
              _buildDeck(
                currentProfile,
                isMobile,
                viewportHeight,
                cardHeightOverride: deckHeight,
              ),
              const SizedBox(height: 6),
              _buildActions(currentProfile, compact: true),
              const SizedBox(height: 6),
              _buildResponsibleNote(compact: true),
            ],
          )
        else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 6,
                child: Column(
                  children: [
                    _buildDeck(currentProfile, isMobile, viewportHeight),
                    const SizedBox(height: 18),
                    _buildActions(currentProfile),
                  ],
                ),
              ),
              const SizedBox(width: 58),
              Expanded(
                flex: 4,
                child: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: _buildSidePanel(),
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildDeck(
    PetProfile? currentProfile,
    bool isMobile,
    double viewportHeight, {
    double? cardHeightOverride,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardHeight =
            cardHeightOverride ??
            (constraints.maxWidth * 1.17).clamp(
              isMobile ? 390.0 : 450.0,
              isMobile ? 500.0 : 520.0,
            );
        final canStack =
            currentProfile != null && _deckIndex + 1 < _filteredProfiles.length;

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 510),
            child: SizedBox(
              height: cardHeight + 9,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  if (canStack)
                    Positioned(
                      left: 12,
                      right: 12,
                      top: 8,
                      bottom: 0,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: PetMatchColors.sage,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: PetMatchColors.forest.withValues(alpha: .08),
                          ),
                        ),
                      ),
                    ),
                  if (currentProfile == null)
                    Positioned.fill(
                      child: EmptyPetDeck(
                        onRestart: () => setState(() => _deckIndex = 0),
                      ),
                    )
                  else
                    Positioned.fill(
                      child: GestureDetector(
                        onHorizontalDragStart: (_) {
                          if (_isAnimatingOut) return;
                          setState(() => _isDragging = true);
                        },
                        onHorizontalDragUpdate: (details) {
                          if (_isAnimatingOut) return;
                          setState(() {
                            _dragOffset += Offset(
                              details.delta.dx,
                              details.delta.dy * .32,
                            );
                          });
                        },
                        onHorizontalDragEnd: (_) => _finishDrag(),
                        onHorizontalDragCancel: _finishDrag,
                        child: AnimatedContainer(
                          duration: _isDragging
                              ? Duration.zero
                              : const Duration(milliseconds: 230),
                          curve: Curves.easeOutCubic,
                          transformAlignment: Alignment.center,
                          transform: Matrix4.identity()
                            ..translateByDouble(
                              _dragOffset.dx,
                              _dragOffset.dy,
                              0,
                              1,
                            )
                            ..rotateZ((_dragOffset.dx / 1000).clamp(-.12, .12)),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              AdoptionPetCard(
                                profile: currentProfile,
                                onDetails: () => _openDetails(currentProfile),
                              ),
                              if (_dragOffset.dx.abs() > 34)
                                Positioned(
                                  top: 28,
                                  left: _dragOffset.dx > 0 ? 22 : null,
                                  right: _dragOffset.dx < 0 ? 22 : null,
                                  child: Transform.rotate(
                                    angle: _dragOffset.dx > 0 ? -.12 : .12,
                                    child: SwipeStamp(
                                      liked: _dragOffset.dx > 0,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildActions(PetProfile? currentProfile, {bool compact = false}) {
    final enabled = currentProfile != null && !_isAnimatingOut;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SwipeActionButton(
          tooltip: 'Voir le profil',
          icon: Icons.info_outline_rounded,
          size: compact ? 38 : 44,
          background: PetMatchColors.white,
          foreground: PetMatchColors.forest,
          onPressed: enabled ? () => _openDetails(currentProfile) : null,
        ),
        SizedBox(width: compact ? 10 : 18),
        SwipeActionButton(
          tooltip: 'Passer',
          icon: Icons.close_rounded,
          size: compact ? 50 : 58,
          background: PetMatchColors.white,
          foreground: PetMatchColors.coral,
          onPressed: enabled ? () => _swipeCurrent(false) : null,
        ),
        SizedBox(width: compact ? 10 : 18),
        SwipeActionButton(
          tooltip: 'Coup de cœur',
          icon: Icons.favorite_rounded,
          size: compact ? 58 : 68,
          background: PetMatchColors.forest,
          foreground: PetMatchColors.white,
          onPressed: enabled ? () => _swipeCurrent(true) : null,
        ),
      ],
    );
  }

  Widget _buildSidePanel() {
    final favorites = _favoriteProfiles;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(width: 42, height: 2, color: PetMatchColors.coral),
        const SizedBox(height: 18),
        Text(
          'UNE ADOPTION,\nÀ VOTRE RYTHME.',
          style: const TextStyle(
            color: PetMatchColors.muted,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'La rencontre\navant tout.',
          style: GoogleFonts.dmSerifDisplay(
            color: PetMatchColors.ink,
            fontSize: 31,
            height: 1.13,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Les profils de Découvrir sont des exemples. Consultez l’annuaire pour trouver des structures réelles et leurs annonces.',
          style: TextStyle(
            color: PetMatchColors.muted,
            fontSize: 13,
            height: 1.55,
          ),
        ),
        const SizedBox(height: 26),
        const Divider(color: PetMatchColors.line, height: 1),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: Text(
                'Vos coups de cœur',
                style: GoogleFonts.dmSerifDisplay(
                  fontSize: 22,
                  color: PetMatchColors.ink,
                ),
              ),
            ),
            Text(
              favorites.length.toString().padLeft(2, '0'),
              style: const TextStyle(
                color: PetMatchColors.coral,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (favorites.isEmpty)
          const EmptyFavoritesNote()
        else
          ...favorites
              .take(3)
              .map(
                (profile) => FavoriteRow(
                  profile: profile,
                  onRemove: () => _updateFavorite(profile, false),
                  onTap: () => _openDetails(profile),
                ),
              ),
        const SizedBox(height: 12),
        TextButton.icon(
          onPressed: () => setState(() => _section = HomeSection.favorites),
          icon: const Icon(Icons.arrow_forward_rounded, size: 16),
          label: const Text('Voir tous mes favoris'),
          style: TextButton.styleFrom(
            foregroundColor: PetMatchColors.forest,
            padding: EdgeInsets.zero,
          ),
        ),
        const SizedBox(height: 24),
        _buildResponsibleNote(),
      ],
    );
  }

  Widget _buildResponsibleNote({bool compact = false}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(compact ? 10 : 16),
      decoration: BoxDecoration(
        color: PetMatchColors.sage,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.volunteer_activism_outlined,
            color: PetMatchColors.forest,
            size: 19,
          ),
          SizedBox(width: compact ? 8 : 11),
          Expanded(
            child: Text(
              'Les favoris sont enregistrés dans votre compte. Cette démo ne contacte pas les associations.',
              style: TextStyle(
                color: PetMatchColors.ink,
                fontSize: compact ? 11 : 12,
                height: compact ? 1.25 : 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFavorites(bool isMobile) {
    final favorites = _favoriteProfiles;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Text(
          'VOTRE PETITE SÉLECTION',
          style: const TextStyle(
            color: PetMatchColors.muted,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.3,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Les belles histoires.',
          style: GoogleFonts.dmSerifDisplay(
            fontSize: isMobile ? 34 : 43,
            color: PetMatchColors.ink,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          favorites.isEmpty
              ? 'Les profils de démonstration que vous aimez apparaîtront ici.'
              : '${favorites.length} ${favorites.length == 1 ? 'profil de démonstration sélectionné' : 'profils de démonstration sélectionnés'}.',
          style: const TextStyle(color: PetMatchColors.muted, fontSize: 13),
        ),
        const SizedBox(height: 24),
        if (favorites.isEmpty)
          NoFavoritesView(
            onExplore: () => setState(() => _section = HomeSection.explore),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth < 550
                  ? 1
                  : constraints.maxWidth < 880
                  ? 2
                  : 3;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: favorites.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: 18,
                  mainAxisSpacing: 18,
                  mainAxisExtent: columns == 1 ? 340 : 370,
                ),
                itemBuilder: (context, index) {
                  final profile = favorites[index];
                  return FavoriteAnimalCard(
                    profile: profile,
                    onRemove: () => _updateFavorite(profile, false),
                    onDetails: () => _openDetails(profile),
                  );
                },
              );
            },
          ),
      ],
    );
  }

  Widget _buildAnimals(bool isMobile) {
    if (_isLoadingProfiles) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_profileError != null) {
      return ProfileLoadError(message: _profileError!, onRetry: _loadProfiles);
    }
    final profiles = _filteredProfiles;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        const Text(
          'NOS PROFILS DE DÉMONSTRATION',
          style: TextStyle(
            color: PetMatchColors.muted,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.3,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Les profils d’animaux.',
          style: GoogleFonts.dmSerifDisplay(
            fontSize: isMobile ? 34 : 43,
            color: PetMatchColors.ink,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          '${profiles.length} compagnon${profiles.length == 1 ? '' : 's'} à découvrir. Ces profils sont des exemples, pas des annonces d’adoption confirmées.',
          style: const TextStyle(
            color: PetMatchColors.muted,
            fontSize: 13,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 20),
        AnimalFilterRow(
          selectedKind: _kindFilter,
          radiusKm: _radiusKm,
          compact: isMobile,
          counts: _speciesCounts,
          onKindSelected: _selectKind,
          onFilters: _openFilters,
        ),
        const SizedBox(height: 18),
        if (profiles.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: PetMatchColors.sage,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'Aucun profil dans ce rayon avec ces filtres.',
              textAlign: TextAlign.center,
              style: TextStyle(color: PetMatchColors.muted),
            ),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth < 550
                  ? 1
                  : constraints.maxWidth < 880
                  ? 2
                  : 3;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: profiles.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  mainAxisExtent: columns == 1 ? 350 : 365,
                ),
                itemBuilder: (context, index) {
                  final profile = profiles[index];
                  final isFavorite = _favoriteIds.contains(profile.id);
                  return AnimalCard(
                    profile: profile,
                    isFavorite: isFavorite,
                    onFavorite: () => _updateFavorite(profile, !isFavorite),
                    onDetails: () => _openDetails(profile),
                  );
                },
              );
            },
          ),
      ],
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: PetMatchColors.forest,
        duration: const Duration(milliseconds: 1400),
      ),
    );
  }
}
