/// Pedidos de ejemplo del Studio: un toque llena el prompt y genera. Todos
/// usan palabras que [PromptFallback] entiende (zona, color, acabado e
/// intensidad), así que cada uno da un look distinto. Dominio puro.
library;

abstract final class PromptSuggestions {
  static const Map<String, List<String>> _byLanguage = {
    'es': [
      'Labios rojos mate intensos',
      'Look natural de día',
      'Sombra dorada y labios nude',
      'Ojos ahumados negros dramáticos',
      'Rubor coral suave',
      'Labios bordó con brillo',
    ],
    'en': [
      'Bold matte red lips',
      'Natural day look',
      'Gold eyeshadow and nude lips',
      'Dramatic black smoky eyes',
      'Soft coral blush',
      'Glossy burgundy lips',
    ],
    'pt': [
      'Batom vermelho mate forte',
      'Look natural de dia',
      'Sombra dourada e batom nude',
      'Olho esfumado preto dramático',
    ],
    'fr': [
      'Rouge à lèvres rouge mat intense',
      'Look naturel de jour',
      'Ombre dorée et lèvres nude',
      'Yeux noirs dramatiques',
    ],
  };

  /// Sugerencias para [languageCode]; si no hay, las de inglés.
  static List<String> forLanguage(String languageCode) => _byLanguage[languageCode] ?? _byLanguage['en'] ?? const [];
}
