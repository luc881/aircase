import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'config_screen.dart';
import 'history_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  static const _blue = Color(0xFF1565C0);
  static const _teal = Color(0xFF0097A7);

  String get _userName {
    final email = FirebaseAuth.instance.currentUser?.email ?? '';
    return email.isNotEmpty ? email.split('@').first : 'Usuario';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        backgroundColor: _blue,
        elevation: 0,
        title: Text(
          'AirCare',
          style: GoogleFonts.poppins(
              color: Colors.white, fontWeight: FontWeight.w600, fontSize: 18),
        ),
        centerTitle: true,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart_outlined, color: Colors.white),
            tooltip: 'Historial',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HistoryScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Colors.white),
            tooltip: 'Configuración',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ConfigScreen()),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInhalerCard(),
                  const SizedBox(height: 14),
                  _buildMetricsRow(),
                  const SizedBox(height: 14),
                  _buildLastEventCard(),
                  const SizedBox(height: 14),
                  _buildAlertsCard(),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Header ────────────────────────────────────────────────────────────────

  Widget _buildHeader() => Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [_blue, _teal],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '¡Hola, $_userName!',
              style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'Aquí está el resumen de tu salud.',
              style: GoogleFonts.poppins(
                  color: Colors.white70, fontSize: 13),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(Icons.circle, color: Color(0xFF69F0AE), size: 10),
                const SizedBox(width: 6),
                Text(
                  'Sistema activo',
                  style: GoogleFonts.poppins(
                      color: Colors.white, fontSize: 13),
                ),
              ],
            ),
          ],
        ),
      );

  // ── Cards ─────────────────────────────────────────────────────────────────

  Widget _card({required String title, required Widget child}) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[500],
                  letterSpacing: 0.6),
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      );

  Widget _buildInhalerCard() => _card(
        title: 'ESTADO DEL INHALADOR',
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.bluetooth_disabled,
                  color: Colors.grey[400], size: 26),
            ),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sin conectar',
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      color: Colors.grey[700]),
                ),
                Text(
                  'Activa el ESP32-S3 para conectar',
                  style: GoogleFonts.poppins(
                      fontSize: 12, color: Colors.grey[500]),
                ),
              ],
            ),
          ],
        ),
      );

  Widget _buildMetricsRow() => Row(
        children: [
          Expanded(child: _metricCard('USOS HOY', '0', Icons.today_outlined)),
          const SizedBox(width: 14),
          Expanded(
              child: _metricCard(
                  'ESTA SEMANA', '0', Icons.bar_chart_outlined)),
        ],
      );

  Widget _metricCard(String title, String value, IconData icon) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[500],
                  letterSpacing: 0.6),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(icon, color: _blue, size: 22),
                const SizedBox(width: 8),
                Text(
                  value,
                  style: GoogleFonts.poppins(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: _blue),
                ),
                const SizedBox(width: 4),
                Text(
                  'usos',
                  style: GoogleFonts.poppins(
                      fontSize: 13, color: Colors.grey[500]),
                ),
              ],
            ),
          ],
        ),
      );

  Widget _buildLastEventCard() => _card(
        title: 'ÚLTIMO EVENTO',
        child: Row(
          children: [
            Icon(Icons.history, color: Colors.grey[400], size: 22),
            const SizedBox(width: 10),
            Text(
              'Sin registros aún',
              style:
                  GoogleFonts.poppins(fontSize: 14, color: Colors.grey[500]),
            ),
          ],
        ),
      );

  Widget _buildAlertsCard() => _card(
        title: 'ALERTAS',
        child: Row(
          children: [
            Icon(Icons.notifications_none, color: Colors.grey[400], size: 22),
            const SizedBox(width: 10),
            Text(
              'Sin alertas activas',
              style:
                  GoogleFonts.poppins(fontSize: 14, color: Colors.grey[500]),
            ),
          ],
        ),
      );
}
