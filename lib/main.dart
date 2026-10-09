import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  runApp(const PetMatchApp());
}

class PetMatchApp extends StatelessWidget {
  const PetMatchApp({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: PetMatchColors.forest,
      surface: PetMatchColors.paper,
      brightness: Brightness.light,
    ).copyWith(
      primary: PetMatchColors.forest,
      secondary: PetMatchColors.coral,
    );

    return MaterialApp(
      title: 'Pet’Match',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: colorScheme,
        scaffoldBackgroundColor: PetMatchColors.paper,
        textTheme: GoogleFonts.dmSansTextTheme(),
      ),
      home: const PetMatchHome(),
    );
  }
}

class PetMatchColors {
  static const paper = Color(0xFFF7F4EC);
  static const forest = Color(0xFF204E42);
  static const deepForest = Color(0xFF183C33);
  static const ink = Color(0xFF243D35);
  static const muted = Color(0xFF78857E);
  static const line = Color(0xFFE5E2D8);
  static const sage = Color(0xFFE6ECE3);
  static const coral = Color(0xFFC96F57);
  static const butter = Color(0xFFE5C47C);
  static const white = Color(0xFFFFFEFA);
}

enum PetKind { dog, cat }

class PetProfile {
  const PetProfile({
    required this.id,
    required this.name,
    required this.breed,
    required this.age,
    required this.distanceKm,
    required this.kind,
    required this.photo,
    required this.description,
    required this.traits,
  });

  final String id;
  final String name;
  final String breed;
  final String age;
  final int distanceKm;
  final PetKind kind;
  final String photo;
  final String description;
  final List<String> traits;
}

const _profiles = <PetProfile>[
  PetProfile(
    id: 'oslo',
    name: 'Oslo',
    breed: 'Golden retriever',
    age: '2 ans',
    distanceKm: 4,
    kind: PetKind.dog,
    photo: 'assets/animals/oslo.jpg',
    description:
        'Oslo adore les longues balades, les feuilles qui craquent et les gens qui prennent le temps. Il cherche un foyer doux où partager le quotidien.',
    traits: ['Joueur', 'Sociable', 'Balades'],
  ),
  PetProfile(
    id: 'moka',
    name: 'Moka',
    breed: 'Beagle',
    age: '3 ans',
    distanceKm: 9,
    kind: PetKind.dog,
    photo: 'assets/animals/nougat.jpg',
    description:
        'Curieux et très attachant, Moka suit son nez partout. Il sera heureux auprès de personnes qui aiment explorer les chemins du quartier.',
    traits: ['Curieux', 'Gourmand', 'Affectueux'],
  ),
  PetProfile(
    id: 'luna-rio',
    name: 'Luna & Rio',
    breed: 'Duo inséparable',
    age: '2 et 4 ans',
    distanceKm: 14,
    kind: PetKind.dog,
    photo: 'assets/animals/tao.jpg',
    description:
        'Ces deux compagnons ont grandi ensemble et cherchent une famille prête à les accueillir tous les deux. Leur activité préférée : courir puis dormir côte à côte.',
    traits: ['À adopter ensemble', 'Complices', 'Enjoués'],
  ),
  PetProfile(
    id: 'pixel',
    name: 'Pixel',
    breed: 'Européen',
    age: '2 ans',
    distanceKm: 6,
    kind: PetKind.cat,
    photo: 'assets/animals/pixel.jpg',
    description:
        'Pixel est un grand observateur qui vient volontiers chercher une caresse quand il se sent en confiance. Un coin de fenêtre lui suffit pour refaire le monde.',
    traits: ['Calme', 'Câlin', 'Vie en intérieur'],
  ),
  PetProfile(
    id: 'nala',
    name: 'Nala',
    breed: 'Européen',
    age: '1 an',
    distanceKm: 21,
    kind: PetKind.cat,
    photo: 'assets/animals/nala.jpg',
    description:
        'Nala est une jeune chatte vive et curieuse. Elle aime jouer, puis s’installer tout près de ses humains pour une longue sieste.',
    traits: ['Curieuse', 'Joueuse', 'Douce'],
  ),
];

class PetMatchHome extends StatefulWidget {
  const PetMatchHome({super.key});

  @override
  State<PetMatchHome> createState() => _PetMatchHomeState();
}

class _PetMatchHomeState extends State<PetMatchHome> {
  String _kindFilter = 'Tous';
  int _radiusKm = 25;
  int _deckIndex = 0;
  bool _showFavorites = false;
  bool _isDragging = false;
  bool _isAnimatingOut = false;
  Offset _dragOffset = Offset.zero;
  final Set<String> _favoriteIds = <String>{};

