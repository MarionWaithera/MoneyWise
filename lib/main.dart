import 'dart:convert';
import 'dart:io';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'moneywise_banner_ad.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await MobileAds.instance.initialize();

  runApp(const MoneyWiseApp());
}

const emerald = Color(0xFF087F5B);
const deepGreen = Color(0xFF075B43);
const paleGreen = Color(0xFFE8F5EF);
const ink = Color(0xFF17231E);
const muted = Color(0xFF78847D);

class MoneyWiseApp extends StatelessWidget {
  const MoneyWiseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MoneyWise',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7FAF8),
        colorScheme: ColorScheme.fromSeed(seedColor: emerald, brightness: Brightness.light),
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(backgroundColor: Color(0xFFF7FAF8), foregroundColor: ink),
      ),
      home: const HomeScreen(),
    );
  }
}
class MoneyTransaction {
  final String id;
  final String title;
  final String category;
  final num amount;
  final String currency;
  final bool isIncome;
  final DateTime date;

  MoneyTransaction({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    this.currency = 'KES',
    required this.isIncome,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'category': category,
    'amount': amount,
    'currency': currency,
    'isIncome': isIncome,
    'date': date.toIso8601String(),
  };

  factory MoneyTransaction.fromJson(Map<String, dynamic> json) =>
      MoneyTransaction(
        id: json['id'],
        title: json['title'],
        category: json['category'],
        amount: (json['amount'] as num),
        currency: json['currency'] ?? 'KES',
        isIncome: json['isIncome'],
        date: DateTime.parse(json['date']),
      );
}


class MoneyBudget {
  final String id;
  final String category;
  final num monthlyLimit;
  final String currency;
  final int month;
  final int year;

  MoneyBudget({
    required this.id,
    required this.category,
    required this.monthlyLimit,
    this.currency = 'KES',
    required this.month,
    required this.year,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'category': category,
    'monthlyLimit': monthlyLimit,
    'currency': currency,
    'month': month,
    'year': year,
  };

  factory MoneyBudget.fromJson(Map<String, dynamic> json) {
    return MoneyBudget(
      id: json['id'],
      category: json['category'],
      monthlyLimit: json['monthlyLimit'] as num,
      currency: json['currency'] ?? 'KES',
      month: json['month'],
      year: json['year'],
    );
  }
}
class RecurringExpense {
  final String id;
  final String title;
  final String category;
final num amount;
final String currency;
  final String frequency;
  final DateTime nextDueDate;
  final bool isActive;

  RecurringExpense({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    this.currency = 'KES',
    required this.frequency,
    required this.nextDueDate,
    this.isActive = true,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'category': category,
    'amount': amount,
    'currency': currency,
    'frequency': frequency,
    'nextDueDate': nextDueDate.toIso8601String(),
    'isActive': isActive,
  };

  factory RecurringExpense.fromJson(Map<String, dynamic> json) {
    return RecurringExpense(
      id: json['id'],
      title: json['title'],
      category: json['category'],
    amount: json['amount'] as num,
    currency: json['currency'] ?? 'KES',
      frequency: json['frequency'],
      nextDueDate: DateTime.parse(json['nextDueDate']),
      isActive: json['isActive'] ?? true,
    );
  }
}

class SavingsGoal {
  final String id;
  final String name;
 final num targetAmount;
final num savedAmount;
final String currency;
  final DateTime? deadline;

  SavingsGoal({
    required this.id,
    required this.name,
    required this.targetAmount,
    required this.savedAmount,
    this.currency = 'KES',
    this.deadline,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'targetAmount': targetAmount,
    'savedAmount': savedAmount,
    'currency': currency,
    'deadline': deadline?.toIso8601String(),
  };

  factory SavingsGoal.fromJson(Map<String, dynamic> json) {
    return SavingsGoal(
      id: json['id'],
      name: json['name'],
     targetAmount: json['targetAmount'] as num,
savedAmount: json['savedAmount'] as num,
currency: json['currency'] ?? 'KES',
      deadline: json['deadline'] == null
          ? null
          : DateTime.parse(json['deadline']),
    );
  }
}
class WalletTransaction {
  final String id;
  final num amount;
  final String currency;
  final bool isDeposit;
  final String note;
  final DateTime date;

