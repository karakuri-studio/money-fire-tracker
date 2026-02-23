import 'package:flutter/material.dart';

void main() {
  runApp(const FireCalculatorApp());
}

class FireCalculatorApp extends StatelessWidget {
  const FireCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FIRE Tracker',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0A0A0A),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF34D399), // Emerald 400
          secondary: Color(0xFF22D3EE), // Cyan 400
          surface: Color(0xFF171717), // Neutral 900
        ),
        sliderTheme: const SliderThemeData(
          activeTrackColor: Color(0xFF34D399),
          thumbColor: Color(0xFF34D399),
          inactiveTrackColor: Color(0xFF262626),
        ),
      ),
      home: const FireScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class FireScreen extends StatefulWidget {
  const FireScreen({super.key});

  @override
  State<FireScreen> createState() => _FireScreenState();
}

class _FireScreenState extends State<FireScreen> {
  // --- 状態管理 (State) ---
  double _currentAssets = 5000000;
  double _monthlySavings = 50000;
  double _monthlyExpenses = 250000;
  double _expectedReturn = 5.0;

  // --- 計算結果キャッシュ ---
  double _targetAmount = 0;
  int _yearsToFire = 0;
  int _monthsToFire = 0;
  bool _isPossible = true;
  List<Offset> _dataPoints = [];

  @override
  void initState() {
    super.initState();
    _calculateFire();
  }

  // --- 計算ロジック ---
  void _calculateFire() {
    // 4%ルールに基づくFIRE目標額 (年間生活費 × 25)
    _targetAmount = _monthlyExpenses * 12 * 25;

    double balance = _currentAssets;
    int months = 0;
    double monthlyRate = _expectedReturn / 100 / 12;
    int maxMonths = 1200; // 100年

    _dataPoints = [Offset(0, balance)];

    if (balance >= _targetAmount) {
      setState(() {
        _yearsToFire = 0;
        _monthsToFire = 0;
        _isPossible = true;
      });
      return;
    }

    if (_monthlySavings <= 0 && _expectedReturn <= 0) {
      setState(() {
        _isPossible = false;
      });
      return;
    }

    while (balance < _targetAmount && months < maxMonths) {
      balance += balance * monthlyRate;
      balance += _monthlySavings;
      months++;

      if (months % 12 == 0) {
        _dataPoints.add(Offset(months / 12.0, balance));
      }
    }

    if (balance >= _targetAmount && months % 12 != 0) {
      _dataPoints.add(Offset(months / 12.0, balance));
    }

    setState(() {
      _yearsToFire = months ~/ 12;
      _monthsToFire = months % 12;
      _isPossible = months < maxMonths;
    });
  }

  void _onSliderChanged() {
    _calculateFire();
  }

