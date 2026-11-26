import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import '../donnees/pet_match_api.dart';

class AnimalOrganization {
  const AnimalOrganization({
    required this.siren,
    required this.name,
    required this.address,
    required this.city,
    required this.postalCode,
    required this.isAssociation,
  });

  final String siren;
  final String name;
  final String address;
  final String city;
  final String postalCode;
  final bool isAssociation;

  factory AnimalOrganization.fromJson(Map<String, dynamic> json) {
    return AnimalOrganization(
      siren: json['siren'] as String? ?? '',
      name: json['name'] as String? ?? 'Structure sans nom',
      address: json['address'] as String? ?? '',
      city: json['city'] as String? ?? '',
      postalCode: json['postalCode'] as String? ?? '',
      isAssociation: json['isAssociation'] == true,
    );
  }

  Uri get officialRecordUri =>
      Uri.https('annuaire-entreprises.data.gouv.fr', '/entreprise/$siren');

  Uri get adoptionSearchUri => Uri.https('www.google.com', '/search', {
    'q': '"$name" animaux à adopter',
  });
}

class OrganizationSearchResults {
  const OrganizationSearchResults({
    required this.organizations,
    required this.hasMore,
  });

  final List<AnimalOrganization> organizations;
  final bool hasMore;
}

class AnimalOrganizationDirectoryApi {
  AnimalOrganizationDirectoryApi({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = baseUrl ?? PetMatchApi.defaultBaseUrl;

  final http.Client _client;
  final String _baseUrl;

  Future<OrganizationSearchResults> search({
    String query = '',
    int page = 1,
  }) async {
    final uri = Uri.parse(
      '$_baseUrl/api/organizations/search',
    ).replace(queryParameters: {'q': query.trim(), 'page': '$page'});
    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      final decodedError = jsonDecode(response.body);
      final message = decodedError is Map<String, dynamic>
          ? decodedError['error']?.toString()
          : null;
      throw http.ClientException(
        message ?? 'L’API a répondu avec le statut ${response.statusCode}.',
        uri,
      );
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic> ||
        decoded['organizations'] is! List<dynamic>) {
      throw const FormatException('Réponse invalide du backend.');
    }

    final organizations = <AnimalOrganization>[];
    for (final item in decoded['organizations'] as List<dynamic>) {
      if (item is Map<String, dynamic>) {
        organizations.add(AnimalOrganization.fromJson(item));
      }
    }
    return OrganizationSearchResults(
      organizations: organizations,
      hasMore: decoded['hasMore'] == true,
    );
  }

  void close() => _client.close();
}

class AnimalOrganizationDirectoryPage extends StatefulWidget {
  const AnimalOrganizationDirectoryPage({super.key});

  @override
  State<AnimalOrganizationDirectoryPage> createState() =>
      _AnimalOrganizationDirectoryPageState();
}

class _AnimalOrganizationDirectoryPageState
    extends State<AnimalOrganizationDirectoryPage> {
  final _api = AnimalOrganizationDirectoryApi();
  final _queryController = TextEditingController();
  final _organizations = <AnimalOrganization>[];
  int _page = 1;
  bool _hasMore = false;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _load(reset: true);
  }

  @override
  void dispose() {
    _api.close();
    _queryController.dispose();
    super.dispose();
  }

  Future<void> _search() => _load(reset: true);

