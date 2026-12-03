import '../theme.dart';
import 'package:flutter/material.dart';
import '../main.dart';
import '../services/couple_service.dart';

class PairingScreen extends StatefulWidget {
  const PairingScreen({super.key});

  @override
  State<PairingScreen> createState() => _PairingScreenState();
}

class _PairingScreenState extends State<PairingScreen> {
  bool _creating = false;
  final _myNameCtrl = TextEditingController();
  final _partnerNameCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();
  String? _createdCode;
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.bg, AppColors.navBar],
            ),
          ),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const SizedBox(height: 40),
              Icon(Icons.favorite, size: 90, color: AppColors.accent),
              const SizedBox(height: 12),
              const Text(
                'Mikadé',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 42,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
              Text(
                'Votre monde à deux',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.accent,
                ),
              ),
              const SizedBox(height: 48),
              if (!_creating) _modeSelector(),
              if (_creating && _createdCode == null) _createForm(),
              if (_createdCode != null) _codeDisplay(),
              if (!_creating) _joinForm(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _modeSelector() {
    return Column(
      children: [
        ElevatedButton.icon(
          icon: const Icon(Icons.favorite_border),
          label: const Text('Créer notre espace'),
          onPressed: () => setState(() => _creating = true),
        ),
      ],
    );
  }

  Widget _createForm() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Créer notre espace',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _myNameCtrl,
              decoration: const InputDecoration(labelText: 'Ton prénom'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _partnerNameCtrl,
              decoration: const InputDecoration(labelText: 'Le prénom de ta moitié'),
            ),
            const SizedBox(height: 16),
            _busy
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton(
                    onPressed: _createCouple,
                    child: const Text('Créer'),
                  ),
            TextButton(
              onPressed: () => setState(() => _creating = false),
              child: const Text('Retour'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _codeDisplay() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Text(
              'Ton code d\'invitation',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            Text(
              _createdCode!,
              style: TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.w900,
                letterSpacing: 8,
                color: AppColors.accent,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Envoie ce code à ta moitié. Sur son téléphone, elle ouvre Mikadé, '
              'choisit « Rejoindre » et entre ce code. Tadaa ! 🎉',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.lightText),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              icon: const Icon(Icons.favorite),
              label: const Text('Entrer dans notre espace'),
              onPressed: () => _enterApp(),
            ),
            TextButton(
              onPressed: () async {
                await CoupleService.unpair();
                setState(() => _createdCode = null);
              },
              child: const Text('Annuler et revenir'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _joinForm() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Rejoindre avec un code',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _codeCtrl,
              textCapitalization: TextCapitalization.characters,
              maxLength: 6,
              decoration: const InputDecoration(
                labelText: 'Code à 6 caractères',
                counterText: '',
              ),
            ),
            const SizedBox(height: 12),
            _busy
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton(
                    onPressed: _joinCouple,
                    child: const Text('Rejoindre'),
                  ),
          ],
        ),
      ),
    );
  }

  Future<void> _createCouple() async {
    if (_myNameCtrl.text.trim().isEmpty) return;
    setState(() => _busy = true);
    try {
      final code = await CoupleService.createCouple(
        _myNameCtrl.text.trim(),
        _partnerNameCtrl.text.trim().isEmpty ? 'Ma moitié' : _partnerNameCtrl.text.trim(),
      );
      setState(() => _createdCode = code);
    } catch (e) {
      _showError(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _joinCouple() async {
    if (_codeCtrl.text.trim().length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Entre le code à 6 caractères reçu par ta moitié.')),
      );
      return;
    }
    setState(() => _busy = true);
    try {
      final names = await CoupleService.fetchCoupleNames(_codeCtrl.text);
      if (!mounted) return;
      if (names == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Code introuvable. Vérifie-le et réessaie.')),
        );
      } else {
        await _chooseIdentity(names);
      }
    } catch (e) {
      _showError(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _chooseIdentity(Map<String, String> names) async {
    final owner = names['ownerName']!;
    final partner = names['partnerName']!;
    String? choice;
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Qui es-tu ?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Choisis ton prénom dans ce couple :'),
            const SizedBox(height: 12),
            RadioListTile<String>(
              value: owner,
              groupValue: choice,
              activeColor: AppColors.accent,
              title: Text(owner),
              onChanged: (v) => Navigator.pop(ctx, v),
            ),
            RadioListTile<String>(
              value: partner,
              groupValue: choice,
              activeColor: AppColors.accent,
              title: Text(partner),
              onChanged: (v) => Navigator.pop(ctx, v),
            ),
          ],
        ),
      ),
    ).then((v) async {
      if (v == null) return;
      final me = v as String;
      final other = me == owner ? partner : owner;
      await CoupleService.joinAs(names['coupleId']!, me, other);
      if (mounted) _enterApp();
    });
  }

  void _enterApp() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const MainShell()),
      (route) => false,
    );
  }

  void _showError(Object e) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur : $e')),
      );
    }
  }

  @override
  void dispose() {
    _myNameCtrl.dispose();
    _partnerNameCtrl.dispose();
    _codeCtrl.dispose();
    super.dispose();
  }
}

