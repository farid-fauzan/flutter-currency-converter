import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/currency_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _amountController =
      TextEditingController(text: '1.00');
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<CurrencyProvider>(context, listen: false).init();
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  String _formatResult(double number) {
    final parts = number.toStringAsFixed(2).split('.');
    final intPart = parts[0].replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );
    return '$intPart,${parts[1]}';
  }

  void _handleConvert(CurrencyProvider provider) {
    setState(() => _submitted = true);
    final amountValid = provider.amount > 0;
    final fromValid = provider.currencies.containsKey(provider.fromCurrency);
    final toValid = provider.currencies.containsKey(provider.toCurrency);
    if (amountValid && fromValid && toValid) {
      provider.convert();
    }
  }

  void _showCurrencyPicker(
    BuildContext context,
    Map<String, String> currencies,
    void Function(String) onSelected,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => _CurrencySearchSheet(
        currencies: currencies,
        onSelected: onSelected,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2EDE4),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Konversi mata uang',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        leading: Builder(
          builder: (ctx) => IconButton(
            icon: const Icon(Icons.menu, color: Colors.black87),
            onPressed: () => Scaffold.of(ctx).openDrawer(),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.history, color: Colors.black87),
            tooltip: 'Riwayat',
            onPressed: () => Navigator.pushNamed(context, '/history'),
          ),
        ],
      ),
      drawer: _buildFavoritesDrawer(),
      body: Consumer<CurrencyProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.currencies.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          final amountError = _submitted && provider.amount <= 0
              ? 'Nominal harus lebih dari 0'
              : null;
          final fromError = _submitted &&
                  !provider.currencies.containsKey(provider.fromCurrency)
              ? 'Pilih mata uang asal'
              : null;
          final toError = _submitted &&
                  !provider.currencies.containsKey(provider.toCurrency)
              ? 'Pilih mata uang tujuan'
              : null;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _label('Nominal'),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _amountController,
                      keyboardType: const TextInputType.numberWithOptions(
                          decimal: true),
                      decoration: InputDecoration(
                        prefixIcon:
                            const Icon(Icons.monetization_on_outlined),
                        errorText: amountError,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(
                            color: amountError != null
                                ? Colors.red
                                : Colors.grey.shade400,
                          ),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 14),
                      ),
                      onChanged: (value) {
                        final parsed = double.tryParse(value) ?? 0;
                        provider.setAmount(parsed);
                        if (_submitted) setState(() {});
                      },
                    ),
                    const SizedBox(height: 16),

                    _label('Dari'),
                    const SizedBox(height: 6),
                    _currencyPickerField(
                      code: provider.fromCurrency,
                      name: provider.currencies[provider.fromCurrency] ?? '',
                      errorText: fromError,
                      onTap: provider.currencies.isEmpty
                          ? null
                          : () => _showCurrencyPicker(
                                context,
                                provider.currencies,
                                provider.setFromCurrency,
                              ),
                    ),

                    Center(
                      child: IconButton(
                        icon: const Icon(Icons.arrow_downward,
                            color: Color(0xFF4A90D9), size: 28),
                        onPressed: provider.swapCurrencies,
                        tooltip: 'Tukar',
                      ),
                    ),

                    _label('Ke'),
                    const SizedBox(height: 6),
                    _currencyPickerField(
                      code: provider.toCurrency,
                      name: provider.currencies[provider.toCurrency] ?? '',
                      errorText: toError,
                      onTap: provider.currencies.isEmpty
                          ? null
                          : () => _showCurrencyPicker(
                                context,
                                provider.currencies,
                                provider.setToCurrency,
                              ),
                    ),
                    const SizedBox(height: 20),

                    ElevatedButton.icon(
                      onPressed: provider.isLoading
                          ? null
                          : () => _handleConvert(provider),
                      icon: const Icon(Icons.currency_exchange,
                          color: Colors.white),
                      label: Text(
                        provider.isLoading ? 'Memproses...' : 'Konversi',
                        style: const TextStyle(
                            color: Colors.white, fontSize: 16),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black87,
                        disabledBackgroundColor: Colors.grey,
                        padding:
                            const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        elevation: 0,
                      ),
                    ),
                    const SizedBox(height: 16),

                    if (provider.errorMessage != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          provider.errorMessage!,
                          style: const TextStyle(color: Colors.red),
                          textAlign: TextAlign.center,
                        ),
                      ),

                    if (provider.result != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 20, horizontal: 16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAF4EA),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            Text(
                              '${provider.amount.toStringAsFixed(2)} ${provider.fromCurrency}',
                              style: const TextStyle(
                                  color: Colors.grey, fontSize: 14),
                            ),
                            const SizedBox(height: 4),
                            const Icon(Icons.arrow_downward,
                                color: Colors.green, size: 20),
                            const SizedBox(height: 4),
                            Text(
                              '${_formatResult(provider.result!)} ${provider.toCurrency}',
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                      ),

                    const SizedBox(height: 16),

                    OutlinedButton.icon(
                      onPressed: provider.addFavorite,
                      icon: const Icon(Icons.star_border),
                      label: const Text('Simpan ke favorit'),
                      style: OutlinedButton.styleFrom(
                        padding:
                            const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _label(String text) {
    return Text(
      text,
      style: const TextStyle(
          fontSize: 13,
          color: Colors.grey,
          fontWeight: FontWeight.w500),
    );
  }

  Widget _currencyPickerField({
    required String code,
    required String name,
    required VoidCallback? onTap,
    String? errorText,
  }) {
    final hasError = errorText != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              border: Border.all(
                color: hasError ? Colors.red : Colors.grey.shade400,
                width: hasError ? 1.5 : 1.0,
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    name.isEmpty ? 'Pilih mata uang' : '$code - $name',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      color:
                          name.isEmpty ? Colors.grey : Colors.black87,
                    ),
                  ),
                ),
                const Icon(Icons.keyboard_arrow_down,
                    color: Colors.grey),
              ],
            ),
          ),
        ),
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(left: 12, top: 4),
            child: Text(
              errorText,
              style: const TextStyle(color: Colors.red, fontSize: 12),
            ),
          ),
      ],
    );
  }

  Widget _buildFavoritesDrawer() {
    return Drawer(
      child: Consumer<CurrencyProvider>(
        builder: (context, provider, child) {
          return Column(
            children: [
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.fromLTRB(16, 52, 16, 20),
                color: const Color(0xFF2C2C2C),
                child: const Text(
                  'Pasangan favorit',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Expanded(
                child: provider.favorites.isEmpty
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Text(
                            'Belum ada pasangan favorit.\nSimpan dari halaman utama.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      )
                    : ListView.builder(
                        itemCount: provider.favorites.length,
                        itemBuilder: (context, index) {
                          final fav = provider.favorites[index];
                          return ListTile(
                            leading: const Icon(Icons.star,
                                color: Colors.amber),
                            title: Text(fav.label),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () =>
                                  provider.removeFavorite(fav.id!),
                            ),
                            onTap: () {
                              provider.selectFavorite(fav);
                              Navigator.pop(context);
                            },
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CurrencySearchSheet extends StatefulWidget {
  final Map<String, String> currencies;
  final void Function(String) onSelected;

  const _CurrencySearchSheet({
    required this.currencies,
    required this.onSelected,
  });

  @override
  State<_CurrencySearchSheet> createState() =>
      _CurrencySearchSheetState();
}

class _CurrencySearchSheetState extends State<_CurrencySearchSheet> {
  final TextEditingController _search = TextEditingController();
  late List<MapEntry<String, String>> _filtered;

  @override
  void initState() {
    super.initState();
    _filtered = widget.currencies.entries.toList();
    _search.addListener(_filter);
  }

  void _filter() {
    final q = _search.text.toLowerCase();
    setState(() {
      _filtered = widget.currencies.entries
          .where((e) =>
              e.key.toLowerCase().contains(q) ||
              e.value.toLowerCase().contains(q))
          .toList();
    });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (_, scrollController) {
        return Column(
          children: [
            Container(
              margin: const EdgeInsets.symmetric(vertical: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
              child: TextField(
                controller: _search,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Cari mata uang...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 10),
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                itemCount: _filtered.length,
                itemBuilder: (_, i) {
                  final e = _filtered[i];
                  return ListTile(
                    title: Text(e.key,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold)),
                    subtitle: Text(e.value),
                    onTap: () {
                      widget.onSelected(e.key);
                      Navigator.pop(context);
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
