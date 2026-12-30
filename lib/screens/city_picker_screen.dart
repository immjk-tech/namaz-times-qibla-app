import 'package:flutter/material.dart';

import '../models/city.dart';
import '../services/city_repository.dart';

/// First pick a country, then a city. Returns the chosen [Place].
class CityPickerScreen extends StatefulWidget {
  const CityPickerScreen({super.key, required this.cities});

  final CityRepository cities;

  @override
  State<CityPickerScreen> createState() => _CityPickerScreenState();
}

class _CityPickerScreenState extends State<CityPickerScreen> {
  late final Future<List<Country>> _countries = widget.cities.countries();
  final TextEditingController _search = TextEditingController();
  Country? _country;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _openCountry(Country? country) {
    _search.clear();
    setState(() => _country = country);
  }

  @override
  Widget build(BuildContext context) {
    final Country? country = _country;
    return PopScope(
      canPop: country == null,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop) _openCountry(null);
      },
      child: Scaffold(
        appBar: AppBar(title: Text(country?.name ?? 'Select country')),
        body: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.all(12),
              child: TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: country == null ? 'Search country' : 'Search city',
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            Expanded(
              child: FutureBuilder<List<Country>>(
                future: _countries,
                builder:
                    (
                      BuildContext context,
                      AsyncSnapshot<List<Country>> snapshot,
                    ) {
                      if (snapshot.hasError) {
                        return const Center(
                          child: Text('Could not load the city list.'),
                        );
                      }
                      final List<Country>? all = snapshot.data;
                      if (all == null) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      return country == null
                          ? _countryList(all)
                          : _cityList(country);
                    },
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _matches(String name) =>
      name.toLowerCase().contains(_search.text.trim().toLowerCase());

  Widget _countryList(List<Country> all) {
    final List<Country> list = all
        .where((Country c) => _matches(c.name))
        .toList();
    return ListView.builder(
      key: const ValueKey<String>('countries'),
      itemCount: list.length,
      itemBuilder: (BuildContext context, int i) => ListTile(
        title: Text(list[i].name),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _openCountry(list[i]),
      ),
    );
  }

  Widget _cityList(Country country) {
    final List<Place> list = country.cities
        .where((Place p) => _matches(p.name))
        .toList();
    if (list.isEmpty) {
      return const Center(
        child: Text('No city found. Try a nearby city or use GPS.'),
      );
    }
    return ListView.builder(
      key: ValueKey<String>(country.code),
      itemCount: list.length,
      itemBuilder: (BuildContext context, int i) => ListTile(
        title: Text(list[i].name),
        subtitle: Text(list[i].timeZone),
        onTap: () => Navigator.of(context).pop(list[i]),
      ),
    );
  }
}
