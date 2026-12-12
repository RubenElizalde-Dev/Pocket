import 'dart:math';

abstract final class HomeMessages {
  static const all = [
    'Todo lo importante, en tu bolsillo.',
    'Tus secretos están a salvo aquí.',
    'Hoy es un buen día para organizarte.',
    'Tu mochila digital, siempre contigo.',
    'Sin nube ni servidores: solo tú.',
    'Lo que guardas aquí, se queda aquí.',
    'Todo cifrado, todo tuyo.',
    'Ordenado y cifrado, como debe ser.',
    '¿Listo para tu próxima aventura?',
    'Pequeños pasos, gran organización.',
  ];

  static final _random = Random();
  static int? _lastIndex;

  static String pick() {
    var index = _random.nextInt(all.length);
    if (index == _lastIndex) index = (index + 1) % all.length;
    _lastIndex = index;
    return all[index];
  }
}