  Future<void> _load({required bool reset}) async {
    if (_isLoading) return;
    final requestedPage = reset ? 1 : _page + 1;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      if (reset) {
        _organizations.clear();
        _hasMore = false;
      }
    });

    try {
      final result = await _api.search(
        query: _queryController.text,
        page: requestedPage,
      );
      if (!mounted) return;
      setState(() {
        final existingIds = _organizations.map((item) => item.siren).toSet();
        _organizations.addAll(
          result.organizations.where((item) => existingIds.add(item.siren)),
        );
        _page = requestedPage;
        _hasMore = result.hasMore;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'La recherche a échoué : $error';
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _openLink(Uri uri) async {
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible d’ouvrir ce lien sur cet appareil.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Text(
          'ANNUAIRE NATIONAL',
          style: TextStyle(
            color: colors.onSurfaceVariant,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.3,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Les refuges et associations.',
          style: GoogleFonts.dmSerifDisplay(
            color: colors.onSurface,
            fontSize: 36,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Recherche nationale dans l’annuaire public des entreprises. '
          'Les résultats dépendent des noms déclarés et ne constituent pas '
          'une liste exhaustive de refuges.',
          style: TextStyle(color: colors.onSurfaceVariant, height: 1.45),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _queryController,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _search(),
                decoration: InputDecoration(
                  hintText: 'Ex. refuge animal, SPA, chenil…',
                  prefixIcon: const Icon(Icons.search_rounded),
                  filled: true,
                  fillColor: colors.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: colors.outlineVariant),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: colors.outlineVariant),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              tooltip: 'Rechercher dans toute la France',
              onPressed: _isLoading ? null : _search,
              icon: const Icon(Icons.search_rounded),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (_isLoading && _organizations.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 48),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_errorMessage != null)
          _DirectoryMessage(
            icon: Icons.cloud_off_outlined,
            message: _errorMessage!,
            actionLabel: 'Réessayer',
            onAction: () => _load(reset: true),
          )
        else if (_organizations.isEmpty)
          const _DirectoryMessage(
            icon: Icons.search_off_rounded,
            message: 'Aucune structure trouvée. Essaie un autre terme.',
          )
        else ...[
          Text(
            '${_organizations.length} structure${_organizations.length == 1 ? '' : 's'} affichée${_organizations.length == 1 ? '' : 's'}',
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          ..._organizations.map(
            (organization) => _OrganizationCard(
              organization: organization,
              onOfficialRecord: () => _openLink(organization.officialRecordUri),
              onAdoptionSearch: () => _openLink(organization.adoptionSearchUri),
            ),
          ),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_hasMore)
            Center(
              child: OutlinedButton(
                onPressed: () => _load(reset: false),
                child: const Text('Charger plus de structures'),
              ),
            ),
        ],
        const SizedBox(height: 12),
        Text(
          'Source : API Recherche d’entreprises (data.gouv.fr). '
          'Les annonces sont consultées sur des sites tiers et ne sont pas '
          'synchronisées par cette application.',
          style: TextStyle(color: colors.onSurfaceVariant, fontSize: 11),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

class _OrganizationCard extends StatelessWidget {
  const _OrganizationCard({
    required this.organization,
    required this.onOfficialRecord,
    required this.onAdoptionSearch,
  });

  final AnimalOrganization organization;
  final VoidCallback onOfficialRecord;
  final VoidCallback onAdoptionSearch;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final location = [
      organization.postalCode,
      organization.city,
    ].where((part) => part.isNotEmpty).join(' ');
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      color: colors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.pets_rounded, color: colors.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    organization.name,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: colors.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 7),
            Text(
              organization.isAssociation
                  ? 'Association enregistrée'
                  : 'Structure enregistrée',
              style: TextStyle(
                color: colors.primary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 9),
            Text(
              [
                if (organization.address.isNotEmpty) organization.address,
                if (location.isNotEmpty) location,
                'SIREN ${organization.siren}',
              ].join('\n'),
              style: TextStyle(
                color: colors.onSurfaceVariant,
                height: 1.45,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: onOfficialRecord,
                  icon: const Icon(Icons.verified_outlined, size: 17),
                  label: const Text('Fiche officielle'),
                ),
                FilledButton.tonalIcon(
                  onPressed: onAdoptionSearch,
                  icon: const Icon(Icons.open_in_new_rounded, size: 17),
                  label: const Text('Chercher ses annonces'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DirectoryMessage extends StatelessWidget {
  const _DirectoryMessage({
    required this.icon,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: colors.primary, size: 30),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: colors.onSurfaceVariant),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}