  WalletTransaction({
    required this.id,
    required this.amount,
    this.currency = 'KES',
    required this.isDeposit,
    required this.note,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'amount': amount,
    'currency': currency,
    'isDeposit': isDeposit,
    'note': note,
    'date': date.toIso8601String(),
  };

  factory WalletTransaction.fromJson(
    Map<String, dynamic> json,
  ) {
    return WalletTransaction(
      id: json['id'],
      amount: json['amount'] as num,
      currency: json['currency'] ?? 'KES',
      isDeposit: json['isDeposit'],
      note: json['note'] ?? '',
      date: DateTime.parse(json['date']),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}


class _HomeScreenState extends State<HomeScreen> {
  List<MoneyTransaction> transactions = [];
  List<MoneyBudget> budgets = [];
  List<SavingsGoal> savingsGoals = [];
  List<RecurringExpense> recurringExpenses = [];
  List<WalletTransaction> walletTransactions = [];

  int selectedTab = 0;
  String selectedCurrency = 'KES';
  Map<String, double> exchangeRates = {'KES': 1.0};

int? ratesNextUpdate;
bool ratesLoading = false;
bool _hideBalance = false;
String? ratesError;

final Map<String, Map<String, String>> currencies = {
  'KES': {'name': 'Kenyan Shilling', 'symbol': 'KSh'},
  'USD': {'name': 'US Dollar', 'symbol': '\$'},
  'EUR': {'name': 'Euro', 'symbol': '€'},
  'GBP': {'name': 'British Pound', 'symbol': '£'},
  'CAD': {'name': 'Canadian Dollar', 'symbol': 'C\$'},
  'AUD': {'name': 'Australian Dollar', 'symbol': 'A\$'},
  'ZAR': {'name': 'South African Rand', 'symbol': 'R'},
  'NGN': {'name': 'Nigerian Naira', 'symbol': '₦'},
  'TZS': {'name': 'Tanzanian Shilling', 'symbol': 'TSh'},
};
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    selectedCurrency = prefs.getString('moneywise_currency') ?? 'KES';
    await _loadExchangeRates(prefs);

  // Load transactions
  final raw = prefs.getString('moneywise_transactions');
  if (raw != null) {
    final decoded = jsonDecode(raw) as List;
    transactions = decoded
        .map((e) => MoneyTransaction.fromJson(
            Map<String, dynamic>.from(e)))
        .toList();
  }

  // Load budgets
  final budgetRaw = prefs.getString('moneywise_budgets');
  if (budgetRaw != null) {
    final decoded = jsonDecode(budgetRaw) as List;
    budgets = decoded
        .map((e) => MoneyBudget.fromJson(
            Map<String, dynamic>.from(e)))
        .toList();
  }

  // Load savings goals
  final savingsRaw = prefs.getString('moneywise_savings_goals');
  if (savingsRaw != null) {
    final decoded = jsonDecode(savingsRaw) as List;
    savingsGoals = decoded
        .map((e) => SavingsGoal.fromJson(
            Map<String, dynamic>.from(e)))
        .toList();
  }

// Load recurring expenses
final recurringRaw = prefs.getString('moneywise_recurring_expenses');

if (recurringRaw != null) {
  final decoded = jsonDecode(recurringRaw) as List;
  recurringExpenses = decoded
      .map((e) => RecurringExpense.fromJson(
          Map<String, dynamic>.from(e)))
      .toList();
}
// Load wallet transactions
final walletRaw = prefs.getString('moneywise_wallet_transactions');

if (walletRaw != null) {
  final decoded = jsonDecode(walletRaw) as List;

  walletTransactions = decoded
      .map((e) => WalletTransaction.fromJson(
            Map<String, dynamic>.from(e),
          ))
      .toList();
}
await _processDueRecurringExpenses();

if (mounted) {
  setState(() {
    loading = false;
  });
}

_refreshExchangeRates();
}

  Future<void> _save() async {
  final prefs = await SharedPreferences.getInstance();

  // Save transactions
  await prefs.setString(
    'moneywise_transactions',
    jsonEncode(transactions.map((e) => e.toJson()).toList()),
  );

  // Save budgets
  await prefs.setString(
    'moneywise_budgets',
    jsonEncode(budgets.map((e) => e.toJson()).toList()),
  );

  // Save savings goals
  await prefs.setString(
    'moneywise_savings_goals',
    jsonEncode(savingsGoals.map((e) => e.toJson()).toList()),
  );

  // Save recurring expenses
  await prefs.setString(
    'moneywise_recurring_expenses',
    jsonEncode(
      recurringExpenses.map((e) => e.toJson()).toList(),
    ),
  );
// Save wallet transactions
await prefs.setString(
  'moneywise_wallet_transactions',
  jsonEncode(
    walletTransactions.map((e) => e.toJson()).toList(),
  ),
);
}
DateTime _nextRecurringDate(
  DateTime date,
  String frequency,
) {
  if (frequency == 'Weekly') {
    return date.add(const Duration(days: 7));
  }

  if (frequency == 'Monthly') {
    final nextMonth = DateTime(date.year, date.month + 1, 1);
    final lastDay = DateTime(
      nextMonth.year,
      nextMonth.month + 1,
      0,
    ).day;

    final day = date.day > lastDay ? lastDay : date.day;

    return DateTime(nextMonth.year, nextMonth.month, day);
  }

  final nextYear = date.year + 1;
  final lastDay = DateTime(
    nextYear,
    date.month + 1,
    0,
  ).day;

  final day = date.day > lastDay ? lastDay : date.day;

  return DateTime(nextYear, date.month, day);
}

Future<void> _loadExchangeRates(SharedPreferences prefs) async {
  try {
    final savedRates = prefs.getString('moneywise_exchange_rates');
    final savedNextUpdate =
        prefs.getInt('moneywise_rates_next_update');

    if (savedRates != null) {
      final decoded = jsonDecode(savedRates) as Map<String, dynamic>;

      final loadedRates = <String, double>{};

      decoded.forEach((code, value) {
        final rate = (value as num).toDouble();

        if (rate > 0 && rate.isFinite) {
          loadedRates[code] = rate;
        }
      });

      loadedRates['KES'] = 1.0;

      exchangeRates = loadedRates;
      ratesNextUpdate = savedNextUpdate;
    }
  } catch (_) {
    exchangeRates = {'KES': 1.0};
    ratesNextUpdate = null;
  }
}

num? _convertCurrency(
  num amount,
  String fromCurrency,
  String toCurrency,
) {
  if (fromCurrency == toCurrency) return amount;

  final fromRate = exchangeRates[fromCurrency];
  final toRate = exchangeRates[toCurrency];

  if (fromRate == null ||
      toRate == null ||
      fromRate <= 0 ||
      toRate <= 0) {
    return null;
  }

  return amount / fromRate * toRate;
}

Future<void> _refreshExchangeRates({bool force = false}) async {
  if (ratesLoading) return;

  if (!force &&
      ratesNextUpdate != null &&
      DateTime.now().millisecondsSinceEpoch ~/ 1000 <
          ratesNextUpdate!) {
    return;
  }

  if (mounted) {
    setState(() {
      ratesLoading = true;
      ratesError = null;
    });
  }

  final client = HttpClient();

  try {
    final request = await client
        .getUrl(Uri.parse('https://open.er-api.com/v6/latest/KES'))
        .timeout(const Duration(seconds: 20));

    final response = await request.close()
        .timeout(const Duration(seconds: 20));

    if (response.statusCode != 200) {
      throw Exception('Exchange-rate service unavailable.');
    }

    final responseBody = await response.transform(utf8.decoder).join();

    final data = jsonDecode(responseBody) as Map<String, dynamic>;

    if (data['result'] != 'success' || data['rates'] is! Map) {
      throw Exception('Could not read exchange rates.');
    }

    final rates = <String, double>{};

    (data['rates'] as Map<String, dynamic>).forEach((code, value) {
      if (value is num && value > 0 && value.isFinite) {
        rates[code] = value.toDouble();
      }
    });

    rates['KES'] = 1.0;

    final nextUpdate = data['time_next_update_unix'] as int?;

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      'moneywise_exchange_rates',
      jsonEncode(rates),
    );

    if (nextUpdate != null) {
      await prefs.setInt(
        'moneywise_rates_next_update',
        nextUpdate,
      );
    }

    if (!mounted) return;

    setState(() {
      exchangeRates = rates;
      ratesNextUpdate = nextUpdate;
      ratesError = null;
    });
  } catch (e) {
    if (mounted) {
      setState(() {
        ratesError = 'Could not update exchange rates. '
            'Check your internet connection.';
      });
    }
  } finally {
    client.close();

    if (mounted) {
      setState(() {
        ratesLoading = false;
      });
    }
  }
}

Future<void> _openExchangeRateAttribution() async {
  final uri = Uri.parse('https://www.exchangerate-api.com/');

  await launchUrl(
    uri,
    mode: LaunchMode.externalApplication,
  );
}


Future<void> _processDueRecurringExpenses() async {
  final now = DateTime.now();
  bool changed = false;

  for (int i = 0; i < recurringExpenses.length; i++) {
    var expense = recurringExpenses[i];

    if (!expense.isActive) continue;

    while (!expense.nextDueDate.isAfter(now)) {
      final dueDate = expense.nextDueDate;

      final transactionId =
          'recurring_${expense.id}_${dueDate.year}_${dueDate.month}_${dueDate.day}';

      final alreadyRecorded = transactions.any(
        (t) => t.id == transactionId,
      );

      if (!alreadyRecorded) {
        transactions.add(
         MoneyTransaction(
  id: transactionId,
  title: expense.title,
  category: expense.category,
  amount: expense.amount,
  currency: expense.currency,

  isIncome: false,
  date: dueDate,
),
        );
      }

      expense = RecurringExpense(
        id: expense.id,
        title: expense.title,
        category: expense.category,
        amount: expense.amount,
        currency: expense.currency,
        frequency: expense.frequency,
        nextDueDate: _nextRecurringDate(
          dueDate,
          expense.frequency,
        ),
        isActive: expense.isActive,
      );

      recurringExpenses[i] = expense;
      changed = true;
    }
  }

  if (changed) {
    await _save();
  }
}



num get income => transactions
    .where((t) => t.isIncome)
    .fold<num>(
      0,
      (total, t) =>
          total + (_convertCurrency(
            t.amount,
            t.currency,
            selectedCurrency,
          ) ?? 0),
    );

num get expenses => transactions
    .where((t) => !t.isIncome)
    .fold<num>(
      0,
      (total, t) =>
          total + (_convertCurrency(
            t.amount,
            t.currency,
            selectedCurrency,
          ) ?? 0),
    );

num get walletBalance {
  return walletTransactions.fold<num>(
    0,
    (total, transaction) {
      final converted = _convertCurrency(
        transaction.amount,
        transaction.currency,
        selectedCurrency,
      ) ?? 0;

      return total + (transaction.isDeposit ? converted : -converted);
    },
  );
}

String money(num amount, {String? currencyCode}) {
  final code = currencyCode ?? selectedCurrency;

  final currencySymbol =
      currencies[code]?['symbol'] ?? code;

  final isNegative = amount < 0;
  final absoluteAmount = amount.abs();

  final formattedAmount = absoluteAmount.toStringAsFixed(
    absoluteAmount % 1 == 0 ? 0 : 2,
  );

  final parts = formattedAmount.split('.');
  final wholeNumber = parts[0];
  final decimalPart = parts.length > 1 ? '.${parts[1]}' : '';

  final out = StringBuffer();

  for (int i = 0; i < wholeNumber.length; i++) {
    out.write(wholeNumber[i]);

    final remaining = wholeNumber.length - i - 1;

    if (remaining > 0 && remaining % 3 == 0) {
      out.write(',');
    }
  }

  return '${isNegative ? '-' : ''}$currencySymbol ${out.toString()}$decimalPart';
}
  Future<void> _addTransaction() async {
    final result = await showModalBottomSheet<MoneyTransaction>(
      context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
  builder: (_) => AddTransactionSheet(
  currencySymbol: currencies[selectedCurrency]!['symbol']!,
  currencyCode: selectedCurrency,
),
    );
    if (result != null) {
      setState(() => transactions.insert(0, result));
      await _save();
    }
  }

  Future<void> _delete(MoneyTransaction t) async {
    setState(() => transactions.removeWhere((x) => x.id == t.id));
    await _save();
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Transaction deleted')),
    );
  }

