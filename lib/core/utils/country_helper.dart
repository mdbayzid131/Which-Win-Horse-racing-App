import 'package:get/get.dart';

class CountryHelper {
  static String getFlagCode(String country) {
    final c = country.trim().toLowerCase();
    if (c.isEmpty) return 'un';

    if (c == 'united kingdom' ||
        c == 'uk' ||
        c == 'great britain' ||
        c == 'gb' ||
        c == 'eng' ||
        c.contains('kingdom') ||
        c.contains('britain')) {
      return 'gb';
    }
    if (c == 'northern ireland' || c == 'nir') return 'gb-nir';
    if (c == 'france' || c == 'fr' || c.contains('france')) return 'fr';
    if (c == 'turkey' || c == 'tur' || c == 'tr' || c == 'türkiye' || c.contains('turk')) {
      return 'tr';
    }
    if (c == 'united states' || c == 'usa' || c == 'us' || c.contains('states') || c.contains('america')) {
      return 'us';
    }
    if (c == 'ireland' || c == 'ire' || c == 'ie' || c == 'eire' || c.contains('ireland')) {
      return 'ie';
    }
    if (c == 'australia' || c == 'aus' || c == 'au' || c.contains('australia')) return 'au';
    if (c == 'germany' || c == 'ger' || c == 'deu' || c == 'de' || c.contains('germany')) return 'de';
    if (c == 'sweden' || c == 'swe' || c == 'se' || c.contains('sweden')) return 'se';
    if (c == 'hong kong' || c == 'hk' || c.contains('hong kong')) return 'hk';
    if (c == 'japan' || c == 'jpn' || c == 'jp' || c.contains('japan')) return 'jp';
    if (c == 'south korea' || c == 'kor' || c == 'kr' || c.contains('korea')) return 'kr';
    if (c == 'south africa' || c == 'rsa' || c == 'za' || c.contains('south africa')) return 'za';
    if (c == 'canada' || c == 'can' || c == 'ca' || c.contains('canada')) return 'ca';
    if (c == 'spain' || c == 'spa' || c == 'es' || c.contains('spain')) return 'es';
    if (c == 'netherlands' || c == 'the netherlands' || c == 'net' || c == 'nl' || c.contains('netherlands')) {
      return 'nl';
    }
    if (c == 'belgium' || c == 'bel' || c == 'be' || c.contains('belgium')) return 'be';
    if (c == 'italy' || c == 'ity' || c == 'it' || c.contains('italy')) return 'it';
    if (c == 'switzerland' || c == 'swi' || c == 'ch' || c.contains('switzerland')) return 'ch';
    if (c == 'austria' || c == 'aut' || c == 'at' || c.contains('austria')) return 'at';
    if (c == 'norway' || c == 'nor' || c == 'no' || c.contains('norway')) return 'no';
    if (c == 'denmark' || c == 'den' || c == 'dk' || c.contains('denmark')) return 'dk';
    if (c == 'finland' || c == 'fin' || c == 'fi' || c.contains('finland')) return 'fi';
    if (c == 'poland' || c == 'pol' || c == 'pl' || c.contains('poland')) return 'pl';
    if (c == 'czech republic' || c == 'cze' || c == 'cz' || c.contains('czech')) return 'cz';
    if (c == 'malta' || c == 'mlt' || c == 'mt' || c.contains('malta')) return 'mt';
    if (c == 'argentina' || c == 'arg' || c == 'ar' || c.contains('argentina')) return 'ar';
    if (c == 'chile' || c == 'chi' || c == 'cl' || c.contains('chile')) return 'cl';
    if (c == 'uruguay' || c == 'uru' || c == 'uy' || c.contains('uruguay')) return 'uy';
    if (c == 'brazil' || c == 'bra' || c == 'br' || c.contains('brazil')) return 'br';
    if (c == 'peru' || c == 'per' || c == 'pe' || c.contains('peru')) return 'pe';
    if (c == 'india' || c == 'ind' || c == 'in' || c.contains('india')) return 'in';
    if (c == 'united arab emirates' || c == 'uae' || c == 'ae' || c.contains('emirates')) return 'ae';
    if (c == 'saudi arabia' || c == 'sau' || c == 'sa' || c.contains('saudi')) return 'sa';
    if (c == 'bahrain' || c == 'bah' || c == 'bh' || c.contains('bahrain')) return 'bh';
    if (c == 'singapore' || c == 'sin' || c == 'sg' || c.contains('singapore')) return 'sg';
    if (c == 'morocco' || c == 'mor' || c == 'ma' || c.contains('morocco')) return 'ma';

    if (c.length == 2) return c;
    return 'un';
  }

  static String getLocalizedName(String country) {
    final trimmed = country.trim();
    if (trimmed.isEmpty) return 'Unknown';

    final isTurkish = Get.locale?.languageCode.toLowerCase() == 'tr';
    if (!isTurkish) {
      // Normalize raw 3-letter codes if backend ever sends them
      switch (trimmed.toUpperCase()) {
        case 'DEU':
          return 'Germany';
        case 'TUR':
          return 'Turkey';
        case 'SWE':
          return 'Sweden';
        case 'IRE':
          return 'Ireland';
        case 'RSA':
          return 'South Africa';
        case 'KOR':
          return 'South Korea';
        case 'JPN':
          return 'Japan';
        case 'HK':
          return 'Hong Kong';
        case 'UAE':
          return 'United Arab Emirates';
        default:
          return trimmed;
      }
    }

    final flag = getFlagCode(trimmed);
    switch (flag) {
      case 'gb':
        return 'İngiltere';
      case 'gb-nir':
        return 'Kuzey İrlanda';
      case 'fr':
        return 'Fransa';
      case 'tr':
        return 'Türkiye';
      case 'us':
        return 'ABD';
      case 'ie':
        return 'İrlanda';
      case 'au':
        return 'Avustralya';
      case 'de':
        return 'Almanya';
      case 'se':
        return 'İsveç';
      case 'hk':
        return 'Hong Kong';
      case 'jp':
        return 'Japonya';
      case 'kr':
        return 'Güney Kore';
      case 'za':
        return 'Güney Afrika';
      case 'ca':
        return 'Kanada';
      case 'es':
        return 'İspanya';
      case 'nl':
        return 'Hollanda';
      case 'be':
        return 'Belçika';
      case 'it':
        return 'İtalya';
      case 'ch':
        return 'İsviçre';
      case 'at':
        return 'Avusturya';
      case 'no':
        return 'Norveç';
      case 'dk':
        return 'Danimarka';
      case 'fi':
        return 'Finlandiya';
      case 'pl':
        return 'Polonya';
      case 'cz':
        return 'Çekya';
      case 'mt':
        return 'Malta';
      case 'ar':
        return 'Arjantin';
      case 'cl':
        return 'Şili';
      case 'uy':
        return 'Uruguay';
      case 'br':
        return 'Brezilya';
      case 'pe':
        return 'Peru';
      case 'in':
        return 'Hindistan';
      case 'ae':
        return 'BAE';
      case 'sa':
        return 'Suudi Arabistan';
      case 'bh':
        return 'Bahreyn';
      case 'sg':
        return 'Singapur';
      case 'ma':
        return 'Fas';
      default:
        return trimmed;
    }
  }
}
