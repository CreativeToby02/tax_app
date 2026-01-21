import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:ng_tax_calc/input_formatter.dart';

// Assuming your custom formatter is in this path
// import 'package:ng_tax_calc/input_formatter.dart';

void main() {
  runApp(const TaxApp());
}

class TaxApp extends StatelessWidget {
  const TaxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NairaTax',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF008751),
          primary: const Color(0xFF008751),
          secondary: const Color(0xFFF7B500),
          surface: Colors.white,
        ),
        fontFamily: 'Roboto',
      ),
      home: const TaxCalculatorScreen(),
    );
  }
}

class TaxCalculatorScreen extends StatefulWidget {
  const TaxCalculatorScreen({super.key});

  @override
  State<TaxCalculatorScreen> createState() => _TaxCalculatorScreenState();
}

class _TaxCalculatorScreenState extends State<TaxCalculatorScreen> {
  final grossCtrl = TextEditingController();
  final rentCtrl = TextEditingController();
  final pensionCtrl = TextEditingController();
  final nhfCtrl = TextEditingController();
  final nhisCtrl = TextEditingController();
  final loanInterestCtrl = TextEditingController();
  final lifeInsuranceCtrl = TextEditingController();

  final currencyFormatter = NumberFormat.currency(
    symbol: '₦',
    decimalDigits: 2,
  );

  double tax = 0;
  double taxableIncome = 0;
  double monthlyNet = 0;
  double rentRelief = 0;
  double effectiveTaxRate = 0;

  void calculate() {
    double parse(String text) => double.tryParse(text.replaceAll(',', '')) ?? 0;

    final gross = parse(grossCtrl.text);
    final rent = parse(rentCtrl.text);
    final pension = parse(pensionCtrl.text);
    final nhf = parse(nhfCtrl.text);
    final nhis = parse(nhisCtrl.text);
    final loanInterest = parse(loanInterestCtrl.text);
    final lifeInsurance = parse(lifeInsuranceCtrl.text);

    // LOGIC PRESERVED: NEW LAW 2026
    rentRelief = min(rent * 0.20, 500000);
    taxableIncome =
        gross -
        (rentRelief + pension + nhf + nhis + loanInterest + lifeInsurance);
    if (taxableIncome < 0) taxableIncome = 0;

    tax = calculateTax(taxableIncome);
    monthlyNet =
        (gross - tax - pension - nhf - nhis - loanInterest - lifeInsurance) /
        12;
    effectiveTaxRate = gross > 0 ? (tax / gross) * 100 : 0;

    setState(() {});
  }

  double calculateTax(double income) {
    double tax = 0;
    final bands = [
      [800000.0, 0.00],
      [2200000.0, 0.15],
      [9000000.0, 0.18],
      [13000000.0, 0.21],
      [25000000.0, 0.23],
      [double.infinity, 0.25],
    ];

    double remainingIncome = income;
    for (var band in bands) {
      double limit = band[0];
      double rate = band[1];
      if (remainingIncome <= 0) break;
      double taxableAtThisRate = min(remainingIncome, limit);
      tax += taxableAtThisRate * rate;
      remainingIncome -= taxableAtThisRate;
    }
    return tax;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF9),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 120.0,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
              title: const Text(
                'NairaTax 2026',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF008751), Color(0xFF005A36)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (tax >= 0 && grossCtrl.text.isNotEmpty) _buildHeroResult(),
                  const SizedBox(height: 24),
                  _buildSectionHeader(
                    'EARNINGS',
                    Icons.account_balance_wallet_outlined,
                  ),
                  _buildInputCard([
                    _buildField(
                      'Annual Gross Income',
                      grossCtrl,
                      Icons.payments_outlined,
                    ),
                    _buildField(
                      'Annual Rent Paid',
                      rentCtrl,
                      Icons.home_work_outlined,
                    ),
                  ]),
                  const SizedBox(height: 24),
                  _buildSectionHeader(
                    'DEDUCTIONS & RELIEFS',
                    Icons.shield_outlined,
                  ),
                  _buildInputCard([
                    _buildField(
                      'Pension Contribution',
                      pensionCtrl,
                      Icons.savings_outlined,
                    ),
                    _buildField(
                      'NHF (Housing Fund)',
                      nhfCtrl,
                      Icons.foundation_outlined,
                    ),
                    _buildField(
                      'NHIS (Health)',
                      nhisCtrl,
                      Icons.medical_services_outlined,
                    ),
                    _buildField(
                      'Home Loan Interest',
                      loanInterestCtrl,
                      Icons.home_outlined,
                    ),
                    _buildField(
                      'Life Insurance',
                      lifeInsuranceCtrl,
                      Icons.security_outlined,
                    ),
                  ]),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.1,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroResult() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF1B5E20), Color(0xFF004D40)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF008751).withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            children: [
              const Text(
                'MONTHLY TAKE-HOME',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              FittedBox(
                child: Text(
                  currencyFormatter.format(monthlyNet),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Divider(color: Colors.white12),
              ),
              _heroRow(
                'Effective Tax Rate',
                '${effectiveTaxRate.toStringAsFixed(1)}%',
              ),
              _heroRow('Monthly PAYE', currencyFormatter.format(tax / 12)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            children: [
              _breakdownRow(
                'Annual Taxable Income',
                currencyFormatter.format(taxableIncome),
              ),
              _breakdownRow(
                'Rent Relief Applied',
                currencyFormatter.format(rentRelief),
                isHighlight: true,
              ),
              _breakdownRow('Annual Total Tax', currencyFormatter.format(tax)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _heroRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white60, fontSize: 14),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _breakdownRow(String label, String value, {bool isHighlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
          Text(
            value,
            style: TextStyle(
              color: isHighlight ? const Color(0xFF008751) : Colors.black87,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: children),
      ),
    );
  }

  Widget _buildField(String label, TextEditingController ctrl, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: ctrl,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              ThousandsSeparatorInputFormatter(), // Add your formatter back here
            ],
            onChanged: (value) => calculate(),
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: Color(0xFF2D3142),
            ),
            decoration: InputDecoration(
              labelText: label,
              labelStyle: TextStyle(
                color: Colors.grey[500],
                fontWeight: FontWeight.w400,
                fontSize: 14,
              ),
              floatingLabelStyle: const TextStyle(
                color: Color(0xFF008751),
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
              prefixIcon: Container(
                margin: const EdgeInsets.only(right: 12, left: 8),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF008751).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: const Color(0xFF008751), size: 20),
              ),
              prefixText: '₦ ',
              prefixStyle: const TextStyle(
                color: Color(0xFF008751),
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                vertical: 20,
                horizontal: 16,
              ),
              // Default Border
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: Colors.grey.shade200, width: 1),
              ),
              // Focused Border
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: Color(0xFF008751),
                  width: 2,
                ),
              ),
              // Floating behavior
              floatingLabelBehavior: FloatingLabelBehavior.auto,
            ),
          ),
        ],
      ),
    );
  }
}