  @override
  Widget build(BuildContext context) {
  final pages = [
  _dashboard(),
  _transactionsPage(),
  _budgetsPage(),
  _savingsPage(),
  _insightsPage(),
  _recurringPage(),
];
    return Scaffold(
     body: SafeArea(
  child: loading
      ? const Center(
          child: CircularProgressIndicator(color: emerald),
        )
      : Column(
          children: [
            Expanded(
              child: IndexedStack(
                index: selectedTab,
                children: pages,
              ),
            ),
            if (selectedTab == 0)
              const MoneyWiseBannerAd(),
          ],
        ),
),
      floatingActionButton: selectedTab == 0 || selectedTab == 1
        ? FloatingActionButton.extended(
            onPressed: _addTransaction, backgroundColor: emerald, foregroundColor: Colors.white,
            icon: const Icon(Icons.add), label: const Text('Add transaction', style: TextStyle(fontWeight: FontWeight.w700)))
        : null,
    
  bottomNavigationBar: NavigationBar(
  selectedIndex: selectedTab,
  onDestinationSelected: (i) => setState(() => selectedTab = i),
  backgroundColor: Colors.white,
  indicatorColor: paleGreen,
  destinations: const [
    NavigationDestination(
      icon: Icon(Icons.space_dashboard_outlined),
      selectedIcon: Icon(Icons.space_dashboard),
      label: 'Home',
    ),
    NavigationDestination(
      icon: Icon(Icons.receipt_long_outlined),
      selectedIcon: Icon(Icons.receipt_long),
      label: 'Activity',
    ),
    NavigationDestination(
      icon: Icon(Icons.account_balance_wallet_outlined),
      selectedIcon: Icon(Icons.account_balance_wallet),
      label: 'Budgets',
    ),
    NavigationDestination(
      icon: Icon(Icons.savings_outlined),
      selectedIcon: Icon(Icons.savings),
      label: 'Savings',
    ),
    NavigationDestination(
      icon: Icon(Icons.insights_outlined),
      selectedIcon: Icon(Icons.insights),
      label: 'Insights',
    ),
    NavigationDestination(
  icon: Icon(Icons.repeat),
  selectedIcon: Icon(Icons.repeat_on),
  label: 'Recurring',
),
      ],
),
    );
  }
  Future<void> _changeCurrency() async {
  final newCurrency = await showDialog<String>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text('Choose Your Currency'),
        content: DropdownButtonFormField<String>(
          initialValue: selectedCurrency,
          decoration: const InputDecoration(
            labelText: 'Preferred currency',
            border: OutlineInputBorder(),
          ),
          items: currencies.entries.map((entry) {
            return DropdownMenuItem<String>(
              value: entry.key,
              child: Text(
                '${entry.value['name']} (${entry.value['symbol']})',
              ),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              Navigator.pop(context, value);
            }
          },
        ),
      );
    },
  );

  if (newCurrency == null || !mounted) return;

  final prefs = await SharedPreferences.getInstance();

  await prefs.setString('moneywise_currency', newCurrency);

  if (!mounted) return;

  setState(() {
    selectedCurrency = newCurrency;
  });
}
  
  Widget _dashboard() {
   
final now = DateTime.now();

final monthTransactions = transactions.where((t) =>
    t.date.month == now.month &&
    t.date.year == now.year).toList();

final monthHasMissingRates = monthTransactions.any(
  (t) => _convertCurrency(
    t.amount,
    t.currency,
    selectedCurrency,
  ) == null,
);

final monthIn = monthTransactions
    .where((t) => t.isIncome)
    .fold<num>(
      0,
      (sum, t) => sum + (_convertCurrency(
        t.amount,
        t.currency,
        selectedCurrency,
      ) ?? 0),
    );

final monthOut = monthTransactions
    .where((t) => !t.isIncome)
    .fold<num>(
      0,
      (sum, t) => sum + (_convertCurrency(
        t.amount,
        t.currency,
        selectedCurrency,
      ) ?? 0),
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 110),
      children: [
        Row(children: [
          Container(width: 42, height: 42, decoration: BoxDecoration(color: paleGreen, borderRadius: BorderRadius.circular(14)),
            child: const Icon(Icons.account_balance_wallet_rounded, color: emerald)),
          const SizedBox(width: 11),
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('MoneyWise', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: ink)),
            Text('Your money, in good hands', style: TextStyle(fontSize: 12, color: muted)),
          ])),
          IconButton(onPressed: () => _showAbout(), icon: const Icon(Icons.info_outline, color: muted)),
        ]),
        const SizedBox(height: 16),

Align(
  alignment: Alignment.centerRight,
  child: OutlinedButton.icon(
    onPressed: _changeCurrency,
    icon: const Icon(Icons.currency_exchange, size: 18),
    label: Text(
      '${selectedCurrency}  ${currencies[selectedCurrency]!['symbol']}',
    ),
    style: OutlinedButton.styleFrom(
      foregroundColor: emerald,
      side: const BorderSide(color: emerald),
    ),
  ),
),

const SizedBox(height: 16),
Container(
  padding: const EdgeInsets.all(13),
  decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(14),
    border: Border.all(color: const Color(0xFFEDF1EE)),
  ),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Icon(
            ratesLoading
                ? Icons.sync
                : ratesError != null
                    ? Icons.warning_amber_rounded
                    : exchangeRates.length > 1
                        ? Icons.check_circle_outline
                        : Icons.info_outline,
            color: ratesError != null
                ? Colors.deepOrange
                : emerald,
            size: 19,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              ratesLoading
                  ? 'Updating exchange rates...'
                  : ratesError != null
                      ? ratesError!
                      : exchangeRates.length > 1
                          ? 'Exchange rates available'
                          : 'Exchange rates not loaded yet',
              style: const TextStyle(
                color: ink,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: ratesLoading
                ? null
                : () => _refreshExchangeRates(force: true),
            child: Text(
              ratesLoading ? 'Please wait' : 'Refresh rates',
              style: const TextStyle(color: emerald),
            ),
          ),
        ],
      ),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton(
          onPressed: _openExchangeRateAttribution,
          child: const Text(
            'Exchange-rate information and attribution',
            style: TextStyle(
              color: muted,
              fontSize: 11,
            ),
          ),
        ),
      ),
    ],
  ),
),

const SizedBox(height: 16),

