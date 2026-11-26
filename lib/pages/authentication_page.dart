import 'package:flutter/material.dart';

import '../donnees/pet_match_api.dart';

class AuthenticationPage extends StatefulWidget {
  const AuthenticationPage({
    required this.api,
    required this.onAuthenticated,
    super.key,
  });

  final PetMatchApi api;
  final ValueChanged<PetMatchSession> onAuthenticated;

  @override
  State<AuthenticationPage> createState() => _AuthenticationPageState();
}

class _AuthenticationPageState extends State<AuthenticationPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _otherAnimalsController = TextEditingController();
  final _experienceController = TextEditingController();
  final _desiredSpecies = <String>{'chien', 'chat'};
  String _housingType = 'appartement';
  int _hoursAlone = 4;
  bool _hasGarden = false;
  bool _childrenAtHome = false;
  bool _consent = false;
  bool _hasChosenAuthenticationMethod = false;
  bool _isRegistering = true;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _otherAnimalsController.dispose();
    _experienceController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_isRegistering && _desiredSpecies.isEmpty) {
      setState(() => _errorMessage = 'Choisis au moins une espèce.');
      return;
    }
    if (_isRegistering && !_consent) {
      setState(
        () => _errorMessage = 'Confirme l’enregistrement de tes réponses.',
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    try {
      final session = _isRegistering
          ? await widget.api.register(
              name: _nameController.text.trim(),
              email: _emailController.text.trim(),
              password: _passwordController.text,
              questionnaire: AdoptionQuestionnaire(
                housingType: _housingType,
                hasGarden: _hasGarden,
                childrenAtHome: _childrenAtHome,
                otherAnimals: _otherAnimalsController.text.trim(),
                hoursAlone: _hoursAlone,
                desiredSpecies: _desiredSpecies.toList(growable: false),
                experience: _experienceController.text.trim(),
                privacyConsent: _consent,
              ),
            )
          : await widget.api.login(
              email: _emailController.text.trim(),
              password: _passwordController.text,
            );
      if (mounted) widget.onAuthenticated(session);
    } on Object catch (error) {
      if (mounted) setState(() => _errorMessage = error.toString());
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    if (!_hasChosenAuthenticationMethod) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Icon(
                          Icons.pets_rounded,
                          size: 38,
                          color: colors.primary,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Pet’Match',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Bienvenue ! Choisis comment continuer.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: colors.onSurfaceVariant),
                        ),
                        const SizedBox(height: 24),
                        FilledButton.icon(
                          onPressed: () => setState(() {
                            _isRegistering = false;
                            _hasChosenAuthenticationMethod = true;
                          }),
                          icon: const Icon(Icons.login_rounded),
                          label: const Text('Se connecter'),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: () => setState(() {
                            _isRegistering = true;
                            _hasChosenAuthenticationMethod = true;
                          }),
                          icon: const Icon(Icons.person_add_alt_1_rounded),
                          label: const Text('Créer un compte'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Icon(
                          Icons.pets_rounded,
                          size: 38,
                          color: colors.primary,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Pet’Match',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _isRegistering
                              ? 'Crée ton compte et réponds à quelques questions pour préparer une adoption adaptée.'
                              : 'Connecte-toi pour retrouver les profils et ton compte.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: colors.onSurfaceVariant),
                        ),
                        const SizedBox(height: 24),
                        if (_isRegistering) ...[
                          TextFormField(
                            controller: _nameController,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Prénom et nom',
                              border: OutlineInputBorder(),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().length < 2) {
                                return 'Saisis ton nom.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                        ],
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          autocorrect: false,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Adresse e-mail',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null ||
                                !RegExp(
                                  r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                                ).hasMatch(value.trim())) {
                              return 'Saisis une adresse e-mail valide.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: true,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _submit(),
                          decoration: InputDecoration(
                            labelText: 'Mot de passe',
                            helperText: _isRegistering
                                ? '10 caractères minimum'
                                : null,
                            border: const OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null ||
                                value.length < (_isRegistering ? 10 : 1)) {
                              return _isRegistering
                                  ? 'Choisis au moins 10 caractères.'
                                  : 'Saisis ton mot de passe.';
                            }
                            if (value.length > 72) {
                              return 'Le mot de passe doit faire au plus 72 caractères.';
                            }
                            return null;
                          },
                        ),
                        if (_isRegistering) ...[
                          const SizedBox(height: 24),
                          Text(
                            'Questionnaire d’adoption',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            initialValue: _housingType,
                            decoration: const InputDecoration(
                              labelText: 'Type de logement',
                              border: OutlineInputBorder(),
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'appartement',
                                child: Text('Appartement'),
                              ),
                              DropdownMenuItem(
                                value: 'maison',
                                child: Text('Maison'),
                              ),
                              DropdownMenuItem(
                                value: 'autre',
                                child: Text('Autre'),
                              ),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _housingType = value);
                              }
                            },
                          ),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('J’ai un jardin ou un extérieur'),
                            value: _hasGarden,
                            onChanged: (value) =>
                                setState(() => _hasGarden = value),
                          ),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Des enfants vivent au foyer'),
                            value: _childrenAtHome,
                            onChanged: (value) =>
                                setState(() => _childrenAtHome = value),
                          ),
                          TextFormField(
                            controller: _otherAnimalsController,
                            maxLength: 500,
                            decoration: const InputDecoration(
                              labelText: 'Autres animaux au foyer (facultatif)',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<int>(
                            initialValue: _hoursAlone,
                            decoration: const InputDecoration(
                              labelText: 'Heures seul par jour en moyenne',
                              border: OutlineInputBorder(),
                            ),
                            items: const [0, 2, 4, 6, 8, 10, 12, 16]
                                .map(
                                  (hours) => DropdownMenuItem(
                                    value: hours,
                                    child: Text('$hours h'),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _hoursAlone = value);
                              }
                            },
                          ),
                          const SizedBox(height: 18),
                          Text(
                            'Espèces qui t’intéressent',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            children: [
                              for (final (species, label) in const [
                                ('chien', 'Chien'),
                                ('chat', 'Chat'),
                                ('lapin', 'Lapin'),
                                ('rongeur', 'Rongeur'),
                                ('peu importe', 'Peu importe'),
                              ])
                                FilterChip(
                                  label: Text(label),
                                  selected: _desiredSpecies.contains(species),
                                  onSelected: (selected) {
                                    setState(() {
                                      if (species == 'peu importe') {
                                        _desiredSpecies
                                          ..clear()
                                          ..add(species);
                                      } else {
                                        _desiredSpecies.remove('peu importe');
                                        if (selected) {
                                          _desiredSpecies.add(species);
                                        } else {
                                          _desiredSpecies.remove(species);
                                        }
                                      }
                                    });
                                  },
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _experienceController,
                            maxLength: 1000,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              labelText: 'Expérience ou attentes (facultatif)',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            value: _consent,
                            onChanged: (value) =>
                                setState(() => _consent = value ?? false),
                            title: const Text(
                              'J’accepte l’enregistrement de mes réponses pour mon compte.',
                            ),
                          ),
                          Text(
                            'Le mot de passe est haché par le serveur. Le questionnaire est associé à ton identifiant de compte.',
                            style: TextStyle(
                              color: colors.onSurfaceVariant,
                              fontSize: 12,
                            ),
                          ),
                        ],
                        if (_errorMessage != null) ...[
                          const SizedBox(height: 14),
                          Text(
                            _errorMessage!,
                            style: TextStyle(color: colors.error),
                          ),
                        ],
                        const SizedBox(height: 18),
                        FilledButton(
                          onPressed: _isSubmitting ? null : _submit,
                          child: _isSubmitting
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(
                                  _isRegistering
                                      ? 'Créer mon compte'
                                      : 'Se connecter',
                                ),
                        ),
                        TextButton(
                          onPressed: _isSubmitting
                              ? null
                              : () => setState(() {
                                  _isRegistering = !_isRegistering;
                                  _errorMessage = null;
                                  _formKey.currentState?.reset();
                                }),
                          child: Text(
                            _isRegistering
                                ? 'J’ai déjà un compte'
                                : 'Créer un nouveau compte',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
