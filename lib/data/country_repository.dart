import '../models/country.dart';

class CountryRepository {
  CountryRepository({List<Country>? countries}) : _countries = countries ?? _sampleCountries;

  final List<Country> _countries;

  List<Country> getCountries() {
    return List<Country>.unmodifiable(_countries);
  }

  List<Country> getCountriesByContinent(String continent) {
    return getCountries()
        .where((country) => country.continent.toLowerCase() == continent.toLowerCase())
        .toList();
  }

  static final List<Country> _sampleCountries = [
    const Country(name: 'France', isoCode: 'FR', continent: 'Europe', flagCode: 'FR'),
    const Country(name: 'Japan', isoCode: 'JP', continent: 'Asia', flagCode: 'JP'),
    const Country(name: 'Brazil', isoCode: 'BR', continent: 'South America', flagCode: 'BR'),
    const Country(name: 'Nigeria', isoCode: 'NG', continent: 'Africa', flagCode: 'NG'),
    const Country(name: 'Australia', isoCode: 'AU', continent: 'Oceania', flagCode: 'AU'),
    const Country(name: 'Canada', isoCode: 'CA', continent: 'North America', flagCode: 'CA'),
    const Country(name: 'Germany', isoCode: 'DE', continent: 'Europe', flagCode: 'DE'),
    const Country(name: 'India', isoCode: 'IN', continent: 'Asia', flagCode: 'IN'),
    const Country(name: 'Argentina', isoCode: 'AR', continent: 'South America', flagCode: 'AR'),
    const Country(name: 'Egypt', isoCode: 'EG', continent: 'Africa', flagCode: 'EG'),
  ];
}