Container(
  padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [emerald, deepGreen], begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(25),
            boxShadow: [BoxShadow(color: emerald.withOpacity(.18), blurRadius: 22, offset: const Offset(0, 10))],
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(
  children: [
    const Text(
      'TOTAL BALANCE',
      style: TextStyle(
        color: Colors.white70,
        fontSize: 11,
        letterSpacing: 1.3,
        fontWeight: FontWeight.w700,
      ),
    ),
    const Spacer(),
    IconButton(
      onPressed: () {
        setState(() {
          _hideBalance = !_hideBalance;
        });
      },
      icon: Icon(
        _hideBalance
            ? Icons.visibility_off_outlined
            : Icons.visibility_outlined,
        color: Colors.white70,
        size: 19,
      ),
    ),
  ],
),
                      const SizedBox(height: 12),
                      Text(
  _hideBalance ? '••••••••' : money(income - expenses),
  style: const TextStyle(
    color: Colors.white,
    fontSize: 31,
    fontWeight: FontWeight.w800,
    letterSpacing: -.7,
  ),
),
                       const SizedBox(height: 22),
            Container(height: 1, color: Colors.white24),
            const SizedBox(height: 16),
            Row(children: [
             Expanded(
  child: _balanceMini(
    Icons.south_west,
    'Income',
    _hideBalance ? '••••••' : money(income),
  ),
),
Expanded(
  child: _balanceMini(
    Icons.north_east,
    'Expenses',
    _hideBalance ? '••••••' : money(expenses),
  ),
),
            ]),
          ]),
        ),
        const SizedBox(height: 22),
        const Text('This month', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: ink)),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _monthCard('Money in', monthIn, Icons.trending_up, const Color(0xFF16865F))),
          const SizedBox(width: 12),
          Expanded(child: _monthCard('Money out', monthOut, Icons.trending_down, const Color(0xFFE07854))),
        ]),
        if (monthHasMissingRates)
  const Padding(
    padding: EdgeInsets.only(top: 10),
    child: Text(
      'Some transactions could not be converted. Connect to the internet to update exchange rates.',
      style: TextStyle(
        color: Colors.deepOrange,
        fontSize: 12,
      ),
    ),
  ),
        const SizedBox(height: 25),
        Row(children: [
          const Expanded(child: Text('Recent activity', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: ink))),
          TextButton(onPressed: () => setState(() => selectedTab = 1), child: const Text('See all', style: TextStyle(color: emerald, fontWeight: FontWeight.w700))),
        ]),
        if (transactions.isEmpty) _emptyState()
        else ...transactions.take(5).map((t) => _transactionTile(t, onDelete: () => _delete(t))),
      ],
    );
  }

  Widget _balanceMini(IconData icon, String label, String value) => Row(children: [
    Container(width: 30, height: 30, decoration: BoxDecoration(color: Colors.white.withOpacity(.15), borderRadius: BorderRadius.circular(10)), child: Icon(icon, size: 16, color: Colors.white)),
    const SizedBox(width: 9),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
      Text(value, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis),
    ])),
  ]);

 Widget _monthCard(String label, num amount, IconData icon, Color color) => Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(19), border: Border.all(color: const Color(0xFFEDF1EE))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Icon(icon, color: color, size: 18), const SizedBox(width: 7), Text(label, style: const TextStyle(color: muted, fontSize: 12, fontWeight: FontWeight.w600))]),
      const SizedBox(height: 10),
      Text(money(amount), style: const TextStyle(color: ink, fontSize: 17, fontWeight: FontWeight.w800)),
    ]),
  );

  Widget _transactionsPage() => ListView(
    padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
    children: [
      const Text('Activity', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w800, color: ink)),
      const SizedBox(height: 5),
      const Text('Every shilling, accounted for.', style: TextStyle(color: muted)),
      const SizedBox(height: 20),
      if (transactions.isEmpty) _emptyState()
      else ...transactions.map((t) => _transactionTile(t, onDelete: () => _delete(t))),
    ],
  );

  Widget _insightsPage() {
    final total = income + expenses;
    final expenseShare = total == 0 ? 0.0 : expenses / total;
   final expenseTransactions =
    transactions.where((t) => !t.isIncome).toList();

final hasMissingInsightRates = expenseTransactions.any(
  (t) => _convertCurrency(
    t.amount,
    t.currency,
    selectedCurrency,
  ) == null,
);

final byCategory = <String, num>{};

for (final t in expenseTransactions) {
  final converted = _convertCurrency(
    t.amount,
    t.currency,
    selectedCurrency,
  );

  if (converted != null) {
    byCategory[t.category] =
        (byCategory[t.category] ?? 0) + converted;
  }
}

final sorted = byCategory.entries.toList()
  ..sort((a, b) => b.value.compareTo(a.value));
    return ListView(padding: const EdgeInsets.all(20), children: [
      const Text('Insights', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w800, color: ink)),
      const SizedBox(height: 5),
    const Text('A clearer picture of your money.', style: TextStyle(color: muted)),
const SizedBox(height: 12),

if (hasMissingInsightRates)
  Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF3E0),
      borderRadius: BorderRadius.circular(12),
    ),
    child: const Text(
      'Some expenses could not be converted. Connect to the internet to update exchange rates.',
      style: TextStyle(
        color: Colors.deepOrange,
        fontSize: 12,
      ),
    ),
  ),

const SizedBox(height: 22),
      Container(padding: const EdgeInsets.all(19), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFEDF1EE))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Overall cash flow', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: ink)),
          const SizedBox(height: 17),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Income', style: TextStyle(color: muted)), Text(money(income), style: const TextStyle(color: emerald, fontWeight: FontWeight.w800)),
          ]),
          const SizedBox(height: 10),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Expenses', style: TextStyle(color: muted)), Text(money(expenses), style: const TextStyle(color: Color(0xFFE07854), fontWeight: FontWeight.w800)),
          ]),
          const SizedBox(height: 16),
          ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(value: expenseShare.clamp(0, 1), minHeight: 10, backgroundColor: paleGreen, color: const Color(0xFFE07854))),
          const SizedBox(height: 8),
          Text(total == 0 ? 'Add transactions to see your cash flow.' : '${(expenseShare * 100).round()}% of recorded money in and out is expenses.', style: const TextStyle(color: muted, fontSize: 12)),
        ]),
      ),
      const SizedBox(height: 20),
      const Text('Spending by category', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: ink)),
      const SizedBox(height: 10),
      if (sorted.isEmpty) const Padding(padding: EdgeInsets.all(18), child: Text('Your spending categories will appear here once you add expenses.', style: TextStyle(color: muted)))
      else ...sorted.map((e) => Padding(padding: const EdgeInsets.symmetric(vertical: 9), child: Row(children: [
        Expanded(child: Text(e.key, style: const TextStyle(color: ink, fontWeight: FontWeight.w600))),
        Text(money(e.value), style: const TextStyle(color: ink, fontWeight: FontWeight.w700)),
      ]))),
      const SizedBox(height: 18),
      const Text('Savings tip', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: ink)),
      const SizedBox(height: 8),
      Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: paleGreen, borderRadius: BorderRadius.circular(17)),
        child: const Text('Try recording each expense as soon as it happens. Small daily purchases can add up, and tracking them helps you make informed choices.', style: TextStyle(color: deepGreen, height: 1.45))),
    ]);
  }
  Widget _recurringPage() {
  return ListView(
    padding: const EdgeInsets.all(20),
    children: [
      const Text(
        'Recurring Expenses',
        style: TextStyle(
          fontSize: 27,
          fontWeight: FontWeight.w800,
          color: ink,
        ),
      ),
      const SizedBox(height: 5),
      const Text(
        'Keep track of bills and regular payments.',
        style: TextStyle(color: muted),
      ),
      const SizedBox(height: 22),
      Align(
  alignment: Alignment.centerRight,
  child: ElevatedButton.icon(
    onPressed: _addRecurringExpense,
    icon: const Icon(Icons.add),
    label: const Text('Add expense'),
    style: ElevatedButton.styleFrom(
      backgroundColor: emerald,
      foregroundColor: Colors.white,
    ),
  ),
),
const SizedBox(height: 16),

      if (recurringExpenses.isEmpty)
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFEDF1EE)),
          ),
          child: const Column(
            children: [
              Icon(Icons.repeat, size: 45, color: emerald),
              SizedBox(height: 12),
              Text(
                'No recurring expenses yet',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: ink,
                ),
              ),
              SizedBox(height: 7),
              Text(
                'Add regular payments such as rent, '
                'internet, electricity or subscriptions.',
                textAlign: TextAlign.center,
                style: TextStyle(color: muted),
              ),
            ],
          ),
        )
      else
        ...recurringExpenses.map((expense) {
          return Card(
            color: Colors.white,
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: paleGreen,
                child: Icon(Icons.repeat, color: emerald),
              ),
              title: Text(
                expense.title,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: ink,
                ),
              ),
              subtitle: Text(
                '${expense.category} • ${expense.frequency}',
              ),
             trailing: PopupMenuButton<String>(
  onSelected: (value) async {
    if (value == 'toggle') {
      setState(() {
        final index = recurringExpenses.indexWhere(
          (e) => e.id == expense.id,
        );

        if (index != -1) {
          final old = recurringExpenses[index];

          recurringExpenses[index] = RecurringExpense(
            id: old.id,
            title: old.title,
            category: old.category,
            amount: old.amount,
            frequency: old.frequency,
            nextDueDate: old.nextDueDate,
            isActive: !old.isActive,
          );
        }
      });

      await _save();
    }
    if (value == 'delete') {
  final confirm = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Delete recurring expense?'),
      content: Text(
        'Are you sure you want to delete ${expense.title}?',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text(
            'Delete',
            style: TextStyle(color: Colors.red),
          ),
        ),
      ],
    ),
  );

  if (confirm == true && mounted) {
    setState(() {
      recurringExpenses.removeWhere(
        (e) => e.id == expense.id,
      );
    });

    await _save();
  }
}
  },
