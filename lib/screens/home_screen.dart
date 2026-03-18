import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/rate_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _amountController = TextEditingController();

  String fromCurrency = 'EUR';
  String toCurrency = 'USD';

  // добавляем флаги
  final Map<String, String> currencyFlags = {
    'EUR': '🇪🇺',
    'USD': '🇺🇸',
    'GBP': '🇬🇧',
    'JPY': '🇯🇵',
    'AUD': '🇦🇺',
    'CAD': '🇨🇦',
    'CHF': '🇨🇭',
    'CNY': '🇨🇳',
  };

  final List<String> currencies = [
    'EUR', 'USD', 'GBP', 'JPY', 'AUD', 'CAD', 'CHF', 'CNY'
  ];

  double rate = 0.0;
  double result = 0.0;

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    fetchRate();
  }

  Future<void> fetchRate() async {
    setState(() {
      isLoading = true;
    });

    try {
      RateModel model =
      await ApiService.fetchRate(fromCurrency, toCurrency);
      setState(() {
        rate = model.rate;
      });
      convert(); // ✅ авто-конвертация после обновления курса
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error fetching rate')),
      );
    }

    setState(() {
      isLoading = false;
    });
  }

  void convert() {
    double amount = double.tryParse(_amountController.text) ?? 0.0;
    setState(() {
      result = double.parse((amount * rate).toStringAsFixed(2));
    });
  }

  void swapCurrencies() {
    setState(() {
      String temp = fromCurrency;
      fromCurrency = toCurrency;
      toCurrency = temp;
    });
    fetchRate();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Center(child: Text('Currency Converter')),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: fromCurrency,
                      items: currencies
                          .map((c) => DropdownMenuItem(
                        value: c,
                        child: Text('${currencyFlags[c]} $c'),
                      ))
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          fromCurrency = value!;
                        });
                        fetchRate();
                      },
                      decoration: const InputDecoration(
                        labelText: 'From',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton(
                    icon: const Icon(Icons.swap_horiz),
                    onPressed: swapCurrencies,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: toCurrency,
                      items: currencies
                          .map((c) => DropdownMenuItem(
                        value: c,
                        child: Text('${currencyFlags[c]} $c'),
                      ))
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          toCurrency = value!;
                        });
                        fetchRate();
                      },
                      decoration: const InputDecoration(
                        labelText: 'To',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              TextField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Enter amount',
                ),
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => convert(), // ✅ авто-конвертация
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 60, // ✅ делаем такую же высоту, как поле ввода
                child: ElevatedButton(
                  onPressed: convert,
                  child: const Text('Convert'),
                ),
              ),

              const SizedBox(height: 20),

              if (isLoading)
                const CircularProgressIndicator()
              else
                Column(
                  children: [
                    Text('Rate: ${rate.toStringAsFixed(4)}'),
                    const SizedBox(height: 10),
                    Text(
                      'Result: ${result.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}