  List<PetProfile> get _nearbyProfiles => _profiles
      .where((profile) => profile.distanceKm <= _radiusKm)
      .toList(growable: false);

  List<PetProfile> get _filteredProfiles => _nearbyProfiles
      .where((profile) {
        if (_kindFilter == 'Chiens') return profile.kind == PetKind.dog;
        if (_kindFilter == 'Chats') return profile.kind == PetKind.cat;
        return true;
      })
      .toList(growable: false);

  List<PetProfile> get _favoriteProfiles => _profiles
      .where((profile) => _favoriteIds.contains(profile.id))
      .toList(growable: false);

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
      if (liked) _favoriteIds.add(profile.id);
    });

    if (liked) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${profile.name} rejoint vos coups de cœur.'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: PetMatchColors.forest,
          duration: const Duration(milliseconds: 1400),
        ),
      );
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
                        'Autour de Paris',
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
                    onPressed: () => Navigator.of(sheetContext)
                        .pop(radius.round()),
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
                  child: Image.asset(
                    profile.photo,
                    width: double.infinity,
                    height: 230,
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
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
                  '${profile.breed} · Paris à ${profile.distanceKm} km',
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
                      .map((trait) => _TraitChip(label: trait))
                      .toList(),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      if (_favoriteIds.contains(profile.id)) {
                        _swipeCurrent(false);
                      } else {
                        setState(() => _favoriteIds.add(profile.id));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              '${profile.name} rejoint vos coups de cœur.',
                            ),
                            behavior: SnackBarBehavior.floating,
                            backgroundColor: PetMatchColors.forest,
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.favorite_border_rounded),
                    label: const Text('Ajouter à mes coups de cœur'),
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

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 800;
        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                _TopBar(
                  isMobile: isMobile,
                  showFavorites: _showFavorites,
                  favoriteCount: _favoriteIds.length,
                  onExplore: () => setState(() => _showFavorites = false),
                  onFavorites: () => setState(() => _showFavorites = true),
                  onFilters: _openFilters,
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, viewport) => SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        isMobile ? 18 : 36,
                        isMobile ? 8 : 14,
                        isMobile ? 18 : 36,
                        28,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1220),
                          child: _showFavorites
                              ? _buildFavorites(isMobile)
                              : _buildExplore(
                                  isMobile,
                                  viewport.maxHeight,
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (isMobile)
                  _BottomBar(
                    showFavorites: _showFavorites,
                    favoriteCount: _favoriteIds.length,
                    onExplore: () => setState(() => _showFavorites = false),
                    onFavorites: () => setState(() => _showFavorites = true),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildExplore(bool isMobile, double viewportHeight) {
    final profiles = _filteredProfiles;
    final currentProfile = _deckIndex < profiles.length
        ? profiles[_deckIndex]
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: isMobile ? 8 : 16),
        Text(
          'ADOPTION RESPONSABLE · PRÈS DE CHEZ VOUS',
          style: const TextStyle(
            color: PetMatchColors.muted,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.35,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          'Une rencontre qui se prépare.',
          style: GoogleFonts.dmSerifDisplay(
            color: PetMatchColors.ink,
            fontSize: isMobile ? 32 : 43,
            height: 1.08,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          'La bonne histoire commence au bon rythme.',
          style: TextStyle(
            color: PetMatchColors.muted,
            fontSize: isMobile ? 12 : 14,
          ),
        ),
        SizedBox(height: isMobile ? 20 : 26),
        _FilterRow(
          selectedKind: _kindFilter,
          radiusKm: _radiusKm,
          counts: {
            'Tous': _nearbyProfiles.length,
            'Chiens': _nearbyProfiles
                .where((profile) => profile.kind == PetKind.dog)
                .length,
            'Chats': _nearbyProfiles
                .where((profile) => profile.kind == PetKind.cat)
                .length,
          },
          onKindSelected: _selectKind,
          onFilters: _openFilters,
        ),
        SizedBox(height: isMobile ? 18 : 22),
        if (isMobile)
          Column(
            children: [
              _buildDeck(currentProfile, isMobile, viewportHeight),
              const SizedBox(height: 18),
              _buildActions(currentProfile),
              const SizedBox(height: 18),
              _buildResponsibleNote(),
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
    double viewportHeight,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardHeight = (constraints.maxWidth * 1.17).clamp(
          isMobile ? 390.0 : 450.0,
          isMobile ? 500.0 : 520.0,
        );
        final canStack = currentProfile != null &&
            _deckIndex + 1 < _filteredProfiles.length;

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
                      child: _EmptyDeck(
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
                            ..rotateZ(
                              (_dragOffset.dx / 1000).clamp(-.12, .12),
                            ),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              _PetCard(
                                profile: currentProfile,
                                onDetails: () =>
                                    _openDetails(currentProfile),
                              ),
                              if (_dragOffset.dx.abs() > 34)
                                Positioned(
                                  top: 28,
                                  left: _dragOffset.dx > 0 ? 22 : null,
                                  right: _dragOffset.dx < 0 ? 22 : null,
                                  child: Transform.rotate(
                                    angle: _dragOffset.dx > 0 ? -.12 : .12,
                                    child: _SwipeStamp(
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

  Widget _buildActions(PetProfile? currentProfile) {
    final enabled = currentProfile != null && !_isAnimatingOut;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _RoundAction(
          tooltip: 'Voir le profil',
          icon: Icons.info_outline_rounded,
          size: 44,
          background: PetMatchColors.white,
          foreground: PetMatchColors.forest,
          onPressed: enabled ? () => _openDetails(currentProfile) : null,
        ),
        const SizedBox(width: 18),
        _RoundAction(
          tooltip: 'Passer',
          icon: Icons.close_rounded,
          size: 58,
          background: PetMatchColors.white,
          foreground: PetMatchColors.coral,
          onPressed: enabled ? () => _swipeCurrent(false) : null,
        ),
        const SizedBox(width: 18),
        _RoundAction(
          tooltip: 'Coup de cœur',
          icon: Icons.favorite_rounded,
          size: 68,
          background: PetMatchColors.forest,
          foreground: PetMatchColors.white,
          onPressed: enabled ? () => _swipeCurrent(true) : null,
        ),
        const SizedBox(width: 18),
        _RoundAction(
          tooltip: 'À revoir plus tard',
          icon: Icons.bookmark_border_rounded,
          size: 44,
          background: PetMatchColors.white,
          foreground: PetMatchColors.butter,
          onPressed: enabled
              ? () => _showMessage('Profil gardé pour plus tard.')
              : null,
        ),
      ],
    );
  }

  Widget _buildSidePanel() {
    final favorites = _favoriteProfiles;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 42,
          height: 2,
          color: PetMatchColors.coral,
        ),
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
          'Chaque profil est suivi par une association locale, pour que votre histoire commence dans de bonnes conditions.',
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
          const _EmptyFavoritesNote()
        else
          ...favorites.take(3).map(
                (profile) => _FavoriteRow(
                  profile: profile,
                  onRemove: () => setState(
                    () => _favoriteIds.remove(profile.id),
                  ),
                  onTap: () => _openDetails(profile),
                ),
              ),
        const SizedBox(height: 12),
        TextButton.icon(
          onPressed: () => setState(() => _showFavorites = true),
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

  Widget _buildResponsibleNote() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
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
          const SizedBox(width: 11),
          const Expanded(
            child: Text(
              'Un coup de cœur ouvre la conversation avec l’association qui accompagne l’animal.',
              style: TextStyle(
                color: PetMatchColors.ink,
                fontSize: 12,
                height: 1.45,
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
              ? 'Les profils qui vous touchent apparaîtront ici.'
              : '${favorites.length} ${favorites.length == 1 ? 'profil vous attend' : 'profils vous attendent'} près de Paris.',
          style: const TextStyle(color: PetMatchColors.muted, fontSize: 13),
        ),
        const SizedBox(height: 24),
        if (favorites.isEmpty)
          _NoFavorites(
            onExplore: () => setState(() => _showFavorites = false),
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
                  return _FavoriteTile(
                    profile: profile,
                    onRemove: () => setState(
                      () => _favoriteIds.remove(profile.id),
                    ),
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

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.isMobile,
    required this.showFavorites,
    required this.favoriteCount,
    required this.onExplore,
    required this.onFavorites,
    required this.onFilters,
  });

  final bool isMobile;
  final bool showFavorites;
  final int favoriteCount;
  final VoidCallback onExplore;
  final VoidCallback onFavorites;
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
                const _Wordmark(),
                if (!isMobile) ...[
                  const SizedBox(width: 50),
                  _HeaderLink(
                    label: 'Découvrir',
                    selected: !showFavorites,
                    onTap: onExplore,
                  ),
                  const SizedBox(width: 26),
                  _HeaderLink(
                    label: 'Mes coups de cœur',
                    selected: showFavorites,
                    count: favoriteCount,
                    onTap: onFavorites,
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
                        'Paris et alentours',
                        style: TextStyle(
                          color: PetMatchColors.muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                const SizedBox(width: 12),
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

class _Wordmark extends StatelessWidget {
  const _Wordmark();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(
          width: 31,
          height: 31,
          child: CustomPaint(painter: _LoopMarkPainter(PetMatchColors.forest)),
        ),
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

class _LoopMarkPainter extends CustomPainter {
  const _LoopMarkPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(size.width * .14, size.height * .51)
      ..cubicTo(
        size.width * .14,
        size.height * .14,
        size.width * .50,
        size.height * .15,
        size.width * .59,
        size.height * .49,
      )
      ..cubicTo(
        size.width * .68,
        size.height * .84,
        size.width * .92,
        size.height * .81,
        size.width * .89,
        size.height * .49,
      )
      ..cubicTo(
        size.width * .86,
        size.height * .16,
        size.width * .52,
        size.height * .18,
        size.width * .43,
        size.height * .51,
      )
      ..cubicTo(
        size.width * .34,
        size.height * .84,
        size.width * .10,
        size.height * .82,
        size.width * .14,
        size.height * .51,
      );
    canvas.drawPath(path, paint);
    canvas.drawCircle(
      Offset(size.width * .23, size.height * .77),
      size.width * .055,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _LoopMarkPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _HeaderLink extends StatelessWidget {
  const _HeaderLink({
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

class _FilterRow extends StatelessWidget {
  const _FilterRow({
    required this.selectedKind,
    required this.radiusKm,
    required this.counts,
    required this.onKindSelected,
    required this.onFilters,
  });

  final String selectedKind;
  final int radiusKm;
  final Map<String, int> counts;
  final ValueChanged<String> onKindSelected;
  final VoidCallback onFilters;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final kind in const ['Tous', 'Chiens', 'Chats'])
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
        const SizedBox(width: 5),
        TextButton.icon(
          onPressed: onFilters,
          icon: const Icon(Icons.place_outlined, size: 16),
          label: Text('Paris · $radiusKm km'),
          style: TextButton.styleFrom(
            foregroundColor: PetMatchColors.muted,
            textStyle: const TextStyle(fontSize: 12),
            padding: const EdgeInsets.symmetric(horizontal: 8),
          ),
        ),
      ],
    );
  }
}

class _PetCard extends StatelessWidget {
  const _PetCard({required this.profile, required this.onDetails});

  final PetProfile profile;
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            profile.photo,
            fit: BoxFit.cover,
            alignment: Alignment.center,
            semanticLabel: 'Portrait de ${profile.name}',
          ),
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
                    'SUIVI PAR UNE ASSOCIATION',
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
                      'Paris · ${profile.distanceKm} km',
                      style: const TextStyle(
                        color: PetMatchColors.white,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 7,
                  runSpacing: 6,
                  children: profile.traits
                      .take(3)
                      .map((trait) => _DarkTraitChip(label: trait))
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

class _DarkTraitChip extends StatelessWidget {
  const _DarkTraitChip({required this.label});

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

class _TraitChip extends StatelessWidget {
  const _TraitChip({required this.label});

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

class _RoundAction extends StatelessWidget {
  const _RoundAction({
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

class _SwipeStamp extends StatelessWidget {
  const _SwipeStamp({required this.liked});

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

class _EmptyDeck extends StatelessWidget {
  const _EmptyDeck({required this.onRestart});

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
          const SizedBox(
            width: 48,
            height: 48,
            child: CustomPaint(painter: _LoopMarkPainter(PetMatchColors.forest)),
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

class _EmptyFavoritesNote extends StatelessWidget {
  const _EmptyFavoritesNote();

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

class _FavoriteRow extends StatelessWidget {
  const _FavoriteRow({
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
              child: Image.asset(
                profile.photo,
                width: 48,
                height: 48,
                fit: BoxFit.cover,
              ),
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

class _NoFavorites extends StatelessWidget {
  const _NoFavorites({required this.onExplore});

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

class _FavoriteTile extends StatelessWidget {
  const _FavoriteTile({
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
                  Image.asset(profile.photo, fit: BoxFit.cover),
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

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.showFavorites,
    required this.favoriteCount,
    required this.onExplore,
    required this.onFavorites,
  });

  final bool showFavorites;
  final int favoriteCount;
  final VoidCallback onExplore;
  final VoidCallback onFavorites;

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
          _BottomBarItem(
            icon: Icons.explore_outlined,
            selectedIcon: Icons.explore_rounded,
            label: 'Découvrir',
            selected: !showFavorites,
            onTap: onExplore,
          ),
          _BottomBarItem(
            icon: Icons.favorite_border_rounded,
            selectedIcon: Icons.favorite_rounded,
            label: 'Favoris',
            count: favoriteCount,
            selected: showFavorites,
            onTap: onFavorites,
          ),
        ],
      ),
    );
  }
}

class _BottomBarItem extends StatelessWidget {
  const _BottomBarItem({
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