itemBuilder: (context) => [
  PopupMenuItem(
    value: 'toggle',
    child: Text(
      expense.isActive ? 'Pause expense' : 'Resume expense',
    ),
  ),
  const PopupMenuItem(
    value: 'delete',
    child: Text(
      'Delete expense',
      style: TextStyle(color: Colors.red),
    ),
  ),
],
  child: Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Text(
       money(
  _convertCurrency(
        expense.amount,
        expense.currency,
        selectedCurrency,
      ) ??
      expense.amount,
  currencyCode: _convertCurrency(
        expense.amount,
        expense.currency,
        selectedCurrency,
      ) == null
      ? expense.currency
      : selectedCurrency,
),
        style: const TextStyle(
          fontWeight: FontWeight.w800,
          color: emerald,
        ),
      ),
      Text(
        expense.isActive ? 'Active' : 'Paused',
        style: TextStyle(
          fontSize: 11,
          color: expense.isActive ? emerald : Colors.orange,
        ),
      ),
    ],
  ),
),
            ),
          );
        }),
    ],
  );
}
Future<void> _addRecurringExpense() async {
  final titleController = TextEditingController();
  final amountController = TextEditingController();

  String category = 'Bills';
  String frequency = 'Monthly';
  DateTime nextDueDate = DateTime.now();

  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text('Add recurring expense'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'Expense name',
                      hintText: 'e.g. House rent',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
  controller: amountController,
  keyboardType: const TextInputType.numberWithOptions(
    decimal: true,
  ),
  decoration: InputDecoration(
    labelText: 'Amount',
    prefixText: '${currencies[selectedCurrency]!['symbol']} ',
  ),
),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: category,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                    ),
                    items: [
                      'Food',
                      'Transport',
                      'Rent',
                      'Shopping',
                      'Bills',
                      'Health',
                      'Education',
                      'Other',
                    ].map((item) {
                      return DropdownMenuItem(
                        value: item,
                        child: Text(item),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => category = value);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: frequency,
                    decoration: const InputDecoration(
                      labelText: 'Frequency',
                    ),
                    items: ['Weekly', 'Monthly', 'Yearly']
                        .map((item) {
                      return DropdownMenuItem(
                        value: item,
                        child: Text(item),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => frequency = value);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Next payment date'),
                    subtitle: Text(
                      '${nextDueDate.day}/${nextDueDate.month}/${nextDueDate.year}',
                    ),
                    trailing: const Icon(Icons.calendar_month),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: dialogContext,
                        initialDate: nextDueDate,
                        firstDate: DateTime.now(),
                        lastDate: DateTime(2100),
                      );

                      if (picked != null) {
                        setDialogState(() => nextDueDate = picked);
                      }
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                 final amount = num.tryParse(
  amountController.text.trim(),
);

               if (titleController.text.trim().isEmpty ||
    amount == null ||
    !amount.isFinite ||
    amount <= 0) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text(
        'Enter an expense name and a valid amount.',
      ),
    ),
  );
  return;
}  

                  Navigator.pop(dialogContext, true);
                },
                child: const Text('Save'),
              ),
            ],
          );
        },
      );
    },
  );

  if (result == true && mounted) {
   final amount = num.parse(amountController.text.trim());

    setState(() {
      recurringExpenses.add(
        RecurringExpense(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          title: titleController.text.trim(),
          category: category,
          amount: amount,
          currency: selectedCurrency,
          frequency: frequency,
          
          nextDueDate: nextDueDate,
        ),
      );
    });

    await _save();
  }

  titleController.dispose();
  amountController.dispose();
}
  

Widget _budgetsPage() {
  final now = DateTime.now();

  final currentBudgets = budgets.where(
    (b) => b.month == now.month && b.year == now.year,
  ).toList();

  return ListView(
    padding: const EdgeInsets.all(20),
    children: [
      const Text(
        'My Budgets',
        style: TextStyle(
          fontSize: 27,
          fontWeight: FontWeight.w800,
          color: ink,
        ),
      ),
      const SizedBox(height: 5),
      const Text(
        'Plan your spending and stay in control.',
        style: TextStyle(color: muted),
      ),
      const SizedBox(height: 22),

      if (currentBudgets.isEmpty)
        Container(
          padding: const EdgeInsets.all(25),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFEDF1EE)),
          ),
          child: const Column(
            children: [
              Icon(Icons.account_balance_wallet_outlined,
                  size: 45, color: emerald),
              SizedBox(height: 12),
              Text(
                'No budgets yet',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: ink,
                ),
              ),
              SizedBox(height: 7),
              Text(
                'Create your first monthly budget to start managing your spending.',
                textAlign: TextAlign.center,
                style: TextStyle(color: muted, height: 1.4),
              ),
            ],
          ),
        )
      else
        ...currentBudgets.map((budget) {
      final budgetTransactions = transactions.where((t) =>
    !t.isIncome &&
    t.category == budget.category &&
    t.date.month == now.month &&
    t.date.year == now.year).toList();

final convertedLimit = _convertCurrency(
  budget.monthlyLimit,
  budget.currency,
  selectedCurrency,
);

final hasMissingRates = convertedLimit == null ||
    budgetTransactions.any(
      (t) => _convertCurrency(
        t.amount,
        t.currency,
        selectedCurrency,
      ) == null,
    );

final budgetLimit = convertedLimit ?? 0;

final spent = budgetTransactions.fold<num>(
  0,
  (sum, t) =>
      sum + (_convertCurrency(
        t.amount,
        t.currency,
        selectedCurrency,
      ) ?? 0),
);

final percentage = budgetLimit > 0 && !hasMissingRates
    ? spent / budgetLimit
    : 0.0;

final isOverBudget = !hasMissingRates &&
    spent >= budgetLimit;

final isNearLimit = !hasMissingRates &&
    percentage >= 0.8 &&
    !isOverBudget;

final progress = budgetLimit <= 0 || hasMissingRates
    ? 0.0
    : (spent / budgetLimit).clamp(0.0, 1.0);

final remaining = budgetLimit - spent;

          return Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFEDF1EE)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
              Row(
  mainAxisAlignment: MainAxisAlignment.spaceBetween,
  children: [
    Text(
      budget.category,
      style: const TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w800,
        color: ink, 
      ),
    ),
   Row(
  mainAxisSize: MainAxisSize.min,
  children: [
    IconButton(
      onPressed: () => _editBudget(budget),
      icon: const Icon(
        Icons.edit_outlined,
        color: emerald,
      ),
      tooltip: 'Edit budget',
    ),
    IconButton(
    onPressed: () => _deleteBudget(budget),
      icon: const Icon(
        Icons.delete_outline,
        color: Colors.red,
      ),
      tooltip: 'Delete budget',
    ),
  ],
),
  ],
),

const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: progress,
                  minHeight: 9,
                  backgroundColor: paleGreen,
                  color: spent > budget.monthlyLimit
                      ? Colors.red
                      : emerald,
                ),
                if (hasMissingRates) ...[
  const SizedBox(height: 10),
  const Text(
    'Some expenses could not be converted. Connect to the internet to update exchange rates.',
    style: TextStyle(
      color: Colors.deepOrange,
      fontSize: 12,
    ),
  ),
],

