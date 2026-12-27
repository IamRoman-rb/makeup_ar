/// Paso a paso de los filtros de la app (RecipePresets), en los 4 idiomas.
/// Dominio puro: sin Flutter ni base de datos.
///
/// Los colores de cada paso no se escriben a mano: salen de la receta del
/// preset según las partes que nombra el paso ([TutorialPart]). Si se
/// recalibra un filtro, las muestras del tutorial siguen siendo las del look.
library;

import '../../ar/domain/makeup_recipe.dart';
import '../../ar/domain/recipe_presets.dart';
import 'catalog_look.dart';

/// Parte de la receta que trabaja un paso.
enum TutorialPart {
  /// Preparación y base: la receta no trae color.
  prep,
  lid,
  crease,
  outerV,
  innerCorner,
  lowerLid,
  liner,

  /// Máscara de pestañas: sin color propio.
  lashes,
  brows,
  cheeks,
  contour,
  highlight,
  lips,

  /// Destellos sobre los párpados (efecto glitter).
  glitter,
}

/// Texto en es/en/pt/fr.
final class _T {
  const _T(this.es, this.en, this.pt, this.fr);

  final String es;
  final String en;
  final String pt;
  final String fr;

  LocalizedText toMap() => {'es': es, 'en': en, 'pt': pt, 'fr': fr};
}

final class _Step {
  const _Step(this.parts, this.title, this.description);

  final List<TutorialPart> parts;
  final _T title;
  final _T description;
}

abstract final class PresetTutorials {
  static const List<String> languages = ['es', 'en', 'pt', 'fr'];

  /// Pasos del preset [presetId]; vacío si no tiene tutorial.
  static List<TutorialStep> stepsFor(String presetId) {
    final steps = _byPreset[presetId];
    // byId cae al preset de respaldo: sin tutorial propio no hay pasos.
    if (steps == null) return const [];
    final preset = RecipePresets.byId(presetId);
    return [
      for (final step in steps)
        TutorialStep(
          title: step.title.toMap(),
          description: step.description.toMap(),
          colors: colorsFor(preset.recipe, step.parts),
          parts: [for (final part in step.parts) part.name],
        ),
    ];
  }

  /// Ids de los presets con tutorial.
  static Iterable<String> get presetIds => _byPreset.keys;

  /// Partes que nombran los pasos de [presetId].
  static List<List<TutorialPart>> partsFor(String presetId) => [
    for (final step in _byPreset[presetId] ?? const <_Step>[]) step.parts,
  ];

  /// Colores (0xRRGGBB, sin repetir) de [parts] en [recipe].
  static List<int> colorsFor(MakeupRecipe recipe, List<TutorialPart> parts) {
    final colors = <int>[];
    void add(RecipeColor? color) {
      if (color != null && !colors.contains(color.rgb)) colors.add(color.rgb);
    }

    for (final part in parts) {
      switch (part) {
        case TutorialPart.prep || TutorialPart.lashes:
          break;
        case TutorialPart.lid:
          add(_shadow(recipe, ShadowRegion.lid));
        case TutorialPart.crease:
          add(_shadow(recipe, ShadowRegion.crease));
        case TutorialPart.outerV:
          add(_shadow(recipe, ShadowRegion.outerV));
        case TutorialPart.innerCorner:
          add(_shadow(recipe, ShadowRegion.innerCorner));
        case TutorialPart.lowerLid:
          add(_shadow(recipe, ShadowRegion.lowerLid));
        case TutorialPart.liner:
          add(recipe.eyes?.liner?.color);
        case TutorialPart.brows:
          add(recipe.eyes?.brows?.color);
        case TutorialPart.cheeks:
          add(recipe.cheeks?.color);
        case TutorialPart.contour:
          add(recipe.skin?.contour?.color);
        case TutorialPart.highlight:
          add(recipe.skin?.highlight?.color);
        case TutorialPart.lips:
          add(recipe.lips?.color);
        case TutorialPart.glitter:
          for (final effect in recipe.effects ?? const <MakeupEffect>[]) {
            if (effect.type == EffectType.glitter) add(effect.sparkleColor);
          }
      }
    }
    return colors;
  }

  /// true si [recipe] tiene la parte [part] (para el test de consistencia).
  static bool recipeHas(MakeupRecipe recipe, TutorialPart part) => switch (part) {
    TutorialPart.prep => true,
    TutorialPart.lashes => recipe.eyes?.lashes != null,
    TutorialPart.glitter => (recipe.effects ?? const []).any((e) => e.type == EffectType.glitter),
    _ => colorsFor(recipe, [part]).isNotEmpty,
  };

  static RecipeColor? _shadow(MakeupRecipe recipe, ShadowRegion region) {
    for (final layer in recipe.eyes?.shadow ?? const <EyeShadowLayer>[]) {
      if (layer.region == region) return layer.color;
    }
    return null;
  }

  // ── Pasos que se repiten ──

  static const _prepLight = _Step(
    [TutorialPart.prep],
    _T('Preparar la piel', 'Prep the skin', 'Preparar a pele', 'Préparer la peau'),
    _T(
      'Hidratá, aplicá una base liviana solo donde haga falta y corrector en las ojeras. Fijá la zona T con muy poco polvo.',
      'Moisturise, apply a light foundation only where needed and concealer under the eyes. Set the T-zone with very little powder.',
      'Hidrate, aplique uma base leve só onde precisar e corretivo nas olheiras. Fixe a zona T com bem pouco pó.',
      "Hydratez, appliquez un fond de teint léger seulement là où c'est nécessaire et de l'anticernes sous les yeux. Fixez la zone T avec très peu de poudre.",
    ),
  );

  static const _prepNight = _Step(
    [TutorialPart.prep],
    _T('Piel de larga duración', 'Long-wear base', 'Pele de longa duração', 'Teint longue tenue'),
    _T(
      'Primer en los párpados para que las sombras no se corran y base de cobertura media. Hacé los ojos antes del corrector: así limpiás la caída de sombra.',
      'Eyelid primer so the shadows stay put, then a medium-coverage foundation. Do the eyes before concealer so you can clean up any fallout.',
      'Primer nas pálpebras para as sombras não saírem do lugar e base de cobertura média. Faça os olhos antes do corretivo: assim você limpa o que cair de sombra.',
      "Base pour paupières pour que les fards tiennent, puis un fond de teint couvrance moyenne. Faites les yeux avant l'anticernes pour nettoyer les retombées.",
    ),
  );

  static const _prepGothic = _Step(
    [TutorialPart.prep],
    _T('Piel pálida y mate', 'Pale, matte skin', 'Pele pálida e matte', 'Peau pâle et mate'),
    _T(
      'Base mate (medio tono más clara si buscás el efecto pálido) y polvo traslúcido en todo el rostro. Primer en los párpados: los tonos oscuros necesitan agarre.',
      'Matte foundation (half a shade lighter for a paler look) and translucent powder all over. Eyelid primer: dark shades need grip.',
      'Base matte (meio tom mais clara para o efeito pálido) e pó translúcido no rosto todo. Primer nas pálpebras: tons escuros precisam de aderência.',
      "Fond de teint mat (une demi-teinte plus clair pour l'effet pâle) et poudre translucide sur tout le visage. Base pour paupières : les teintes foncées ont besoin d'accroche.",
    ),
  );

