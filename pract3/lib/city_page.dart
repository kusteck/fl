import 'package:flutter/material.dart';
import 'injection.dart';
import 'city_repository.dart';

class CityPage extends StatefulWidget {
  const CityPage({super.key});

  @override
  State<CityPage> createState() => _CityPageState();
}

class _CityPageState extends State<CityPage> {
  final _controller = TextEditingController(text: 'Moscow');
  final _repo = sl<CityRepository>();
  final List<String> _history = [];

  Map<String, dynamic>? _cityInfo;
  bool _loading = false;
  String? _error;

  Future<void> _loadCity() async {
    final city = _controller.text.trim();
    if (city.isEmpty) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final data = await _repo.fetchCityInfo(city);
      setState(() {
        _cityInfo = data;
        _history.insert(0, '${data['name']} (${data['country']})');
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Город не найден. Попробуйте другое название.';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Поиск городов (API Ninjas)')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: 'Название города (на англ.)',
                border: OutlineInputBorder(),
              ),
              onSubmitted: (_) => _loadCity(),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _loading ? null : _loadCity,
              child: Text(_loading ? 'Поиск...' : 'Найти город'),
            ),
            const SizedBox(height: 20),

            if (_error != null)
              Text(_error!, style: const TextStyle(color: Colors.red)),
              
            if (_cityInfo != null) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_cityInfo!['name']}, ${_cityInfo!['country']}',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      Text('Население: ${_cityInfo!['population']} чел.'),
                      const SizedBox(height: 4),
                      Text('Широта: ${_cityInfo!['latitude']}'),
                      Text('Долгота: ${_cityInfo!['longitude']}'),
                      if (_cityInfo!['is_capital'] == true)
                        const Padding(
                          padding: EdgeInsets.only(top: 8.0),
                          // Убрали солнышко, оставили только текст
                          child: Text(
                            'Является столицей', 
                            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],

            const Text('История поиска:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                itemCount: _history.length,
                itemBuilder: (_, i) => ListTile(
                  // Убрали иконку leading: const Icon(...)
                  title: Text(_history[i]),
                  // Кнопка обновления (круговой стрелочки) осталась, она стандартная и работает нормально
                  trailing: IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: () {
                      final city = _history[i].split(' (')[0];
                      _controller.text = city;
                      _loadCity();
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}