if (isOverBudget) ...[
  const SizedBox(height: 10),
  const Text(
    '⚠️ Budget limit reached or exceeded!',
    style: TextStyle(
      color: Colors.red,
      fontWeight: FontWeight.bold,
    ),
  ),
] else if (isNearLimit) ...[
  const SizedBox(height: 10),
  const Text(
    '⚠️ Warning: You have used 80% or more of this budget.',
    style: TextStyle(
      color: Colors.orange,
      fontWeight: FontWeight.bold,
    ),
  ),
],

                const SizedBox(height: 12),
          Text('Budget: ${money(budgetLimit)}'),
Text('Spent: ${money(spent)}'),
             Text(
  remaining >= 0
      ? 'Remaining: ${money(remaining)}'
      : 'Over budget by: ${money(-remaining)}',
  style: TextStyle(
    color: remaining < 0 ? Colors.red : emerald,
    fontWeight: FontWeight.w700,
  ),
), 
                  
              
              ],
            ),
          );
        }),
    ],
  );
}

Future<void> _addBudget() async {
  final amountController = TextEditingController();
  String selectedCategory = 'Food';
 num? budgetAmount;

  final categories = [
    'Food',
    'Transport',
    'Rent',
    'Shopping',
    'Bills',
    'Health',
    'Education',
    'Other',
  ];

  try {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, updateDialog) {
            return AlertDialog(
              title: const Text('Create monthly budget'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: selectedCategory,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                    ),
                    items: categories.map((category) {
                      return DropdownMenuItem<String>(
                        value: category,
                        child: Text(category),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        updateDialog(() {
                          selectedCategory = value;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 15),
                 TextField(
  controller: amountController,
  keyboardType: const TextInputType.numberWithOptions(decimal: true),
  decoration: InputDecoration(
    labelText: 'Monthly limit',
    hintText: 'e.g. 5000.50',
    prefixText: '${currencies[selectedCurrency]!['symbol']} ',
  ),
),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext, false);
                  },
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                  final amount = num.tryParse(
  amountController.text.trim(),
);

if (amount == null || !amount.isFinite || amount <= 0) {
  return;
}

                    budgetAmount = amount;
                    Navigator.pop(dialogContext, true);
                  },
                  child: const Text('Save budget'),
                ),
              ],
            );
          },
        );
      },
    );

    if (!mounted) return;

    if (confirmed == true && budgetAmount != null) {
      final now = DateTime.now();

      final alreadyExists = budgets.any(
        (b) =>
            b.category == selectedCategory &&
            b.month == now.month &&
            b.year == now.year,
      );

      if (alreadyExists) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'A budget for this category already exists this month.',
            ),
          ),
        );
        return;
      }

      setState(() {
        budgets.add(
        MoneyBudget(
  id: DateTime.now().microsecondsSinceEpoch.toString(),
  category: selectedCategory,
  monthlyLimit: budgetAmount!,
  currency: selectedCurrency,
  month: now.month,
  year: now.year,
),
        );
      });

      await _save();
    }
  } finally {
    amountController.dispose();
  }
}


Future<void> _editBudget(MoneyBudget budget) async {
  final amountController = TextEditingController(
    text: budget.monthlyLimit.toString(),
  );

  final categories = [
    'Food',
    'Transport',
    'Rent',
    'Shopping',
    'Bills',
    'Health',
    'Education',
    'Other',
  ];

  if (!categories.contains(budget.category)) {
    categories.add(budget.category);
  }

  String selectedCategory = budget.category;
num? newAmount;

  try {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, updateDialog) {
            return AlertDialog(
              title: Text('Edit ${budget.category} budget'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: selectedCategory,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                    ),
                    items: categories.map((category) {
                      return DropdownMenuItem<String>(
                        value: category,
                        child: Text(category),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        updateDialog(() {
                          selectedCategory = value;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 15),
                 TextField(
  controller: amountController,
  keyboardType: const TextInputType.numberWithOptions(decimal: true),
  decoration: InputDecoration(
    labelText: 'Monthly limit',
    prefixText: '${currencies[selectedCurrency]!['symbol']} ',
  ),
),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext, false);
                  },
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                   final amount = num.tryParse(
  amountController.text.trim(),
);

if (amount == null || !amount.isFinite || amount <= 0) {
  return;
}

                    newAmount = amount;
                    Navigator.pop(dialogContext, true);
                  },
                  child: const Text('Update budget'),
                ),
              ],
            );
          },
        );
      },
    );

    if (!mounted) return;

    if (confirmed == true && newAmount != null) {
      final duplicateExists = budgets.any(
        (b) =>
            b.id != budget.id &&
            b.category == selectedCategory &&
            b.month == budget.month &&
            b.year == budget.year,
      );

      if (duplicateExists) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'A budget for this category already exists this month.',
            ),
          ),
        );
        return;
      }

      setState(() {
        final index = budgets.indexWhere(
          (b) => b.id == budget.id,
        );

        if (index != -1) {
         budgets[index] = MoneyBudget(
  id: budget.id,
  category: selectedCategory,
  monthlyLimit: newAmount!,
  currency: budget.currency,
  month: budget.month,
  year: budget.year,
);
        }
      });

      await _save();
    }
  } finally {
    amountController.dispose();
  }
}



Future<void> _deleteBudget(MoneyBudget budget) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Delete budget?'),
        content: Text(
          'Are you sure you want to delete the ${budget.category} budget?',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () =>
                Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      );
    },
  );

  if (confirmed == true) {
    setState(() {
      budgets.removeWhere((b) => b.id == budget.id);
    });

    await _save();
  }
}



Widget _savingsPage() {
  return ListView(
    padding: const EdgeInsets.all(20),
    children: [
      const Text(
        'My Savings Goals',
        style: TextStyle(
          fontSize: 27,
          fontWeight: FontWeight.w800,
          color: ink,
        ),
      ),
      const SizedBox(height: 5),
      const Text(
        'Turn your dreams into achievable targets.',
        style: TextStyle(color: muted),
      ),
      const SizedBox(height: 22),
ElevatedButton.icon(
  onPressed: _addSavingsGoal,
  icon: const Icon(Icons.add),
  label: const Text('Create savings goal'),
  style: ElevatedButton.styleFrom(
    backgroundColor: emerald,
    foregroundColor: Colors.white,
    padding: const EdgeInsets.symmetric(vertical: 14),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    ),
  ),
),
const SizedBox(height: 18),

      ElevatedButton.icon(
  onPressed: _addBudget,
  icon: const Icon(Icons.add),
  label: const Text('Create budget'),
  style: ElevatedButton.styleFrom(
    backgroundColor: emerald,
    foregroundColor: Colors.white,
    padding: const EdgeInsets.symmetric(vertical: 14),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    ),
  ),
),
const SizedBox(height: 18),
// FLEXIBLE SAVINGS WALLET
Container(
  padding: const EdgeInsets.all(20),
  decoration: BoxDecoration(
    color: deepGreen,
    borderRadius: BorderRadius.circular(20),
  ),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Row(
        children: [
          Icon(Icons.account_balance_wallet,
              color: Colors.white, size: 25),
          SizedBox(width: 10),
          Text(
            'Flexible Savings Wallet',
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
      const SizedBox(height: 18),
      const Text(
        'Available savings balance',
        style: TextStyle(color: Colors.white70),
      ),
      const SizedBox(height: 5),
      Text(
        money(walletBalance),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 29,
          fontWeight: FontWeight.w800,
        ),
      ),
      if (walletTransactions.any(
  (t) => _convertCurrency(
    t.amount,
    t.currency,
    selectedCurrency,
  ) == null,
))
  const Padding(
    padding: EdgeInsets.only(top: 8),
    child: Text(
      'Some wallet transactions could not be converted. Connect to the internet to update exchange rates.',
      style: TextStyle(
        color: Colors.orangeAccent,
        fontSize: 12,
      ),
    ),
  ),
      const SizedBox(height: 20),
      Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: _addWalletDeposit,
              icon: const Icon(Icons.add),
              label: const Text('Deposit'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: deepGreen,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: _addWalletWithdrawal,
              icon: const Icon(Icons.remove),
              label: const Text('Withdraw'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    ],
  ),
),
const SizedBox(height: 22),


      if (savingsGoals.isEmpty)
        Container(
          padding: const EdgeInsets.all(25),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFEDF1EE)),
          ),
          child: const Column(
            children: [
              Icon(Icons.savings_outlined, size: 48, color: emerald),
              SizedBox(height: 12),
              Text(
                'No savings goals yet',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: ink,
                ),
              ),
              SizedBox(height: 7),
              Text(
                'Start by creating a goal for something you want to achieve.',
                textAlign: TextAlign.center,
                style: TextStyle(color: muted, height: 1.4),
              ),
            ],
          ),
        )
      else
        ...savingsGoals.map((goal) {
          final progress = goal.targetAmount <= 0
              ? 0.0
              : (goal.savedAmount / goal.targetAmount)
                  .clamp(0.0, 1.0);

          final remaining = goal.targetAmount - goal.savedAmount;

          return Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFEDF1EE)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  goal.name,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: progress,
                  minHeight: 9,
                  backgroundColor: paleGreen,
                  color: emerald,
                ),

                const SizedBox(height: 12),
               Text('Target: ${money(goal.targetAmount, currencyCode: goal.currency)}'),