  static const _browsSoft = _Step(
    [TutorialPart.brows],
    _T('Cejas naturales', 'Natural brows', 'Sobrancelhas naturais', 'Sourcils naturels'),
    _T(
      'Rellená los huecos con trazos cortos de un tono parecido a tu pelo y peinalas hacia arriba con gel transparente.',
      'Fill any gaps with short strokes in a shade close to your hair and brush them up with clear gel.',
      'Preencha as falhas com traços curtos de um tom parecido com o do seu cabelo e penteie para cima com gel transparente.',
      'Comblez les trous par petits traits dans une teinte proche de vos cheveux et brossez-les vers le haut avec un gel transparent.',
    ),
  );

  static const _browsDefined = _Step(
    [TutorialPart.brows],
    _T('Cejas definidas', 'Defined brows', 'Sobrancelhas definidas', 'Sourcils définis'),
    _T(
      'Marcá la forma con lápiz oscuro, más intenso en el arco y la cola que en el inicio, y fijá con gel.',
      'Shape them with a dark pencil, stronger on the arch and tail than at the start, and set with gel.',
      'Marque o formato com lápis escuro, mais intenso no arco e na cauda do que no início, e fixe com gel.',
      "Dessinez la forme au crayon foncé, plus intense sur l'arche et la queue qu'au début, et fixez avec du gel.",
    ),
  );

  // ── Delineado: el mismo paso a paso para todos los colores ──

  static const List<_Step> _linerSteps = [
    _Step(
      [TutorialPart.prep],
      _T('Prepará el párpado y la postura', 'Prep the lid and your posture', 'Prepare a pálpebra e a postura', 'Préparez la paupière et la posture'),
      _T(
        'Un poco de primer o corrector en el párpado y polvo encima, así la línea no se corre. Espejo a la altura de los ojos y el codo apoyado en la mesa: con la mano firme el trazo sale mucho más parejo.',
        'A little primer or concealer on the lid with powder on top so the line stays put. Mirror at eye level and your elbow resting on the table: a steady hand makes a much more even line.',
        'Um pouco de primer ou corretivo na pálpebra e pó por cima, assim a linha não borra. Espelho na altura dos olhos e o cotovelo apoiado na mesa: com a mão firme o traço sai bem mais uniforme.',
        "Un peu de base ou d'anticernes sur la paupière et de la poudre par-dessus pour que le trait tienne. Miroir à hauteur des yeux et coude posé sur la table : une main stable donne un trait bien plus régulier.",
      ),
    ),
    _Step(
      [TutorialPart.liner],
      _T('Marcá la guía de la cola', 'Mark the wing guide', 'Marque a guia do gatinho', 'Tracez le repère de la virgule'),
      _T(
        'Imaginá una línea que va desde la aleta de la nariz, pasa por el extremo externo del ojo y sigue hacia la punta de la ceja. Marcá ahí un trazo corto: esa es la cola. Mirá de frente al espejo, con el ojo abierto.',
        'Picture a line from the side of your nose, through the outer corner of the eye, towards the tail of the brow. Draw a short stroke on it: that is your wing. Look straight into the mirror with your eye open.',
        'Imagine uma linha que sai da asa do nariz, passa pelo canto externo do olho e segue até a ponta da sobrancelha. Faça ali um traço curto: esse é o gatinho. Olhe de frente para o espelho, com o olho aberto.',
        "Imaginez une ligne qui part de l'aile du nez, passe par le coin externe de l'œil et va vers la queue du sourcil. Tracez-y un petit trait : c'est la virgule. Regardez le miroir de face, l'œil ouvert.",
      ),
    ),
    _Step(
      [TutorialPart.liner],
      _T('Del centro hacia afuera', 'From the centre outwards', 'Do centro para fora', "Du centre vers l'extérieur"),
      _T(
        'Bajá la mirada hacia el espejo con el ojo entreabierto. Desde el centro del párpado, pegado a las pestañas, hacé trazos cortos hacia afuera hasta unirte con la cola. Si te tiembla la mano, marcá puntitos y después unilos.',
        'Look down into the mirror with your eye half open. From the middle of the lid, right against the lashes, make short strokes outwards until you meet the wing. If your hand shakes, dot it first and then join the dots.',
        'Olhe para baixo no espelho com o olho entreaberto. Do centro da pálpebra, rente aos cílios, faça traços curtos para fora até encontrar o gatinho. Se a mão tremer, marque pontinhos e depois una.',
        "Baissez le regard vers le miroir, l'œil mi-clos. Du milieu de la paupière, au ras des cils, faites de petits traits vers l'extérieur jusqu'à rejoindre la virgule. Si votre main tremble, faites des points puis reliez-les.",
      ),
    ),
    _Step(
      [TutorialPart.liner],
      _T('Cerrá y rellená la cola', 'Close and fill the wing', 'Feche e preencha o gatinho', 'Fermez et remplissez la virgule'),
      _T(
        'Desde la punta de la cola volvé hacia el párpado en diagonal, formando un triangulito, y rellenalo. Así la cola queda firme y no se ve flotando.',
        'From the tip of the wing, come back down to the lid at an angle to make a small triangle, then fill it in. That keeps the wing solid instead of floating.',
        'Da ponta do gatinho volte para a pálpebra na diagonal, formando um triangulozinho, e preencha. Assim o gatinho fica firme e não parece solto.',
        "De la pointe de la virgule, revenez en diagonale vers la paupière pour former un petit triangle, puis remplissez-le. La virgule reste nette au lieu de flotter.",
      ),
    ),
    _Step(
      [TutorialPart.liner],
      _T('Terminá hacia el lagrimal', 'Finish towards the inner corner', 'Termine em direção ao canto interno', 'Terminez vers le coin interne'),
      _T(
        'Completá desde el centro hacia adentro con una línea más fina, bien pegada a las pestañas, y afinala antes de llegar al lagrimal.',
        'Finish from the centre inwards with a thinner line, tight against the lashes, tapering it off before the inner corner.',
        'Complete do centro para dentro com uma linha mais fina, bem rente aos cílios, afinando antes de chegar ao canto interno.',
        "Terminez du centre vers l'intérieur avec un trait plus fin, bien au ras des cils, en l'affinant avant le coin interne.",
      ),
    ),
    _Step(
      [TutorialPart.liner],
      _T('Emparejá los dos ojos', 'Match both eyes', 'Iguale os dois olhos', 'Harmonisez les deux yeux'),
      _T(
        'Mirá de frente y compará el alto y el largo de las dos colas. Corregí con un hisopo con desmaquillante o con corrector en un pincel plano. Con el filtro de la app probá el color y el largo de la cola antes de hacerlo de verdad.',
        'Look straight ahead and compare the height and length of both wings. Fix them with a cotton bud dipped in makeup remover, or concealer on a flat brush. Use the app filter to try the colour and the wing length before doing it for real.',
        'Olhe de frente e compare a altura e o comprimento dos dois gatinhos. Corrija com um cotonete com demaquilante ou com corretivo num pincel chato. Com o filtro do app, teste a cor e o tamanho do gatinho antes de fazer de verdade.',
        "Regardez de face et comparez la hauteur et la longueur des deux virgules. Corrigez avec un coton-tige imbibé de démaquillant ou de l'anticernes au pinceau plat. Avec le filtre de l'appli, essayez la couleur et la longueur de la virgule avant de le faire pour de vrai.",
      ),
    ),
  ];

  // ── Tutoriales por filtro ──

