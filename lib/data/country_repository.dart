import '../models/country.dart';
import 'country_data.dart';

class CountryRepository {
  CountryRepository({List<Country>? countries})
      : _countries = countries ?? List<Country>.from(CountryData.allCountries);

  final List<Country> _countries;

  List<Country> getCountries() {
    return List<Country>.unmodifiable(_countries);
  }

  List<Country> getCountriesByContinent(String continent) {
    return getCountries()
        .where((country) => country.continent.toLowerCase() == continent.toLowerCase())
        .toList();
  }
}
