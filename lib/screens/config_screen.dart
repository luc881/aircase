import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dashboard_screen.dart';
import 'history_screen.dart';
import 'splash_screen.dart';

class ConfigScreen extends StatefulWidget {
  const ConfigScreen({super.key});

  @override
  State<ConfigScreen> createState() => _ConfigScreenState();
}

class _ConfigScreenState extends State<ConfigScreen> {
  final _phoneController = TextEditingController();
  final _contactNames = List.generate(3, (_) => TextEditingController());
  final _contactPhones = List.generate(3, (_) => TextEditingController());
  bool _isSaving = false;

  static const _blue = Color(0xFF1565C0);

  @override
  void dispose() {
    _phoneController.dispose();
    for (final c in [..._contactNames, ..._contactPhones]) {
      c.dispose();
    }
    super.dispose();
  }

  // ── UI helpers ────────────────────────────────────────────────────────────

  InputDecoration _fieldDecoration(String label, IconData icon) =>
      InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.poppins(color: Colors.grey[600]),
        prefixIcon: Icon(icon, color: Colors.grey[600]),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: _blue, width: 2),
        ),
        contentPadding:
            const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      );

  Widget _sectionLabel(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(
          text,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.grey[700],
            letterSpacing: 0.3,
          ),
        ),
      );

  Widget _contactCard(int index) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Contacto ${index + 1}',
              style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600, color: _blue, fontSize: 13),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _contactNames[index],
              style: GoogleFonts.poppins(),
              textCapitalization: TextCapitalization.words,
              decoration: _fieldDecoration('Nombre', Icons.person_outline),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _contactPhones[index],
              keyboardType: TextInputType.phone,
              style: GoogleFonts.poppins(),
              decoration: _fieldDecoration('Teléfono', Icons.phone_outlined),
            ),
          ],
        ),
      );

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Configuración',
          style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600, color: _blue, fontSize: 18),
        ),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _sectionLabel('NÚMERO DE CELULAR'),
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              style: GoogleFonts.poppins(),
              decoration:
                  _fieldDecoration('Número de celular', Icons.smartphone),
            ),
            const SizedBox(height: 28),
            _sectionLabel('CONTACTOS DE EMERGENCIA'),
            Text(
              'Se notificarán ante una crisis de asma.',
              style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[500]),
            ),
            const SizedBox(height: 14),
            _contactCard(0),
            const SizedBox(height: 14),
            _contactCard(1),
            const SizedBox(height: 14),
            _contactCard(2),
            const SizedBox(height: 32),
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _handleSave,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _blue,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: _blue.withAlpha(153),
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                child: _isSaving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2.5),
                      )
                    : Text(
                        'Guardar información',
                        style: GoogleFonts.poppins(
                            fontSize: 16, fontWeight: FontWeight.w600),
                      ),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 52,
              child: OutlinedButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const HistoryScreen()),
                ),
                icon: const Icon(Icons.bar_chart_outlined),
                label: Text(
                  'Ver historial',
                  style: GoogleFonts.poppins(
                      fontSize: 16, fontWeight: FontWeight.w500),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _blue,
                  side: const BorderSide(color: _blue, width: 1.5),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
            const SizedBox(height: 14),
            TextButton(
              onPressed: _handleSignOut,
              child: Text(
                'Cerrar sesión',
                style: GoogleFonts.poppins(
                    color: Colors.red[600], fontWeight: FontWeight.w500),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  // ── Actions ───────────────────────────────────────────────────────────────

  Future<void> _handleSave() async {
    final phone = _phoneController.text.trim();

    if (phone.isEmpty) {
      _showError('Ingresa tu número de celular.');
      return;
    }

    for (int i = 0; i < 3; i++) {
      final name = _contactNames[i].text.trim();
      final tel = _contactPhones[i].text.trim();
      if (name.isEmpty || tel.isEmpty) {
        _showError('Completa el nombre y teléfono del contacto ${i + 1}.');
        return;
      }
    }

    setState(() => _isSaving = true);
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'phoneNumber': phone,
        'emergencyContacts': List.generate(3, (i) => {
              'name': _contactNames[i].text.trim(),
              'phone': _contactPhones[i].text.trim(),
            }),
      }, SetOptions(merge: true));

      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const DashboardScreen()),
        (route) => false,
      );
    } catch (_) {
      if (mounted) _showError('No se pudo guardar. Intenta nuevamente.');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _handleSignOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Cerrar sesión',
            style:
                GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 16)),
        content: Text('¿Estás seguro de que deseas cerrar sesión?',
            style: GoogleFonts.poppins(fontSize: 14)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancelar', style: GoogleFonts.poppins()),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Cerrar sesión',
                style: GoogleFonts.poppins(color: Colors.red[600])),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const SplashScreen()),
      (route) => false,
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.poppins()),
        backgroundColor: Colors.red[700],
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