Text('Saved: ${money(goal.savedAmount, currencyCode: goal.currency)}'),
                Text(
  remaining > 0
      ? 'Still needed: ${money(remaining, currencyCode: goal.currency)}'
      : 'Goal achieved!',
  style: const TextStyle(
    color: emerald,
    fontWeight: FontWeight.w700,
  ),
),
                const SizedBox(height: 6),
                Text(
                  '${(progress * 100).round()}% completed',
                  style: const TextStyle(color: muted),
                ),

const SizedBox(height: 12),
OutlinedButton.icon(
  onPressed: () => _addSavingsContribution(goal),
  icon: const Icon(Icons.add_circle_outline),
  label: const Text('Add savings'),
  style: OutlinedButton.styleFrom(
    foregroundColor: emerald,
    side: const BorderSide(color: emerald),
  ),
),

              ],
            ),
          );
        }),
    ],
  );
}
Future<void> _addWalletDeposit() async {
  final amountController = TextEditingController();
  final noteController = TextEditingController();

  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Deposit into savings'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
        TextField(
  controller: amountController,
  keyboardType: const TextInputType.numberWithOptions(
    decimal: true,
  ),
  decoration: InputDecoration(
    labelText: 'Amount',
    prefixText: '${currencies[selectedCurrency]!['symbol']} ',
  ),
),
          const SizedBox(height: 12),
          TextField(
            controller: noteController,
            decoration: const InputDecoration(
              labelText: 'Note (optional)',
              hintText: 'e.g. Monthly savings',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            final amount = num.tryParse(
  amountController.text.trim(),
);

if (amount == null || !amount.isFinite || amount <= 0) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Enter a valid deposit amount.'),
                ),
              );
              return;
            }

            Navigator.pop(dialogContext, true);
          },
          child: const Text('Deposit'),
        ),
      ],
    ),
  );

  if (result == true && mounted) {
   final amount = num.parse(amountController.text.trim());

    setState(() {
      walletTransactions.add(
        WalletTransaction(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          amount: amount,
          currency: selectedCurrency,
          isDeposit: true,
          note: noteController.text.trim(),
          date: DateTime.now(),
        ),
      );
    });

    await _save();
  }

  amountController.dispose();
  noteController.dispose();
}

Future<void> _addWalletWithdrawal() async {
  final amountController = TextEditingController();
  final noteController = TextEditingController();

  final hasMissingWalletRates = walletTransactions.any(
    (transaction) => _convertCurrency(
      transaction.amount,
      transaction.currency,
      selectedCurrency,
    ) == null,
  );

  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Withdraw from savings'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Available balance: ${money(walletBalance)}',
            style: const TextStyle(
              color: emerald,
              fontWeight: FontWeight.w700,
            ),
          ),

          if (hasMissingWalletRates) ...[
            const SizedBox(height: 10),
            const Text(
              'Some savings currencies cannot currently be converted. '
              'Connect to the internet to update exchange rates before withdrawing.',
              style: TextStyle(
                color: Colors.deepOrange,
                fontSize: 12,
              ),
            ),
          ],

          const SizedBox(height: 12),

          TextField(
            controller: amountController,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
            ),
            decoration: InputDecoration(
              labelText: 'Amount',
              prefixText:
                  '${currencies[selectedCurrency]!['symbol']} ',
            ),
          ),

          const SizedBox(height: 12),

          TextField(
            controller: noteController,
            decoration: const InputDecoration(
              labelText: 'Note (optional)',
              hintText: 'e.g. Emergency withdrawal',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Cancel'),
        ),

        ElevatedButton(
          onPressed: hasMissingWalletRates
              ? null
              : () {
                  final amount = num.tryParse(
                    amountController.text.trim(),
                  );

                  if (amount == null ||
                      !amount.isFinite ||
                      amount <= 0) {
                    ScaffoldMessenger.of(dialogContext).showSnackBar(
                      const SnackBar(
                        content: Text('Enter a valid withdrawal amount.'),
                      ),
                    );
                    return;
                  }

                  if (amount > walletBalance) {
                    ScaffoldMessenger.of(dialogContext).showSnackBar(
                      const SnackBar(
                        content: Text('Insufficient savings balance.'),
                      ),
                    );
                    return;
                  }

                  Navigator.pop(dialogContext, true);
                },
          child: const Text('Withdraw'),
        ),
      ],
    ),
  );

  if (result == true && mounted) {
    final amount = num.parse(amountController.text.trim());

    setState(() {
      walletTransactions.add(
        WalletTransaction(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          amount: amount,
          currency: selectedCurrency,
          isDeposit: false,
          note: noteController.text.trim(),
          date: DateTime.now(),
        ),
      );
    });

    await _save();
  }

  amountController.dispose();
  noteController.dispose();
}


Future<void> _addSavingsGoal() async {
  final nameController = TextEditingController();
  final targetController = TextEditingController();

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Create savings goal'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Goal name',
                hintText: 'e.g. Buy a laptop',
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: targetController,
             keyboardType: const TextInputType.numberWithOptions(
  decimal: true,
),
decoration: InputDecoration(
  labelText: 'Target amount',
  hintText: 'e.g. 50000.50',
  prefixText: '${currencies[selectedCurrency]!['symbol']} ',
),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final name = nameController.text.trim();
              final amount = num.tryParse(
  targetController.text.trim(),
);
            if (name.isEmpty ||
    amount == null ||
    !amount.isFinite ||
    amount <= 0) {
                return;
              }

              Navigator.pop(dialogContext, true);
            },
            child: const Text('Create goal'),
          ),
        ],
      );
    },
  );

  final name = nameController.text.trim();
 final target = num.tryParse(targetController.text.trim());

  nameController.dispose();
  targetController.dispose();

  if (confirmed == true && target != null && name.isNotEmpty) {
    setState(() {
      savingsGoals.add(
     SavingsGoal(
  id: DateTime.now().microsecondsSinceEpoch.toString(),
  name: name,
  targetAmount: target,
  savedAmount: 0,
  currency: selectedCurrency,
),  
      );
    });

    await _save();
  }
}