  String _formatMan(double value) {
    return '${(value / 10000).floor()}万円';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ヘッダー
              const Text(
                'FIRE Tracker',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF34D399),
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                '経済的自立までの道のりを可視化',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 14),
              ),
              const SizedBox(height: 32),

              // 結果表示カード
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFF262626)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.5),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(
                          Icons.track_changes,
                          color: Color(0xFF34D399),
                          size: 18,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'FIRE目標額 (4%ルール)',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _formatMan(_targetAmount),
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Divider(color: Color(0xFF262626)),
                    ),
                    Row(
                      children: const [
                        Icon(
                          Icons.calendar_month,
                          color: Color(0xFF22D3EE),
                          size: 18,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'FIRE達成まであと...',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (_isPossible)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            '$_yearsToFire',
                            style: const TextStyle(
                              fontSize: 40,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Text(
                            ' 年 ',
                            style: TextStyle(color: Colors.grey, fontSize: 18),
                          ),
                          Text(
                            '$_monthsToFire',
                            style: const TextStyle(
                              fontSize: 40,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Text(
                            ' ヶ月',
                            style: TextStyle(color: Colors.grey, fontSize: 18),
                          ),
                        ],
                      )
                    else
                      const Text(
                        '現在の設定では到達困難です',
                        style: TextStyle(
                          color: Colors.redAccent,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                    // シンプルなグラフ描画
                    if (_isPossible && _dataPoints.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      Container(
                        height: 80,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.black12,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFF262626)),
                        ),
                        child: CustomPaint(
                          painter: GraphPainter(
                            dataPoints: _dataPoints,
                            targetAmount: _targetAmount,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // 入力フォーム群
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF171717).withOpacity(0.5),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFF262626)),
                ),
                child: Column(
                  children: [
                    _buildSlider(
                      label: '現在の資産',
                      value: _currentAssets,
                      min: 0,
                      max: 50000000,
                      divisions: 100,
                      color: const Color(0xFF34D399),
                      formatValue: _formatMan(_currentAssets),
                      onChanged: (val) {
                        setState(() => _currentAssets = val);
                        _onSliderChanged();
                      },
                    ),
                    _buildSlider(
                      label: '毎月の積立額',
                      value: _monthlySavings,
                      min: 0,
                      max: 500000,
                      divisions: 50,
                      color: const Color(0xFF34D399),
                      formatValue: _formatMan(_monthlySavings),
                      onChanged: (val) {
                        setState(() => _monthlySavings = val);
                        _onSliderChanged();
                      },
                    ),
                    _buildSlider(
                      label: '想定する毎月の生活費',
                      value: _monthlyExpenses,
                      min: 100000,
                      max: 1000000,
                      divisions: 90,
                      color: const Color(0xFF22D3EE),
                      formatValue: _formatMan(_monthlyExpenses),
                      onChanged: (val) {
                        setState(() => _monthlyExpenses = val);
                        _onSliderChanged();
                      },
                    ),
                    _buildSlider(
                      label: '想定年利回り',
                      value: _expectedReturn,
                      min: 0,
                      max: 15,
                      divisions: 30,
                      color: const Color(0xFF22D3EE),
                      formatValue: '${_expectedReturn.toStringAsFixed(1)} %',
                      onChanged: (val) {
                        setState(() => _expectedReturn = val);
                        _onSliderChanged();
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // OGPシェアボタン (Karakuri Score戦略)
              OutlinedButton.icon(
                icon: const Icon(Icons.share, color: Colors.white, size: 20),
                label: const Text(
                  '結果をシェアして宣言する',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: const BorderSide(color: Color(0xFF404040)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  backgroundColor: const Color(0xFF171717),
                ),
                onPressed: () {
                  // TODO: OGP画像生成とShare機能実装
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(const SnackBar(content: Text('シェア機能は実装待ちです')));
                },
              ),
              const SizedBox(height: 12),

              // マネタイズ / アフィリエイト枠 (Karakuri Money戦略)
              GestureDetector(
                onTap: () {
                  // TODO: eToro等のアフィリエイトリンクへの遷移
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('投資プラットフォームへ遷移します...')),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF059669).withOpacity(0.2), // Emerald 600
                        const Color(0xFF0891B2).withOpacity(0.2), // Cyan 600
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFF10B981).withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.trending_up,
                          color: Color(0xFF34D399),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'FIREを早める資産運用',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'eToroで最適なポートフォリオを構築',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.open_in_new,
                        color: Colors.grey,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSlider({
    required String label,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required Color color,
    required String formatValue,
    required ValueChanged<double> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(color: Colors.grey, fontSize: 14),
              ),
              Text(
                formatValue,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(
              context,
            ).copyWith(activeTrackColor: color, thumbColor: color),
            child: Slider(
              value: value,
              min: min,
              max: max,
              divisions: divisions,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}

// --- 簡易グラフ描画用カスタムペインター ---
class GraphPainter extends CustomPainter {
  final List<Offset> dataPoints;
  final double targetAmount;

  GraphPainter({required this.dataPoints, required this.targetAmount});

  @override
  void paint(Canvas canvas, Size size) {
    if (dataPoints.isEmpty) return;

    final maxYear = dataPoints.last.dx > 10 ? dataPoints.last.dx : 10;
    final maxBalance =
        (targetAmount > dataPoints.last.dy
            ? targetAmount
            : dataPoints.last.dy) *
        1.1;

    final linePaint = Paint()
      ..color = const Color(0xFF22D3EE)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    final targetPaint = Paint()
      ..color = const Color(0xFF10B981).withOpacity(0.5)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    // 目標ラインの描画
    final targetY = size.height - (targetAmount / maxBalance) * size.height;
    // 点線っぽく引く簡易ロジック
    for (double i = 0; i < size.width; i += 10) {
      canvas.drawLine(Offset(i, targetY), Offset(i + 5, targetY), targetPaint);
    }

    // 資産推移ラインの描画
    final path = Path();
    for (int i = 0; i < dataPoints.length; i++) {
      final x = (dataPoints[i].dx / maxYear) * size.width;
      final y = size.height - (dataPoints[i].dy / maxBalance) * size.height;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, linePaint);

    // 終点ドット
    final lastX = (dataPoints.last.dx / maxYear) * size.width;
    final lastY = size.height - (dataPoints.last.dy / maxBalance) * size.height;
    canvas.drawCircle(
      Offset(lastX, lastY),
      3,
      Paint()..color = const Color(0xFF22D3EE),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
