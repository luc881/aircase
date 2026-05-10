import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  static const _blue = Color(0xFF1565C0);
  static const _teal = Color(0xFF0097A7);

  String _period = 'semana';

  // Datos de muestra — se reemplazarán con datos reales del ESP32 en fase 4
  static const _weeklyData = [1.0, 3.0, 2.0, 0.0, 4.0, 2.0, 1.0];
  static const _monthlyData = [8.0, 12.0, 7.0, 13.0];

  static const _weekLabels = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];
  static const _monthLabels = ['Sem 1', 'Sem 2', 'Sem 3', 'Sem 4'];

  static const _recentEvents = [
    'Hoy, 10:23 a.m.',
    'Hoy, 08:15 a.m.',
    'Ayer, 09:30 p.m.',
    'Ayer, 02:10 p.m.',
    'Hace 2 días, 11:45 a.m.',
  ];

  List<double> get _data => _period == 'semana' ? _weeklyData : _monthlyData;
  List<String> get _labels => _period == 'semana' ? _weekLabels : _monthLabels;

  double get _total => _data.fold(0, (a, b) => a + b);
  double get _max => _data.fold(0, (a, b) => a > b ? a : b);
  double get _avg => _total / _data.length;
  String get _avgUnit => _period == 'semana' ? 'por día' : 'por semana';
  String get _maxUnit => _period == 'semana' ? 'en un día' : 'en una semana';

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        backgroundColor: _blue,
        elevation: 0,
        title: Text(
          'Historial',
          style: GoogleFonts.poppins(
              color: Colors.white, fontWeight: FontWeight.w600, fontSize: 18),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildPeriodSelector(),
            const SizedBox(height: 16),
            _buildChartCard(),
            const SizedBox(height: 14),
            _buildStatsRow(),
            const SizedBox(height: 14),
            _buildEventsCard(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // ── Period selector ───────────────────────────────────────────────────────

  Widget _buildPeriodSelector() => SegmentedButton<String>(
        segments: [
          ButtonSegment(
            value: 'semana',
            label: Text('Semana', style: GoogleFonts.poppins(fontSize: 13)),
          ),
          ButtonSegment(
            value: 'mes',
            label: Text('Mes', style: GoogleFonts.poppins(fontSize: 13)),
          ),
        ],
        selected: {_period},
        onSelectionChanged: (s) => setState(() => _period = s.first),
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: _blue,
          selectedForegroundColor: Colors.white,
          foregroundColor: _blue,
        ),
      );

  // ── Chart ─────────────────────────────────────────────────────────────────

  Widget _buildChartCard() => _card(
        title: 'USOS ${_period == 'semana' ? 'POR DÍA' : 'POR SEMANA'}',
        child: SizedBox(
          height: 200,
          child: BarChart(_buildBarChartData()),
        ),
      );

  BarChartData _buildBarChartData() {
    final barWidth = _period == 'semana' ? 20.0 : 40.0;
    final interval = _max > 6 ? 2.0 : 1.0;

    return BarChartData(
      alignment: BarChartAlignment.spaceAround,
      maxY: _max + 2,
      barGroups: List.generate(
        _data.length,
        (i) => BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: _data[i],
              gradient: const LinearGradient(
                colors: [_teal, _blue],
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
              ),
              width: barWidth,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(6)),
            ),
          ],
        ),
      ),
      titlesData: FlTitlesData(
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 30,
            getTitlesWidget: (value, _) {
              final i = value.toInt();
              if (i < 0 || i >= _labels.length) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  _labels[i],
                  style: GoogleFonts.poppins(
                      fontSize: 11, color: Colors.grey[600]),
                ),
              );
            },
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 28,
            interval: interval,
            getTitlesWidget: (value, _) {
              if (value % interval != 0) return const SizedBox.shrink();
              return Text(
                value.toInt().toString(),
                style:
                    GoogleFonts.poppins(fontSize: 11, color: Colors.grey[500]),
              );
            },
          ),
        ),
        rightTitles:
            const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles:
            const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      gridData: FlGridData(
        drawVerticalLine: false,
        horizontalInterval: interval,
        getDrawingHorizontalLine: (_) =>
            FlLine(color: Colors.grey[200]!, strokeWidth: 1),
      ),
      borderData: FlBorderData(show: false),
    );
  }

  // ── Stats ─────────────────────────────────────────────────────────────────

  Widget _buildStatsRow() => Row(
        children: [
          Expanded(
              child: _statCard('TOTAL', '${_total.toInt()}', 'usos')),
          const SizedBox(width: 10),
          Expanded(
              child: _statCard(
                  'PROMEDIO', _avg.toStringAsFixed(1), _avgUnit)),
          const SizedBox(width: 10),
          Expanded(
              child: _statCard('MÁXIMO', '${_max.toInt()}', _maxUnit)),
        ],
      );

  Widget _statCard(String label, String value, String unit) => Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(
                color: Colors.black12, blurRadius: 6, offset: Offset(0, 2)),
          ],
        ),
        child: Column(
          children: [
            Text(
              label,
              style: GoogleFonts.poppins(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[500],
                  letterSpacing: 0.4),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: GoogleFonts.poppins(
                  fontSize: 22, fontWeight: FontWeight.bold, color: _blue),
            ),
            Text(
              unit,
              textAlign: TextAlign.center,
              style:
                  GoogleFonts.poppins(fontSize: 10, color: Colors.grey[500]),
            ),
          ],
        ),
      );

  // ── Events ────────────────────────────────────────────────────────────────

  Widget _buildEventsCard() => _card(
        title: 'EVENTOS RECIENTES',
        child: Column(
          children: [
            for (int i = 0; i < _recentEvents.length; i++) ...[
              _eventTile(_recentEvents[i]),
              if (i < _recentEvents.length - 1)
                Divider(height: 1, color: Colors.grey[100]),
            ],
          ],
        ),
      );

  Widget _eventTile(String time) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                  color: _teal, shape: BoxShape.circle),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Uso del inhalador',
                  style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey[800]),
                ),
                Text(
                  time,
                  style: GoogleFonts.poppins(
                      fontSize: 11, color: Colors.grey[500]),
                ),
              ],
            ),
          ],
        ),
      );

  // ── Helpers ───────────────────────────────────────────────────────────────

  Widget _card({required String title, required Widget child}) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(
                color: Colors.black12, blurRadius: 6, offset: Offset(0, 2)),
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
            const SizedBox(height: 16),
            child,
          ],
        ),
      );
}