  static const Map<String, List<_Step>> _byPreset = {
    // ── Día ──
    'day_champagne': [
      _prepLight,
      _Step(
        [TutorialPart.lid, TutorialPart.crease],
        _T('Párpado champagne', 'Champagne lid', 'Pálpebra champagne', 'Paupière champagne'),
        _T(
          'Con una brocha plana, dá toques del champagne con brillo en todo el párpado móvil. Difuminá el marrón cálido mate en el pliegue con movimientos de limpiaparabrisas.',
          'Pat the shimmery champagne over the whole mobile lid with a flat brush. Blend the warm matte brown into the crease with windscreen-wiper motions.',
          'Com um pincel chato, aplique o champagne cintilante batidinho na pálpebra móvel toda. Esfume o marrom quente matte no côncavo com movimentos de vai e vem.',
          'Au pinceau plat, tapotez le champagne irisé sur toute la paupière mobile. Estompez le brun chaud mat dans le creux par mouvements de va-et-vient.',
        ),
      ),
      _Step(
        [TutorialPart.innerCorner],
        _T('Lagrimal luminoso', 'Bright inner corner', 'Canto interno iluminado', 'Coin interne lumineux'),
        _T(
          'Un toque de la sombra clara con brillo en el lagrimal, con el dedo o una brocha chica. Abre la mirada.',
          'A touch of the light shimmer on the inner corner, with a fingertip or a small brush. It opens up the eyes.',
          'Um toque da sombra clara cintilante no canto interno, com o dedo ou um pincel pequeno. Abre o olhar.',
          "Une touche du fard clair irisé au coin interne, du bout du doigt ou avec un petit pinceau. Ça ouvre le regard.",
        ),
      ),
      _Step(
        [TutorialPart.liner, TutorialPart.lashes],
        _T('Delineado fino y máscara', 'Thin liner and mascara', 'Delineado fino e máscara', 'Trait fin et mascara'),
        _T(
          'Delineá pegado a las pestañas superiores con marrón oscuro y una colita mínima. Una capa de máscara.',
          'Line tight to the upper lashes in dark brown with a tiny flick. One coat of mascara.',
          'Delineie rente aos cílios superiores com marrom escuro e um gatinho mínimo. Uma camada de máscara.',
          "Tracez au ras des cils supérieurs en brun foncé avec une mini virgule. Une couche de mascara.",
        ),
      ),
      _browsSoft,
      _Step(
        [TutorialPart.contour, TutorialPart.cheeks, TutorialPart.highlight],
        _T('Mejillas con glow', 'Glowing cheeks', 'Bochechas com glow', 'Pommettes lumineuses'),
        _T(
          'Contorno muy suave bajo el pómulo, rubor durazno en la parte alta del pómulo hacia la sien e iluminador en la cima del pómulo y el puente de la nariz.',
          'Very soft contour under the cheekbone, peach blush high on the cheekbone towards the temple and highlighter on the top of the cheekbone and the bridge of the nose.',
          'Contorno bem suave abaixo da maçã do rosto, blush pêssego no alto da maçã em direção à têmpora e iluminador no topo da maçã e no dorso do nariz.',
          "Contouring très léger sous la pommette, blush pêche en haut de la pommette vers la tempe et enlumineur sur le haut de la pommette et l'arête du nez.",
        ),
      ),
      _Step(
        [TutorialPart.lips],
        _T('Labios nude satinados', 'Satin nude lips', 'Lábios nude acetinados', 'Lèvres nude satinées'),
        _T(
          'Labial rosa nude satinado, del centro hacia afuera. Un poco de bálsamo en el centro del labio inferior para el brillo.',
          'Satin rosy-nude lipstick, from the centre outwards. A little balm on the centre of the lower lip for shine.',
          'Batom nude rosado acetinado, do centro para fora. Um pouco de bálsamo no centro do lábio inferior para dar brilho.',
          "Rouge nude rosé satiné, du centre vers l'extérieur. Un peu de baume au centre de la lèvre inférieure pour la brillance.",
        ),
      ),
    ],
    'day_rose_gold': [
      _prepLight,
      _Step(
        [TutorialPart.lid, TutorialPart.crease],
        _T('Base rosada', 'Rosy base', 'Base rosada', 'Base rosée'),
        _T(
          'Rosa viejo con brillo en el párpado móvil y taupe mate en el pliegue, bien difuminado para que no queden cortes.',
          'Shimmery dusty rose on the mobile lid and matte taupe in the crease, well blended so there are no hard edges.',
          'Rosa antigo cintilante na pálpebra móvel e taupe matte no côncavo, bem esfumado para não ficar marcado.',
          'Vieux rose irisé sur la paupière mobile et taupe mat dans le creux, bien estompé pour éviter les démarcations.',
        ),
      ),
      _Step(
        [TutorialPart.outerV],
        _T('Profundidad en la V', 'Depth in the outer V', 'Profundidade no V externo', "Profondeur dans le V externe"),
        _T(
          'Con una brocha chica, marrón rosado mate en la esquina externa formando una V suave; difuminá hacia el pliegue.',
          'With a small brush, matte rosy brown on the outer corner in a soft V; blend it towards the crease.',
          'Com um pincel pequeno, marrom rosado matte no canto externo formando um V suave; esfume em direção ao côncavo.',
          "Au petit pinceau, brun rosé mat au coin externe en V doux ; estompez vers le creux.",
        ),
      ),
      _Step(
        [TutorialPart.innerCorner],
        _T('Lagrimal rose gold', 'Rose-gold inner corner', 'Canto interno rose gold', 'Coin interne rose gold'),
        _T(
          'Sombra rose gold con brillo en el lagrimal y un poquito en el centro del párpado, a toques.',
          'Shimmery rose-gold shadow on the inner corner and a touch in the centre of the lid, patted on.',
          'Sombra rose gold cintilante no canto interno e um pouquinho no centro da pálpebra, batidinho.',
          'Fard rose gold irisé au coin interne et une touche au centre de la paupière, en tapotant.',
        ),
      ),
      _Step(
        [TutorialPart.liner, TutorialPart.lashes],
        _T('Delineado y máscara', 'Liner and mascara', 'Delineado e máscara', 'Trait et mascara'),
        _T(
          'Línea fina marrón en las pestañas superiores, sin cola marcada. Una capa de máscara.',
          'A thin brown line along the upper lashes, without a defined flick. One coat of mascara.',
          'Linha fina marrom nos cílios superiores, sem gatinho marcado. Uma camada de máscara.',
          'Un trait fin brun le long des cils supérieurs, sans virgule marquée. Une couche de mascara.',
        ),
      ),
      _browsSoft,
      _Step(
        [TutorialPart.cheeks, TutorialPart.highlight],
        _T('Rubor e iluminador', 'Blush and highlighter', 'Blush e iluminador', 'Blush et enlumineur'),
        _T(
          'Sonreí y aplicá el rubor rosado en las manzanas de las mejillas, difuminando hacia arriba. Iluminador rosado en la cima del pómulo.',
          'Smile and apply the pink blush to the apples of the cheeks, blending upwards. Rosy highlighter on the top of the cheekbone.',
          'Sorria e aplique o blush rosado nas maçãs do rosto, esfumando para cima. Iluminador rosado no topo da maçã.',
          'Souriez et appliquez le blush rose sur le haut des joues, en estompant vers le haut. Enlumineur rosé sur le haut de la pommette.',
        ),
      ),
      _Step(
        [TutorialPart.lips],
        _T('Labios rosa nude', 'Rosy-nude lips', 'Lábios nude rosado', 'Lèvres nude rosé'),
        _T(
          'Labial rosa nude satinado. Si tus labios son pigmentados, aplicalo primero a toques con el dedo para que quede parejo.',
          'Satin rosy-nude lipstick. If your lips are very pigmented, dab it on with a finger first so it goes on evenly.',
          'Batom nude rosado acetinado. Se seus lábios forem pigmentados, aplique primeiro batidinho com o dedo para ficar uniforme.',
          "Rouge nude rosé satiné. Si vos lèvres sont très pigmentées, tapotez-le d'abord au doigt pour un résultat uniforme.",
        ),
      ),
    ],
    'day_soft_brown': [
      _prepLight,
      _Step(
        [TutorialPart.lid, TutorialPart.crease],
        _T('Base de transición', 'Transition shades', 'Tons de transição', 'Teintes de transition'),
        _T(
          'Tono arena satinado en el párpado móvil y marrón medio mate en el pliegue, con una brocha esponjosa y poco producto por vez.',
          'Satin sand shade on the mobile lid and matte mid-brown in the crease, with a fluffy brush and a little product at a time.',
          'Tom areia acetinado na pálpebra móvel e marrom médio matte no côncavo, com pincel macio e pouco produto por vez.',
          'Teinte sable satinée sur la paupière mobile et brun moyen mat dans le creux, au pinceau duveteux et peu de produit à la fois.',
        ),
      ),
      _Step(
        [TutorialPart.outerV, TutorialPart.lowerLid],
        _T(
          'Marrón en la V y abajo',
          'Brown in the V and below',
          'Marrom no V e embaixo',
          'Brun dans le V et en dessous',
        ),
        _T(
          'Marrón oscuro en la esquina externa. Con lo que queda en la brocha, pasá por debajo de las pestañas inferiores, del centro hacia afuera.',
          'Dark brown on the outer corner. With what is left on the brush, sweep under the lower lashes from the centre outwards.',
          'Marrom escuro no canto externo. Com o que sobrou no pincel, passe abaixo dos cílios inferiores, do centro para fora.',
          "Brun foncé au coin externe. Avec le reste sur le pinceau, passez sous les cils inférieurs, du centre vers l'extérieur.",
        ),
      ),
      _Step(
        [TutorialPart.liner, TutorialPart.lashes],
        _T('Delineado marrón', 'Brown liner', 'Delineado marrom', 'Trait brun'),
        _T(
          'Delineado marrón con una cola corta que siga la dirección de la línea inferior. Máscara arriba y abajo.',
          'Brown liner with a short flick following the angle of the lower lash line. Mascara on top and bottom lashes.',
          'Delineado marrom com um gatinho curto seguindo a direção da linha inferior. Máscara em cima e embaixo.',
          'Trait brun avec une courte virgule qui suit la ligne des cils inférieurs. Mascara en haut et en bas.',
        ),
      ),
      _browsSoft,
      _Step(
        [TutorialPart.cheeks],
        _T('Rubor suave', 'Soft blush', 'Blush suave', 'Blush léger'),
        _T(
          'Rubor durazno apenas en las manzanas de las mejillas. Mejor poco y en capas: tiene que parecer tu color natural.',
          'Peach blush just on the apples of the cheeks. Build it up in light layers: it should look like your natural flush.',
          'Blush pêssego só nas maçãs do rosto. Melhor pouco e em camadas: tem que parecer sua cor natural.',
          'Blush pêche juste sur le haut des joues. Peu à la fois, en couches : il doit ressembler à votre teint naturel.',
        ),
      ),
      _Step(
        [TutorialPart.lips],
        _T('Labios nude', 'Nude lips', 'Lábios nude', 'Lèvres nude'),
        _T(
          'Labial nude rosado-marrón satinado. Delineá con un lápiz del mismo tono si querés más definición.',
          'Satin rosy-brown nude lipstick. Line with a matching pencil if you want more definition.',
          'Batom nude rosado-amarronzado acetinado. Contorne com um lápis do mesmo tom se quiser mais definição.',
          "Rouge nude brun rosé satiné. Soulignez avec un crayon assorti pour plus de définition.",
        ),
      ),
    ],

    // ── Noche de fiesta ──
    'night_smoky_grey': [
      _prepNight,
      _Step(
        [TutorialPart.lid],
        _T('Gris en el párpado', 'Grey lid', 'Cinza na pálpebra', 'Gris sur la paupière'),
        _T(
          'Sombra gris carbón con brillo en todo el párpado móvil, a toques para que cargue color.',
          'Shimmery charcoal-grey shadow over the whole mobile lid, patted on so it builds colour.',
          'Sombra cinza-chumbo cintilante na pálpebra móvel toda, batidinho para carregar cor.',
          'Fard gris anthracite irisé sur toute la paupière mobile, en tapotant pour intensifier.',
        ),
      ),
      _Step(
        [TutorialPart.crease, TutorialPart.outerV],
        _T('El ahumado', 'The smoke', 'O esfumado', "L'effet smoky"),
        _T(
          'Marrón grisáceo en el pliegue y casi negro en la esquina externa. Difuminá los bordes hasta que no quede ningún corte.',
          'Greyish brown in the crease and near-black on the outer corner. Blend the edges until there are no harsh lines.',
          'Marrom acinzentado no côncavo e quase preto no canto externo. Esfume as bordas até não ficar nenhuma marca.',
          "Brun grisé dans le creux et presque noir au coin externe. Estompez les bords jusqu'à ne plus voir de démarcation.",
        ),
      ),
      _Step(
        [TutorialPart.lowerLid],
        _T('Párpado inferior', 'Lower lash line', 'Pálpebra inferior', 'Ras des cils inférieurs'),
        _T(
          'La sombra gris oscura por debajo de las pestañas, uniéndola con la V externa.',
          'The dark grey shadow under the lower lashes, joining it up with the outer V.',
          'A sombra cinza-escura abaixo dos cílios inferiores, unindo com o V externo.',
          'Le fard gris foncé sous les cils inférieurs, en le reliant au V externe.',
        ),
      ),
      _Step(
        [TutorialPart.liner, TutorialPart.lashes],
        _T('Delineado intenso', 'Intense liner', 'Delineado intenso', 'Trait intense'),
        _T(
          'Lápiz negro en la línea de agua superior y un delineado ahumado con cola corta. Dos capas de máscara.',
          'Black pencil on the upper waterline and a smudged liner with a short flick. Two coats of mascara.',
          'Lápis preto na linha d’água superior e um delineado esfumado com gatinho curto. Duas camadas de máscara.',
          "Crayon noir sur la muqueuse supérieure et un trait estompé avec une courte virgule. Deux couches de mascara.",
        ),
      ),
      _browsSoft,
      _Step(
        [TutorialPart.contour, TutorialPart.cheeks, TutorialPart.highlight],
        _T('Esculpir el rostro', 'Sculpt the face', 'Esculpir o rosto', 'Sculpter le visage'),
        _T(
          'Contorno bajo el pómulo, rubor durazno por encima y un toque de iluminador en la cima del pómulo.',
          'Contour under the cheekbone, peach blush just above it and a touch of highlighter on top of the cheekbone.',
          'Contorno abaixo da maçã do rosto, blush pêssego logo acima e um toque de iluminador no topo da maçã.',
          'Contouring sous la pommette, blush pêche juste au-dessus et une touche d’enlumineur sur le haut de la pommette.',
        ),
      ),
      _Step(
        [TutorialPart.lips],
        _T('Labios rosa nude', 'Rosy-nude lips', 'Lábios nude rosado', 'Lèvres nude rosé'),
        _T(
          'Con ojos tan intensos, el labio va suave: labial rosa nude satinado.',
          'With eyes this intense, keep the lips soft: a satin rosy-nude lipstick.',
          'Com olhos tão intensos, o lábio fica suave: batom nude rosado acetinado.',
          'Avec des yeux aussi intenses, les lèvres restent douces : un rouge nude rosé satiné.',
        ),
      ),
    ],
    'night_golden_bronze': [
      _prepNight,
      _Step(
        [TutorialPart.lid, TutorialPart.glitter],
        _T('Párpado dorado', 'Gold lid', 'Pálpebra dourada', 'Paupière dorée'),
        _T(
          'Dorado metálico en el párpado móvil, con el dedo apenas humedecido para máxima intensidad. Un toque de glitter dorado en el centro.',
          'Metallic gold on the mobile lid, applied with a slightly damp fingertip for maximum intensity. A touch of gold glitter in the centre.',
          'Dourado metálico na pálpebra móvel, com o dedo levemente umedecido para intensidade máxima. Um toque de glitter dourado no centro.',
          "Doré métallique sur la paupière mobile, au doigt légèrement humide pour un maximum d'intensité. Une touche de paillettes dorées au centre.",
        ),
      ),
      _Step(
        [TutorialPart.crease, TutorialPart.outerV],
        _T('Marco bronce', 'Bronze frame', 'Moldura bronze', 'Contour bronze'),
        _T(
          'Bronce mate en el pliegue y chocolate en la V externa. Difuminá hacia arriba y afuera, sin tapar el dorado.',
          'Matte bronze in the crease and chocolate in the outer V. Blend up and out without covering the gold.',
          'Bronze matte no côncavo e chocolate no V externo. Esfume para cima e para fora, sem cobrir o dourado.',
          "Bronze mat dans le creux et chocolat dans le V externe. Estompez vers le haut et l'extérieur sans couvrir le doré.",
        ),
      ),
      _Step(
        [TutorialPart.lowerLid],
        _T('Abajo, bronce', 'Bronze underneath', 'Bronze embaixo', 'Bronze en dessous'),
        _T(
          'El marrón bronce por debajo de las pestañas inferiores, más marcado en la mitad externa.',
          'The bronze brown under the lower lashes, stronger on the outer half.',
          'O marrom bronze abaixo dos cílios inferiores, mais marcado na metade externa.',
          'Le brun bronze sous les cils inférieurs, plus marqué sur la moitié externe.',
        ),
      ),
      _Step(
        [TutorialPart.liner, TutorialPart.lashes],
        _T('Delineado y pestañas', 'Liner and lashes', 'Delineado e cílios', 'Trait et cils'),
        _T(
          'Delineado marrón oscuro con cola media. Dos capas de máscara o pestañas postizas naturales.',
          'Dark brown liner with a medium flick. Two coats of mascara or natural false lashes.',
          'Delineado marrom-escuro com gatinho médio. Duas camadas de máscara ou cílios postiços naturais.',
          'Trait brun foncé avec une virgule moyenne. Deux couches de mascara ou des faux cils naturels.',
        ),
      ),
      _browsSoft,
      _Step(
        [TutorialPart.cheeks, TutorialPart.highlight],
        _T(
          'Rubor e iluminador dorado',
          'Blush and gold highlight',
          'Blush e iluminador dourado',
          'Blush et enlumineur doré',
        ),
        _T(
          'Rubor terracota suave en la parte alta del pómulo e iluminador dorado encima, hasta la sien.',
          'Soft terracotta blush high on the cheekbone and gold highlighter on top, up to the temple.',
          'Blush terracota suave no alto da maçã do rosto e iluminador dourado por cima, até a têmpora.',
          "Blush terracotta léger en haut de la pommette et enlumineur doré par-dessus, jusqu'à la tempe.",
        ),
      ),
      _Step(
        [TutorialPart.lips],
        _T('Labios nude cálidos', 'Warm nude lips', 'Lábios nude quentes', 'Lèvres nude chaudes'),
        _T(
          'Labial nude cálido satinado para que el protagonista sea el ojo dorado.',
          'A warm satin nude lipstick so the gold eyes take centre stage.',
          'Batom nude quente acetinado para o olho dourado ser o protagonista.',
          'Un rouge nude chaud satiné pour laisser la vedette aux yeux dorés.',
        ),
      ),
    ],

    // ── Cóctel ──
    'cocktail_copper': [
      _prepLight,
      _Step(
        [TutorialPart.lid, TutorialPart.crease, TutorialPart.glitter],
        _T('Cobre luminoso', 'Glowing copper', 'Cobre luminoso', 'Cuivre lumineux'),
        _T(
          'Cobre con brillo en el párpado móvil, terracota mate en el pliegue y unos destellos en el centro del párpado.',
          'Shimmery copper on the mobile lid, matte terracotta in the crease and a little sparkle in the centre of the lid.',
          'Cobre cintilante na pálpebra móvel, terracota matte no côncavo e um pouco de brilho no centro da pálpebra.',
          'Cuivre irisé sur la paupière mobile, terracotta mat dans le creux et quelques paillettes au centre de la paupière.',
        ),
      ),
      _Step(
        [TutorialPart.innerCorner, TutorialPart.lowerLid],
        _T(
          'Lagrimal y línea inferior',
          'Inner corner and lower lash line',
          'Canto interno e linha inferior',
          'Coin interne et ras des cils inférieurs',
        ),
        _T(
          'Durazno claro con brillo en el lagrimal y un marrón cálido difuminado bajo las pestañas inferiores.',
          'Light shimmery peach on the inner corner and a soft warm brown under the lower lashes.',
          'Pêssego claro cintilante no canto interno e um marrom quente esfumado abaixo dos cílios inferiores.',
          'Pêche clair irisé au coin interne et un brun chaud estompé sous les cils inférieurs.',
        ),
      ),
      _Step(
        [TutorialPart.liner, TutorialPart.lashes],
        _T('Delineado con cola', 'Flicked liner', 'Delineado com gatinho', 'Trait avec virgule'),
        _T(
          'Delineado marrón oscuro con una cola media hacia arriba. Máscara bien cargada en las pestañas externas.',
          'Dark brown liner with a medium upward flick. Plenty of mascara on the outer lashes.',
          'Delineado marrom-escuro com um gatinho médio para cima. Máscara bem carregada nos cílios externos.',
          'Trait brun foncé avec une virgule moyenne vers le haut. Beaucoup de mascara sur les cils externes.',
        ),
      ),
      _browsSoft,
      _Step(
        [TutorialPart.cheeks, TutorialPart.highlight],
        _T('Glow', 'Glow', 'Glow', 'Éclat'),
        _T(
          'Rubor coral alto en el pómulo e iluminador generoso encima; un poco también en el arco de cupido.',
          "Coral blush high on the cheekbone and generous highlighter on top; a little on the cupid's bow too.",
          'Blush coral no alto da maçã do rosto e iluminador generoso por cima; um pouco também no arco do cupido.',
          "Blush corail en haut de la pommette et enlumineur généreux par-dessus ; un peu aussi sur l'arc de Cupidon.",
        ),
      ),
      _Step(
        [TutorialPart.lips],
        _T('Labios cobre glossy', 'Glossy copper lips', 'Lábios cobre com gloss', 'Lèvres cuivre brillantes'),
        _T(
          'Labial durazno cobrizo y gloss transparente encima, más cargado en el centro de los labios.',
          'Coppery peach lipstick with clear gloss on top, more of it on the centre of the lips.',
          'Batom pêssego acobreado e gloss transparente por cima, mais carregado no centro dos lábios.',
          'Rouge pêche cuivré et gloss transparent par-dessus, davantage au centre des lèvres.',
        ),
      ),
    ],
    'cocktail_champagne_smoky': [
      _prepNight,
      _Step(
        [TutorialPart.lid],
        _T('Párpado champagne', 'Champagne lid', 'Pálpebra champagne', 'Paupière champagne'),
        _T(
          'Champagne plateado con brillo en los dos tercios internos del párpado móvil.',
          'Silvery shimmery champagne on the inner two thirds of the mobile lid.',
          'Champagne prateado cintilante nos dois terços internos da pálpebra móvel.',
          'Champagne argenté irisé sur les deux tiers internes de la paupière mobile.',
        ),
      ),
      _Step(
        [TutorialPart.crease, TutorialPart.outerV],
        _T('V negra', 'Black outer V', 'V preto', 'V noir'),
        _T(
          'Marrón medio en el pliegue para la transición y negro mate en la esquina externa, estirado hacia la cola del delineado.',
          'Mid-brown in the crease as a transition and matte black on the outer corner, pulled out towards the tail of the liner.',
          'Marrom médio no côncavo como transição e preto matte no canto externo, puxado em direção à ponta do delineado.',
          "Brun moyen dans le creux comme transition et noir mat au coin externe, étiré vers la pointe de l'eye-liner.",
        ),
      ),
      _Step(
        [TutorialPart.lowerLid],
        _T('Ahumado inferior', 'Smoky lower lash line', 'Esfumado inferior', 'Smoky en dessous'),
        _T(
          'Marrón oscuro por debajo de las pestañas, solo en la mitad externa, unido a la V.',
          'Dark brown under the lashes, only on the outer half, joined up with the V.',
          'Marrom-escuro abaixo dos cílios, só na metade externa, unido ao V.',
          'Brun foncé sous les cils, seulement sur la moitié externe, relié au V.',
        ),
      ),
      _Step(
        [TutorialPart.liner, TutorialPart.lashes],
        _T('Delineado alado', 'Winged liner', 'Delineado gatinho', 'Eye-liner ailé'),
        _T(
          'Delineador negro líquido con una cola larga que apunte a la cola de la ceja. Máscara bien cargada o pestañas postizas.',
          'Black liquid liner with a long wing pointing towards the tail of the brow. Lots of mascara or false lashes.',
          'Delineador preto líquido com um gatinho longo apontando para a ponta da sobrancelha. Máscara bem carregada ou cílios postiços.',
          "Eye-liner liquide noir avec une longue aile pointée vers la queue du sourcil. Beaucoup de mascara ou des faux cils.",
        ),
      ),
      _browsSoft,
      _Step(
        [TutorialPart.contour, TutorialPart.cheeks],
        _T('Contorno y rubor', 'Contour and blush', 'Contorno e blush', 'Contouring et blush'),
        _T(
          'Contorno bajo el pómulo y apenas un rubor rosado tostado encima, para no competir con los ojos.',
          'Contour under the cheekbone and just a little toasted-rose blush above it, so it does not compete with the eyes.',
          'Contorno abaixo da maçã do rosto e só um pouco de blush rosado queimado acima, para não competir com os olhos.',
          'Contouring sous la pommette et juste un peu de blush rose brûlé au-dessus, pour ne pas concurrencer les yeux.',
        ),
      ),
      _Step(
        [TutorialPart.lips],
        _T('Labios nude malva', 'Mauve-nude lips', 'Lábios nude malva', 'Lèvres nude mauve'),
        _T(
          'Labial nude malva satinado, delineado con un lápiz del mismo tono.',
          'Satin mauve-nude lipstick, lined with a matching pencil.',
          'Batom nude malva acetinado, contornado com lápis do mesmo tom.',
          'Rouge nude mauve satiné, souligné avec un crayon assorti.',
        ),
      ),
    ],
    'cocktail_mocha': [
      _prepLight,
      _Step(
        [TutorialPart.lid, TutorialPart.crease],
        _T('Bronce satinado', 'Satin bronze', 'Bronze acetinado', 'Bronze satiné'),
        _T(
          'Bronce cobrizo con brillo en el párpado móvil y marrón cálido mate en el pliegue.',
          'Shimmery coppery bronze on the mobile lid and warm matte brown in the crease.',
          'Bronze acobreado cintilante na pálpebra móvel e marrom quente matte no côncavo.',
          'Bronze cuivré irisé sur la paupière mobile et brun chaud mat dans le creux.',
        ),
      ),
      _Step(
        [TutorialPart.outerV],
        _T('Profundidad', 'Depth', 'Profundidade', 'Profondeur'),
        _T(
          'Marrón chocolate en la V externa, difuminado hacia arriba siguiendo la dirección de la cola del delineado.',
          'Chocolate brown in the outer V, blended upwards along the line of the liner wing.',
          'Marrom chocolate no V externo, esfumado para cima seguindo a direção do gatinho.',
          "Brun chocolat dans le V externe, estompé vers le haut dans le prolongement de l'aile.",
        ),
      ),
      _Step(
        [TutorialPart.innerCorner],
        _T('Lagrimal dorado', 'Golden inner corner', 'Canto interno dourado', 'Coin interne doré'),
        _T(
          'Dorado claro con brillo en el lagrimal para iluminar.',
          'Light shimmery gold on the inner corner to brighten.',
          'Dourado claro cintilante no canto interno para iluminar.',
          'Doré clair irisé au coin interne pour illuminer.',
        ),
      ),
      _Step(
        [TutorialPart.liner, TutorialPart.lashes],
        _T('Delineado alado', 'Winged liner', 'Delineado gatinho', 'Eye-liner ailé'),
        _T(
          'Delineador negro con cola larga y afilada. Dos capas de máscara.',
          'Black liner with a long, sharp wing. Two coats of mascara.',
          'Delineador preto com gatinho longo e afiado. Duas camadas de máscara.',
          'Eye-liner noir avec une aile longue et effilée. Deux couches de mascara.',
        ),
      ),
      _browsSoft,
      _Step(
        [TutorialPart.cheeks, TutorialPart.highlight],
        _T('Rubor terracota', 'Terracotta blush', 'Blush terracota', 'Blush terracotta'),
        _T(
          'Rubor terracota en las manzanas de las mejillas, difuminado hacia la sien, e iluminador dorado en el pómulo.',
          'Terracotta blush on the apples of the cheeks, blended towards the temple, and gold highlighter on the cheekbone.',
          'Blush terracota nas maçãs do rosto, esfumado em direção à têmpora, e iluminador dourado na maçã.',
          'Blush terracotta sur le haut des joues, estompé vers la tempe, et enlumineur doré sur la pommette.',
        ),
      ),
      _Step(
        [TutorialPart.lips],
        _T('Labios mocha', 'Mocha lips', 'Lábios mocha', 'Lèvres moka'),
        _T(
          'Delineá con lápiz marrón, rellená con labial malva-marrón y sumá gloss encima.',
          'Line with a brown pencil, fill in with a mauve-brown lipstick and add gloss on top.',
          'Contorne com lápis marrom, preencha com batom malva-amarronzado e finalize com gloss.',
          'Soulignez au crayon brun, remplissez avec un rouge brun mauve et ajoutez du gloss.',
        ),
      ),
    ],

    'cocktail_icy_blue': [
      _prepNight,
      _Step(
        [TutorialPart.lid],
        _T('Celeste perlado', 'Pearly sky blue', 'Azul-celeste perolado', 'Bleu ciel nacré'),
        _T(
          'Celeste con brillo en todo el párpado móvil, a toques con el dedo para que rinda el brillo. Difuminá el borde hacia afuera y un poco hacia arriba.',
          'Shimmery sky blue over the whole mobile lid, patted on with a finger so the shine shows. Blend the edge outwards and slightly up.',
          'Azul-celeste cintilante na pálpebra móvel toda, batidinho com o dedo para o brilho render. Esfume a borda para fora e um pouco para cima.',
          "Bleu ciel irisé sur toute la paupière mobile, tapoté au doigt pour faire ressortir l'éclat. Estompez le bord vers l'extérieur et un peu vers le haut.",
        ),
      ),
      _Step(
        [TutorialPart.outerV, TutorialPart.lowerLid],
        _T('Profundidad en azul', 'Deeper blue', 'Profundidade em azul', 'Profondeur en bleu'),
        _T(
          'Azul más intenso en la esquina externa, en forma de V suave, y el azul medio con brillo bajo las pestañas inferiores, uniéndose con la esquina.',
          'A deeper blue on the outer corner in a soft V, and the mid blue with shimmer under the lower lashes, joining the corner.',
          'Azul mais intenso no canto externo, em V suave, e o azul médio cintilante abaixo dos cílios inferiores, unindo com o canto.',
          "Un bleu plus intense au coin externe en V doux, et le bleu moyen irisé sous les cils inférieurs, en rejoignant le coin.",
        ),
      ),
      _Step(
        [TutorialPart.innerCorner],
        _T('Lagrimal helado', 'Icy inner corner', 'Canto interno gelado', 'Coin interne glacé'),
        _T(
          'Un toque de celeste casi blanco con brillo en el lagrimal para abrir la mirada.',
          'A touch of almost-white shimmery blue on the inner corner to open up the eyes.',
          'Um toque de azul quase branco cintilante no canto interno para abrir o olhar.',
          "Une touche de bleu presque blanc irisé au coin interne pour ouvrir le regard.",
        ),
      ),
      _Step(
        [TutorialPart.liner, TutorialPart.lashes],
        _T('Delineado fino y pestañas', 'Thin liner and lashes', 'Delineado fino e cílios', 'Trait fin et cils'),
        _T(
          'Delineado negro fino pegado a las pestañas con una cola corta, y máscara en varias capas.',
          'Thin black liner tight against the lashes with a short flick, and several coats of mascara.',
          'Delineado preto fino rente aos cílios com um gatinho curto, e máscara em várias camadas.',
          'Trait noir fin au ras des cils avec une petite virgule, et plusieurs couches de mascara.',
        ),
      ),
      _browsSoft,
      _Step(
        [TutorialPart.cheeks, TutorialPart.contour, TutorialPart.highlight],
        _T('Pómulos rosados', 'Rosy cheekbones', 'Maçãs rosadas', 'Pommettes rosées'),
        _T(
          'Contorno cálido bajo el pómulo, rubor durazno rosado encima, bien alto, e iluminador en la parte más alta del pómulo.',
          'Warm contour under the cheekbone, rosy peach blush above it, nice and high, and highlighter on the top of the cheekbone.',
          'Contorno quente abaixo da maçã do rosto, blush pêssego rosado por cima, bem alto, e iluminador no ponto mais alto da maçã.',
          "Contouring chaud sous la pommette, blush pêche rosé au-dessus, bien haut, et enlumineur sur le haut de la pommette.",
        ),
      ),
      _Step(
        [TutorialPart.lips],
        _T('Labios rosados con brillo', 'Glossy pink lips', 'Lábios rosados com brilho', 'Lèvres roses brillantes'),
        _T(
          'Perfilá con un lápiz rosado un poco más oscuro, rellená con labial rosa y un toque de gloss en el centro.',
          'Line with a slightly darker pink pencil, fill in with pink lipstick and add a touch of gloss in the centre.',
          'Contorne com um lápis rosado um pouco mais escuro, preencha com batom rosa e um toque de gloss no centro.',
          "Dessinez le contour avec un crayon rose un peu plus foncé, remplissez au rouge rose et ajoutez une touche de gloss au centre.",
        ),
      ),
    ],
    // ── Gótico ──
    'gothic_vampire': [
      _prepGothic,
      _Step(
        [TutorialPart.lid, TutorialPart.crease],
        _T('Párpado bordó', 'Burgundy lid', 'Pálpebra bordô', 'Paupière bordeaux'),
        _T(
          'Bordó satinado en todo el párpado móvil y vino oscuro en el pliegue, difuminado hacia arriba.',
          'Satin burgundy over the whole mobile lid and dark wine in the crease, blended upwards.',
          'Bordô acetinado na pálpebra móvel toda e vinho escuro no côncavo, esfumado para cima.',
          'Bordeaux satiné sur toute la paupière mobile et lie-de-vin foncé dans le creux, estompé vers le haut.',
        ),
      ),
      _Step(
        [TutorialPart.outerV, TutorialPart.lowerLid],
        _T('Ojo rodeado', 'All-around eye', 'Olho contornado', 'Œil cerclé'),
        _T(
          'Casi negro en la V externa y bordó por debajo de las pestañas, rodeando todo el ojo.',
          'Near-black in the outer V and burgundy under the lower lashes, surrounding the whole eye.',
          'Quase preto no V externo e bordô abaixo dos cílios inferiores, contornando o olho todo.',
          "Presque noir dans le V externe et bordeaux sous les cils inférieurs, tout autour de l'œil.",
        ),
      ),
      _Step(
        [TutorialPart.liner, TutorialPart.lashes],
        _T('Delineado gráfico', 'Graphic liner', 'Delineado gráfico', 'Trait graphique'),
        _T(
          'Delineador negro líquido grueso con cola larga y afilada. Lápiz negro en la línea de agua. Dos capas de máscara.',
          'Thick black liquid liner with a long, sharp wing. Black pencil on the waterline. Two coats of mascara.',
          'Delineador preto líquido grosso com gatinho longo e afiado. Lápis preto na linha d’água. Duas camadas de máscara.',
          'Eye-liner liquide noir épais avec une aile longue et effilée. Crayon noir sur la muqueuse. Deux couches de mascara.',
        ),
      ),
      _browsDefined,
      _Step(
        [TutorialPart.contour],
        _T('Contorno marcado', 'Sharp contour', 'Contorno marcado', 'Contouring marqué'),
        _T(
          'Contorno de tono frío bajo el pómulo y en las sienes. Sin rubor: el color está en los ojos y la boca.',
          'Cool-toned contour under the cheekbone and on the temples. No blush: the colour lives on the eyes and lips.',
          'Contorno de tom frio abaixo da maçã do rosto e nas têmporas. Sem blush: a cor fica nos olhos e na boca.',
          'Contouring froid sous la pommette et sur les tempes. Pas de blush : la couleur est sur les yeux et la bouche.',
        ),
      ),
      _Step(
        [TutorialPart.lips],
        _T('Labios vampiro', 'Vampire lips', 'Lábios vampiro', 'Lèvres vampire'),
        _T(
          'Delineá con lápiz vino, rellená con labial cereza oscuro y sumá gloss en el centro. Limpiá el borde con corrector.',
          'Line with a wine pencil, fill in with a dark cherry lipstick and add gloss to the centre. Clean the edge with concealer.',
          'Contorne com lápis vinho, preencha com batom cereja escuro e finalize com gloss no centro. Limpe a borda com corretivo.',
          "Soulignez au crayon lie-de-vin, remplissez avec un rouge cerise foncé et ajoutez du gloss au centre. Nettoyez le contour à l'anticernes.",
        ),
      ),
    ],
    'gothic_plum': [
      _prepGothic,
      _Step(
        [TutorialPart.lid, TutorialPart.crease],
        _T('Ciruela con brillo', 'Shimmery plum', 'Ameixa cintilante', 'Prune irisée'),
        _T(
          'Ciruela con brillo en el párpado móvil, a toques, y ciruela oscuro mate en el pliegue.',
          'Shimmery plum patted onto the mobile lid and dark matte plum in the crease.',
          'Ameixa cintilante batidinho na pálpebra móvel e ameixa-escuro matte no côncavo.',
          'Prune irisée tapotée sur la paupière mobile et prune foncée mate dans le creux.',
        ),
      ),
      _Step(
        [TutorialPart.outerV, TutorialPart.lowerLid],
        _T('Ahumado ciruela y negro', 'Plum and black smoke', 'Esfumado ameixa e preto', 'Smoky prune et noir'),
        _T(
          'Negro en la V externa, difuminado hacia el ciruela, y la sombra ciruela con brillo por debajo de las pestañas.',
          'Black in the outer V, blended into the plum, and the shimmery plum under the lower lashes.',
          'Preto no V externo, esfumado em direção ao ameixa, e a sombra ameixa cintilante abaixo dos cílios inferiores.',
          'Noir dans le V externe, estompé vers la prune, et le fard prune irisé sous les cils inférieurs.',
        ),
      ),
      _Step(
        [TutorialPart.liner, TutorialPart.lashes],
        _T('Delineado y pestañas', 'Liner and lashes', 'Delineado e cílios', 'Trait et cils'),
        _T(
          'Delineador negro con cola larga y lápiz negro en la línea de agua. Máscara bien cargada.',
          'Black liner with a long wing and black pencil on the waterline. Plenty of mascara.',
          'Delineador preto com gatinho longo e lápis preto na linha d’água. Máscara bem carregada.',
          'Eye-liner noir avec une longue aile et crayon noir sur la muqueuse. Beaucoup de mascara.',
        ),
      ),
      _browsDefined,
      _Step(
        [TutorialPart.contour, TutorialPart.highlight],
        _T(
          'Contorno e iluminador frío',
          'Contour and cool highlight',
          'Contorno e iluminador frio',
          'Contouring et enlumineur froid',
        ),
        _T(
          'Contorno frío bajo el pómulo y un iluminador perlado muy sutil en la cima del pómulo.',
          'Cool contour under the cheekbone and a very subtle pearly highlighter on top of the cheekbone.',
          'Contorno frio abaixo da maçã do rosto e um iluminador perolado bem sutil no topo da maçã.',
          'Contouring froid sous la pommette et un enlumineur nacré très subtil sur le haut de la pommette.',
        ),
      ),
      _Step(
        [TutorialPart.lips],
        _T('Labios ciruela mate', 'Matte plum lips', 'Lábios ameixa matte', 'Lèvres prune mates'),
        _T(
          'Lápiz ciruela en todo el labio como base y labial mate bordó-ciruela encima, con pincel para un borde nítido.',
          'Plum pencil over the whole lip as a base and matte burgundy-plum lipstick on top, applied with a brush for a crisp edge.',
          'Lápis ameixa no lábio todo como base e batom matte bordô-ameixa por cima, com pincel para uma borda nítida.',
          'Crayon prune sur toute la lèvre en base et rouge mat bordeaux-prune par-dessus, au pinceau pour un contour net.',
        ),
      ),
    ],
    'gothic_black': [
      _prepGothic,
      _Step(
        [TutorialPart.lid, TutorialPart.crease],
        _T('Negro en el párpado', 'Black lid', 'Preto na pálpebra', 'Noir sur la paupière'),
        _T(
          'Sombra negra a toques en todo el párpado móvil y carbón mate en el pliegue para difuminar el borde.',
          'Black shadow patted over the whole mobile lid and matte charcoal in the crease to soften the edge.',
          'Sombra preta batidinho na pálpebra móvel toda e grafite matte no côncavo para esfumar a borda.',
          'Fard noir tapoté sur toute la paupière mobile et anthracite mat dans le creux pour adoucir le bord.',
        ),
      ),
      _Step(
        [TutorialPart.outerV, TutorialPart.lowerLid],
        _T('Ahumado completo', 'Full smoky eye', 'Esfumado completo', 'Smoky complet'),
        _T(
          'Negro intenso en la esquina externa y por debajo de todo el ojo, uniendo arriba y abajo.',
          'Intense black on the outer corner and under the whole eye, joining top and bottom.',
          'Preto intenso no canto externo e abaixo do olho todo, unindo em cima e embaixo.',
          "Noir intense au coin externe et sous tout l'œil, en reliant le haut et le bas.",
        ),
      ),
      _Step(
        [TutorialPart.liner, TutorialPart.lashes],
        _T('Delineado negro', 'Black liner', 'Delineado preto', 'Trait noir'),
        _T(
          'Delineado negro grueso con cola, kohl negro en las dos líneas de agua y máscara en capas.',
          'Thick black winged liner, black kohl on both waterlines and layered mascara.',
          'Delineado preto grosso com gatinho, kajal preto nas duas linhas d’água e máscara em camadas.',
          'Trait noir épais avec virgule, khôl noir sur les deux muqueuses et mascara en couches.',
        ),
      ),
      _browsDefined,
      _Step(
        [TutorialPart.contour, TutorialPart.highlight],
        _T('Pómulos marcados', 'Defined cheekbones', 'Maçãs marcadas', 'Pommettes sculptées'),
        _T(
          'Contorno gris-topo bajo el pómulo y un toque de iluminador frío encima. Sin rubor.',
          'Greyish-taupe contour under the cheekbone and a touch of cool highlighter above it. No blush.',
          'Contorno cinza-taupe abaixo da maçã do rosto e um toque de iluminador frio acima. Sem blush.',
          'Contouring gris-taupe sous la pommette et une touche d’enlumineur froid au-dessus. Pas de blush.',
        ),
      ),
      _Step(
        [TutorialPart.lips],
        _T('Labios negros', 'Black lips', 'Lábios pretos', 'Lèvres noires'),
        _T(
          'Exfoliá y poné bálsamo antes. Lápiz negro en todo el labio y labial negro mate con pincel; limpiá el borde con corrector.',
          'Exfoliate and apply balm first. Black pencil over the whole lip and matte black lipstick with a brush; clean the edge with concealer.',
          'Esfolie e passe bálsamo antes. Lápis preto no lábio todo e batom preto matte com pincel; limpe a borda com corretivo.',
          "Exfoliez et appliquez un baume avant. Crayon noir sur toute la lèvre et rouge noir mat au pinceau ; nettoyez le contour à l'anticernes.",
        ),
      ),
    ],
    // ── Delineado ──
    'liner_black': _linerSteps,
    'liner_brown': _linerSteps,
    'liner_navy': _linerSteps,
    'liner_green': _linerSteps,
    'liner_plum': _linerSteps,
    'liner_burgundy': _linerSteps,
  };
}