Future<void> _addSavingsContribution(SavingsGoal goal) async {
  final amountController = TextEditingController();

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: Text('Add to ${goal.name}'),
        content: TextField(
          controller: amountController,
         keyboardType: const TextInputType.numberWithOptions(
  decimal: true,
),
decoration: InputDecoration(
  labelText: 'Amount saved',
  hintText: 'e.g. 1000.50',
 prefixText: '${currencies[goal.currency]?['symbol'] ?? goal.currency} ',
),
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
             final amount = num.tryParse(
  amountController.text.trim(),
); 

             if (amount == null || !amount.isFinite || amount <= 0) {
                return;
              }

              Navigator.pop(dialogContext, true);
            },
            child: const Text('Add money'),
          ),
        ],
      );
    },
  );

 final amount = num.tryParse(amountController.text.trim());
  amountController.dispose();

  if (confirmed == true && amount != null && amount > 0) {
    setState(() {
      final index = savingsGoals.indexWhere(
        (g) => g.id == goal.id,
      );

      if (index != -1) {
        final oldGoal = savingsGoals[index];

       savingsGoals[index] = SavingsGoal(
  id: oldGoal.id,
  name: oldGoal.name,
  targetAmount: oldGoal.targetAmount,
  savedAmount: oldGoal.savedAmount + amount,
  currency: oldGoal.currency,
  deadline: oldGoal.deadline,
);
      }
    });

    await _save();
  }
}



  
    

  Widget _transactionTile(MoneyTransaction t, {required VoidCallback onDelete}) {
    final positive = t.isIncome;
    final icon = categoryIcon(t.category);
    return Dismissible(
      key: ValueKey(t.id), direction: DismissDirection.endToStart,
      background: Container(margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.only(right: 20), alignment: Alignment.centerRight, decoration: BoxDecoration(color: const Color(0xFFFFE9E4), borderRadius: BorderRadius.circular(17)), child: const Icon(Icons.delete_outline, color: Colors.red)),
      onDismissed: (_) => onDelete(),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(17), border: Border.all(color: const Color(0xFFEDF1EE))),
        child: Row(children: [
          Container(width: 43, height: 43, decoration: BoxDecoration(color: positive ? paleGreen : const Color(0xFFFFF0EA), borderRadius: BorderRadius.circular(14)), child: Icon(icon, color: positive ? emerald : const Color(0xFFE07854))),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t.title, style: const TextStyle(fontWeight: FontWeight.w700, color: ink)),
            const SizedBox(height: 3),
            Text('${t.category} • ${t.date.day}/${t.date.month}/${t.date.year}', style: const TextStyle(fontSize: 11, color: muted)),
          ])),
 Text(
  '${positive ? '+' : '-'}${money(
  _convertCurrency(
        t.amount,
        t.currency,
        selectedCurrency,
      ) ??
      t.amount,
  currencyCode: _convertCurrency(
        t.amount,
        t.currency,
        selectedCurrency,
      ) ==
      null
      ? t.currency
      : selectedCurrency,
)}',
  style: TextStyle(
    fontWeight: FontWeight.w800,
    color: positive ? emerald : ink,
    fontSize: 13,
  ),
),
        ]),
      ),
    );
  }

  Widget _emptyState() => Container(
    padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFEDF1EE))),
    child: const Column(children: [
      Icon(Icons.receipt_long_outlined, size: 42, color: emerald),
      SizedBox(height: 12),
      Text('No transactions yet', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: ink)),
      SizedBox(height: 5),
      Text('Tap “Add transaction” to record your first income or expense.', textAlign: TextAlign.center, style: TextStyle(color: muted, height: 1.4)),
    ]),
  );

  void _showAbout() => showAboutDialog(context: context, applicationName: 'MoneyWise',
    applicationVersion: '1.0.0', applicationLegalese: 'Offline-first money tracking in Kenyan Shillings.');
}

IconData categoryIcon(String category) {
  switch (category) {
    case 'Food': return Icons.restaurant_outlined;
    case 'Transport': return Icons.directions_bus_outlined;
    case 'Rent': return Icons.home_outlined;
    case 'Shopping': return Icons.shopping_bag_outlined;
    case 'Bills': return Icons.receipt_outlined;
    case 'Salary': return Icons.work_outline;
    case 'Business': return Icons.storefront_outlined;
    case 'Health': return Icons.health_and_safety_outlined;
    case 'Education': return Icons.school_outlined;
    default: return Icons.category_outlined;
  }
}

class AddTransactionSheet extends StatefulWidget {
 final String currencySymbol;
final String currencyCode;

const AddTransactionSheet({
  super.key,
  required this.currencySymbol,
  required this.currencyCode,
});
  @override
  State<AddTransactionSheet> createState() => _AddTransactionSheetState();
}

class _AddTransactionSheetState extends State<AddTransactionSheet> {
  final formKey = GlobalKey<FormState>();
  final titleController = TextEditingController();
  final amountController = TextEditingController();
  bool isIncome = false;
  String category = 'Food';
  DateTime date = DateTime.now();

  final expenseCategories = ['Food', 'Transport', 'Rent', 'Shopping', 'Bills', 'Health', 'Education', 'Other'];
  final incomeCategories = ['Salary', 'Business', 'Gift', 'Allowance', 'Other'];

  @override
  void dispose() { titleController.dispose(); amountController.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final categories = isIncome ? incomeCategories : expenseCategories;
    if (!categories.contains(category)) category = categories.first;
    return Container(
      padding: EdgeInsets.fromLTRB(22, 12, 22, MediaQuery.of(context).viewInsets.bottom + 24),
      decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      child: SingleChildScrollView(child: Form(key: formKey, child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Center(child: Container(width: 42, height: 4, decoration: BoxDecoration(color: const Color(0xFFDDE5DF), borderRadius: BorderRadius.circular(5)))),
          const SizedBox(height: 20),
          const Text('Add transaction', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: ink)),
          const SizedBox(height: 17),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, label: Text('Expense'), icon: Icon(Icons.north_east)),
              ButtonSegment(value: true, label: Text('Income'), icon: Icon(Icons.south_west)),
            ],
            selected: {isIncome}, onSelectionChanged: (s) => setState(() { isIncome = s.first; category = (isIncome ? incomeCategories : expenseCategories).first; }),
          ),
          const SizedBox(height: 16),
          TextFormField(controller: titleController, textCapitalization: TextCapitalization.sentences,
            decoration: _decoration('Description', Icons.edit_outlined, hint: 'e.g. Lunch or monthly salary'),
            validator: (v) => v == null || v.trim().isEmpty ? 'Please enter a description' : null),
          const SizedBox(height: 12),
         TextFormField(
  controller: amountController,
  keyboardType: const TextInputType.numberWithOptions(decimal: true),
  decoration: _decoration(
  'Amount (${widget.currencySymbol})',
    Icons.payments_outlined,
    hint: 'e.g. 500.50',
  ),
  validator: (v) {
    final n = num.tryParse(v?.trim() ?? '');
    if (n == null || !n.isFinite || n <= 0) {
      return 'Enter a valid amount greater than zero';
    }
    return null;
  },
),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: category, decoration: _decoration('Category', Icons.grid_view_outlined),
            items: categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
            onChanged: (v) => setState(() => category = v ?? categories.first)),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () async {
              final picked = await showDatePicker(context: context, initialDate: date, firstDate: DateTime(2000), lastDate: DateTime.now());
              if (picked != null) setState(() => date = picked);
            },
            icon: const Icon(Icons.calendar_today_outlined), label: Text('Date: ${date.day}/${date.month}/${date.year}'),
          ),
          const SizedBox(height: 18),
          SizedBox(width: double.infinity, child: FilledButton(
            style: FilledButton.styleFrom(backgroundColor: emerald, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16)),
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              Navigator.pop(context, MoneyTransaction(
                id: DateTime.now().microsecondsSinceEpoch.toString(),
                title: titleController.text.trim(), category: category,
              amount: num.parse(amountController.text.trim()),
currency: widget.currencyCode,
isIncome: isIncome,
date: date,
              ));
            },
            child: const Text('Save transaction', style: TextStyle(fontWeight: FontWeight.w800)),
          )),
        ],
      ))),
    );
  }

  InputDecoration _decoration(String label, IconData icon, {String? hint}) => InputDecoration(
    labelText: label, hintText: hint, prefixIcon: Icon(icon, color: emerald),
    filled: true, fillColor: const Color(0xFFF7FAF8),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFEDF1EE))),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: emerald, width: 1.5)),
  );
}
