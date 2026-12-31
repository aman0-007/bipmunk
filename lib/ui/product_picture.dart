import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../data/models.dart';

/// A simple drawing of a product, made from its name and category. Nothing is stored or loaded, so
/// new products get one too.
class ProductPicture extends StatelessWidget {
  ProductPicture(StockItem item, {super.key, required this.size})
    : name = item.name,
      category = item.category;

  /// For a product that is still being written down.
  const ProductPicture.of(this.name, this.category, {super.key, required this.size});

  final String name;
  final String category;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: _backdrop,
        borderRadius: BorderRadius.circular(size > 100 ? 24 : 12),
      ),
      child: CustomPaint(painter: _ProductPainter(name, category)),
    ),
  );
}

/// The categories that have drawings of their own.
const productCategories = [
  'Fruit and vegetables',
  'Dairy',
  'Eggs and bread',
  'Rice and grains',
  'Atta and flour',
  'Dal and pulses',
  'Oil and ghee',
  'Salt and masala',
  'Sugar and jaggery',
  'Tea and coffee',
  'Health drinks',
  'Biscuits',
  'Chips and namkeen',
  'Noodles and breakfast',
  'Spreads and sauces',
  'Chocolate and sweets',
  'Cold drinks',
  'Water and soda',
  'Personal care',
  'Home care',
  'Stationery',
];

/// What a product comes in.
enum Pack {
  pouch,
  roll,
  box,
  carton,
  bottle,
  drink,
  pump,
  jug,
  jar,
  can,
  cup,
  tube,
  book,
  battery,
  bowl,
  loose,
}

/// The first rule with a word that is in the name decides.
Pack packOf(String name, String category) {
  final text = name.toLowerCase();
  bool has(String words) => RegExp('\\b($words)').hasMatch(text);
  switch (category.toLowerCase()) {
    case 'fruit and vegetables' || 'eggs and bread' || 'sugar and jaggery':
      return Pack.loose;
    case 'rice and grains':
      return Pack.bowl;
    case 'dal and pulses':
      return has('chana dal|urad|masoor|rajma|kabuli')
          ? Pack.bowl
          : has('soya')
          ? Pack.box
          : Pack.pouch;
    case 'oil and ghee':
      return has('ghee')
          ? Pack.jar
          : has('[3-9] l|1[0-9] l')
          ? Pack.jug
          : Pack.bottle;
    case 'salt and masala':
      return has('salt|podi') ? Pack.pouch : Pack.box;
    case 'tea and coffee' || 'health drinks':
      return has('classic|elaichi|[2-9]00 g') && !has('taj|super|red') || has('boost 500')
          ? Pack.jar
          : has('bru|agni|[0-9.]+ g') && !has('[0-9]{3} g|1 kg')
          ? Pack.pouch
          : Pack.box;
    case 'dairy':
      if (has('dahi|curd')) return Pack.cup;
      if (has('butter |butter\$|cheese')) return Pack.box;
      if (has('buttermilk|milk 200')) return Pack.carton;
      return Pack.pouch;
    case 'chips and namkeen' || 'noodles and breakfast' || 'atta and flour':
      return Pack.pouch;
    case 'biscuits':
      return has('choco pie|cookies 450|dark fantasy choco') ? Pack.box : Pack.roll;
    case 'spreads and sauces':
      return has('ketchup') ? Pack.bottle : Pack.jar;
    case 'chocolate and sweets':
      return has('hajmola')
          ? Pack.jar
          : has('gems')
          ? Pack.pouch
          : Pack.roll;
    case 'cold drinks':
      if (has('red bull|diet coke|330')) return Pack.can;
      return has('frooti|appy|smoodh|coconut') ? Pack.carton : Pack.drink;
    case 'water and soda':
      return Pack.drink;
    case 'stationery':
      return has('book') ? Pack.book : Pack.bottle;
  }
  if (has('battery')) return Pack.battery;
  if (has('hand ?wash')) return Pack.pump;
  if (has('toothpaste|gel|lip balm|face wash|repair')) return Pack.tube;
  if (has('vaporub|buds|cream')) return Pack.jar;
  if (has('soap|freshener|eno')) return Pack.box;
  if (has('vim bar|bar ')) return Pack.roll;
  if (has('oil|shampoo|liquid|talc|cleaner|harpic|lizol')) return Pack.bottle;
  if (has('juice|water|soda|drink')) return Pack.drink;
  if (has('jam|honey|pickle|chutney')) return Pack.jar;
  return Pack.pouch;
}

/// The same in light and dark, so that white and black packs both stand out.
const _backdrop = Color(0xFFE6E2D6);
const _white = Color(0xFFFFFFFF);
const _red = Color(0xFFD8342B);
const _orange = Color(0xFFEE8A2C);
const _yellow = Color(0xFFF6C945);
const _green = Color(0xFF3F9A4C);
const _leaf = Color(0xFF6BB04A);
const _teal = Color(0xFF1F9C94);
const _sky = Color(0xFF5DB4E5);
const _blue = Color(0xFF2A5DB0);
const _purple = Color(0xFF6A3D9A);
const _pink = Color(0xFFE77AA0);
const _brown = Color(0xFF7A4A2B);
const _tan = Color(0xFFD9A566);
const _cream = Color(0xFFF6E7C1);
const _dark = Color(0xFF2E2A27);

/// The colour of the pack and of its label, by a word in the name. The first match wins.
const _colours = <(String, Color, Color)>[
  ('diet coke', Color(0xFFC9CDD1), _red),
  ('coca', _red, _white),
  ('thums', _blue, _red),
  ('sprite', _green, _yellow),
  ('7up nimbooz', _leaf, _yellow),
  ('7up', _green, _red),
  ('mountain dew', _leaf, _red),
  ('pepsi', _blue, _white),
  ('sting', _red, _dark),
  ('red bull', _blue, Color(0xFFC9CDD1)),
  ('maaza', _orange, _red),
  ('frooti', _yellow, _green),
  ('appy', _dark, _red),
  ('smoodh', _brown, _cream),
  ('pulpy', _orange, _green),
  ('coconut water', _leaf, _white),
  ('kinley soda', _dark, _yellow),
  ('soda', _teal, _white),
  ('bailley', _purple, _white),
  ('water', _sky, _white),
  ('parle-g', _yellow, _red),
  ('krackjack', _tan, _red),
  ('monaco', _yellow, _blue),
  ('hide and seek', _purple, _cream),
  ('good day', _sky, _yellow),
  ('bourbon', _brown, _orange),
  ('marie', _yellow, _blue),
  ('50-50', _green, _white),
  ('little hearts', _red, _pink),
  ('digestive', _tan, _green),
  ('nutrichoice', _orange, _purple),
  ('krunch', _purple, _orange),
  ('tiger', _red, _yellow),
  ('oreo', _blue, _white),
  ('dark fantasy', _dark, _orange),
  ('choco chip', _brown, _tan),
  ('cashew', _orange, _cream),
  ('nariyal', _green, _white),
  ('choco pie', _red, _brown),
  ('classic salted', _yellow, _red),
  ('yippee', _orange, _purple),
  ('magic masala', _blue, _orange),
  ('cream and onion', _leaf, _white),
  ('west indies', _orange, _red),
  ('puffcorn', _leaf, _yellow),
  ('kurkure', _orange, _green),
  ('uncle', _leaf, _yellow),
  ("lay's", _blue, _yellow),
  ('taka tak', _blue, _red),
  ('bhujia', _red, _yellow),
  ('crunchex', _sky, _orange),
  ('tangy', _red, _white),
  ('wafers', _white, _yellow),
  ('dairy milk', _purple, _white),
  ('5 star', _yellow, _red),
  ('gems', _purple, _pink),
  ('chocobakes', _purple, _tan),
  ('kitkat', _red, _white),
  ('dark chocolate', _dark, _orange),
  ('hajmola', _purple, _yellow),
  ('bournvita', _orange, _purple),
  ('boost', _red, _dark),
  ('glucose', _green, _yellow),
  ('red label', _red, _yellow),
  ('taj mahal', _blue, _cream),
  ('taaza tea', _green, _yellow),
  ('super dust', _green, _yellow),
  ('agni', _red, _orange),
  ('elaichi', _leaf, _brown),
  ('nescaf', _brown, _red),
  ('bru', _green, _brown),
  ('chocolate peanut', _brown, _sky),
  ('peanut', _tan, _sky),
  ('mayonnaise', _cream, _red),
  ('schezwan', _red, _dark),
  ('ketchup', _red, _green),
  ('mango', _orange, _green),
  ('jam', _red, _yellow),
  ('honey', _orange, _yellow),
  ('hakka', _dark, _red),
  ('noodles', _yellow, _red),
  ('peppy', _red, _yellow),
  ('veggie', _green, _yellow),
  ('masala oats', _orange, _red),
  ('quaker', _blue, _white),
  ('oats', _yellow, _red),
  ('muesli', _orange, _yellow),
  ('buttermilk', _white, _green),
  ('butter ', _yellow, _red),
  ('cheese', _blue, _yellow),
  ('paneer 200', _white, _green),
  ('milk', _white, _sky),
  ('gowardhan', _white, _red),
  ('dahi', _white, _green),
  ('ghee', _yellow, _red),
  ('sunflower', _yellow, _orange),
  ('rice bran', _tan, _green),
  ('groundnut', _tan, _red),
  ('immunity', _yellow, _green),
  ('almond', _tan, _purple),
  ('parachute', _blue, _white),
  ('active oil', _yellow, _red),
  ('oil', _yellow, _green),
  ('tata salt', _orange, _white),
  ('salt 1', _sky, _orange),
  ('jeera', _brown, _tan),
  ('amchur', _dark, _leaf),
  ('chilli powder', _red, _dark),
  ('jaljira', _teal, _leaf),
  ('chat masala', _green, _red),
  ('kitchen king', _yellow, _red),
  ('meat', _brown, _yellow),
  ('paneer', _orange, _white),
  ('sambar', _red, _green),
  ('sambhar', _tan, _red),
  ('kandi', _yellow, _brown),
  ('maida', _purple, _white),
  ('rawa', _green, _white),
  ('besan', _yellow, _white),
  ('poha', _orange, _white),
  ('vermicelli', _red, _cream),
  ('organic', _green, _cream),
  ('atta', _orange, _yellow),
  ('toor', _green, _yellow),
  ('moong', _leaf, _orange),
  ('kala chana', _green, _brown),
  ('soya', _red, _yellow),
  ('dant kanti', _white, _green),
  ('colgate', _red, _white),
  ('sensodyne', _sky, _white),
  ('toothpaste', _white, _red),
  ('pears', _orange, _cream),
  ('mysore', _red, _green),
  ('dove', _white, _blue),
  ('antiseptic', _brown, _green),
  ('dettol', _white, _green),
  ('santoor', _orange, _white),
  ('shampoo', _green, _yellow),
  ('talc', _pink, _white),
  ('aloe', _leaf, _white),
  ('lip balm', _white, _red),
  ('turmeric', _orange, _yellow),
  ('eno', _green, _red),
  ('vapo', _blue, _teal),
  ('buds', _sky, _white),
  ('surf', _blue, _red),
  ('wheel', _green, _yellow),
  ('rin', _sky, _blue),
  ('vim', _green, _yellow),
  ('bathroom', _red, _white),
  ('harpic', _blue, _red),
  ('lizol', _yellow, _blue),
  ('odonil', _teal, _pink),
  ('sabena', _teal, _dark),
  ('fevicol', _white, _blue),
  ('classmate', _blue, _white),
  ('navneet', _orange, _white),
];

/// For products without a colour of their own. The same name always gets the same one.
const _spare = [_red, _orange, _green, _teal, _blue, _purple, _brown, _leaf];

(Color, Color) _coloursOf(String name) {
  // Only from the start of a word: "oil" is not in "toilet".
  final text = ' ${name.toLowerCase()} ';
  for (final (word, pack, label) in _colours) {
    if (text.contains(' $word')) return (pack, label);
  }
  final sum = text.codeUnits.fold(0, (sum, unit) => sum + unit);
  return (_spare[sum % _spare.length], _white);
}

Color _mix(Color color, Color other, double amount) => Color.lerp(color, other, amount)!;

/// Draws on a square of 100 by 100.
class _ProductPainter extends CustomPainter {
  _ProductPainter(this.name, this.category);

  final String name;
  final String category;

  late Canvas _canvas;
  late Color _pack;
  late Color _label;

  Color get _shade => _mix(_pack, _dark, 0.18);

  void _path(Path path, Color color) => _canvas.drawPath(path, Paint()..color = color);
  void _oval(double x, double y, double w, double h, Color color) => _canvas.drawOval(
    Rect.fromCenter(center: Offset(x, y), width: w, height: h),
    Paint()..color = color,
  );
  void _rect(double x, double y, double w, double h, Color color, [double r = 0]) =>
      _canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
        Paint()..color = color,
      );
  void _line(Path path, Color color, double width) => _canvas.drawPath(
    path,
    Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round,
  );

  @override
  void paint(Canvas canvas, Size size) {
    _canvas = canvas;
    final (pack, label) = _coloursOf(name);
    _pack = pack;
    _label = label;
    canvas
      ..save()
      ..scale(size.width / 100, size.height / 100);
    switch (packOf(name, category)) {
      case Pack.pouch:
        _pouch();
      case Pack.roll:
        _roll();
      case Pack.box:
        _box();
      case Pack.carton:
        _carton();
      case Pack.bottle:
        _bottle();
      case Pack.drink:
        _drink();
      case Pack.pump:
        _pump();
      case Pack.jug:
        _jug();
      case Pack.jar:
        _jar();
      case Pack.can:
        _can();
      case Pack.cup:
        _cup();
      case Pack.tube:
        _tube();
      case Pack.book:
        _book();
      case Pack.battery:
        _battery();
      case Pack.bowl:
        _bowl();
      case Pack.loose:
        _loose();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ProductPainter old) => old.name != name || old.category != category;

  /// The first word of the name, as large as fits.
  void _word(double x, double y, double width, Color background, {double max = 11}) {
    final text = TextPainter(
      text: TextSpan(
        text: name.trim().split(' ').first,
        style: TextStyle(
          fontFamily: 'Onest',
          fontSize: 20,
          height: 1,
          fontWeight: FontWeight.w700,
          color: background.computeLuminance() > 0.4 ? _dark : _white,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    if (text.width == 0) return text.dispose();
    final scale = min(max / 20, width / text.width);
    _canvas
      ..save()
      ..translate(x, y)
      ..scale(scale);
    text.paint(_canvas, Offset(-text.width / 2, -text.height / 2));
    _canvas.restore();
    text.dispose();
  }

  /// A label in the second colour, with the word on it.
  void _band(double x, double y, double w, double h, [double r = 0]) {
    _rect(x, y, w, h, _label, r);
    _word(x + w / 2, y + h / 2, w - 5, _label);
  }

  /// What is inside, drawn small.
  void _inside(double x, double y) {
    final text = '${name.toLowerCase()} ';
    bool has(String words) => RegExp(words).hasMatch(text);
    _canvas
      ..save()
      ..translate(x, y);
    switch (category.toLowerCase()) {
      case 'biscuits':
        final biscuit = has('bourbon|choco|dark|oreo|hide') ? _mix(_brown, _dark, 0.2) : _tan;
        _oval(0, 0, 19, 19, _mix(biscuit, _white, 0.35));
        _oval(0, 0, 16, 16, biscuit);
        for (final (dx, dy) in const [
          (-3.5, -3.0),
          (3.5, -3.0),
          (0.0, 0.5),
          (-3.5, 4.0),
          (3.5, 4.0),
        ]) {
          _oval(dx, dy, 2, 2, _mix(biscuit, _dark, 0.35));
        }
      case 'chips and namkeen':
        if (has('bhujia|taka|kurkure|mix|phulhari|pataka')) {
          for (final (dx, dy, turn) in const [
            (-6.0, 2.0, -0.6),
            (1.0, -3.0, 0.4),
            (6.0, 3.0, -0.2),
          ]) {
            _canvas
              ..save()
              ..translate(dx, dy)
              ..rotate(turn);
            _rect(-7, -2, 14, 4, _mix(_yellow, _orange, 0.35), 2);
            _canvas.restore();
          }
        } else {
          _oval(-5, 1, 17, 12, _mix(_yellow, _orange, 0.3));
          _oval(5, -1, 17, 12, _yellow);
          _line(
            Path()
              ..moveTo(0, 0)
              ..quadraticBezierTo(5, -4, 10, 0),
            _mix(_yellow, _orange, 0.5),
            1.2,
          );
        }
      case 'noodles and breakfast' when has('noodle|yippee'):
        _oval(0, 2, 24, 14, _white);
        for (var i = -2; i <= 2; i++) {
          _line(
            Path()
              ..moveTo(-8, i * 2.0 + 2)
              ..cubicTo(-3, i * 2.0 - 2, 3, i * 2.0 + 6, 8, i * 2.0 + 2),
            _mix(_yellow, _orange, 0.3),
            1.4,
          );
        }
      case 'noodles and breakfast' || 'atta and flour' || 'dal and pulses' || 'health drinks':
        _wheat(0, 0);
      case 'tea and coffee':
        _path(
          Path()
            ..moveTo(-8, -4)
            ..lineTo(8, -4)
            ..quadraticBezierTo(8, 7, 0, 7)
            ..quadraticBezierTo(-8, 7, -8, -4),
          _white,
        );
        _line(Path()..addArc(const Rect.fromLTWH(5, -3, 7, 7), -1.4, 2.8), _white, 1.6);
        _oval(0, -4, 16, 4, _brown);
      case 'salt and masala':
        if (has('salt')) {
          for (final (dx, dy) in const [
            (-6.0, 3.0),
            (0.0, 3.0),
            (6.0, 3.0),
            (-3.0, -2.0),
            (3.0, -2.0),
            (0.0, -7.0),
          ]) {
            _rect(dx - 2, dy - 2, 4, 4, _white, 0.8);
          }
        } else {
          _path(
            Path()
              ..moveTo(-12, 7)
              ..quadraticBezierTo(0, -16, 12, 7)
              ..close(),
            has('chilli') ? _red : _mix(_orange, _brown, 0.35),
          );
          _oval(0, 7, 24, 5, has('chilli') ? _red : _mix(_orange, _brown, 0.35));
        }
      case 'personal care' || 'home care':
        _oval(-5, 2, 9, 9, _mix(_white, _sky, 0.3));
        _oval(4, -2, 12, 12, _mix(_white, _sky, 0.15));
        _oval(6, 6, 5, 5, _mix(_white, _sky, 0.3));
      case 'dairy' || 'oil and ghee':
        _drop(0, 0, category == 'Dairy' ? (_pack == _white ? _sky : _white) : _orange);
      case 'chocolate and sweets':
        for (final (dx, colour) in const [(-8.0, _red), (0.0, _yellow), (8.0, _leaf)]) {
          _oval(dx, dx == 0 ? 3 : -1, 7, 7, colour);
        }
      default:
        _oval(0, 0, 14, 14, _label);
    }
    _canvas.restore();
  }

  void _wheat(double x, double y) {
    final colour = _pack.computeLuminance() > 0.35 ? _brown : const Color(0xFFF1D37A);
    _line(
      Path()
        ..moveTo(x, y + 9)
        ..lineTo(x, y - 7),
      colour,
      1.4,
    );
    for (var i = 0; i < 3; i++) {
      for (final side in const [-1, 1]) {
        _canvas
          ..save()
          ..translate(x + side * 3.4, y - 5 + i * 5)
          ..rotate(side * 0.6);
        _oval(0, 0, 3.8, 7, colour);
        _canvas.restore();
      }
    }
    _oval(x, y - 9, 3.6, 6, colour);
  }

  void _drop(double x, double y, Color colour) => _path(
    Path()
      ..moveTo(x, y - 9)
      ..cubicTo(x + 3, y - 4, x + 7, y - 1, x + 7, y + 3)
      ..arcToPoint(Offset(x - 7, y + 3), radius: const Radius.circular(7))
      ..cubicTo(x - 7, y - 1, x - 3, y - 4, x, y - 9),
    colour,
  );

  // Packs

  void _pouch() {
    _path(
      Path()
        ..moveTo(24, 16)
        ..lineTo(76, 16)
        ..quadraticBezierTo(80, 50, 77, 88)
        ..lineTo(23, 88)
        ..quadraticBezierTo(20, 50, 24, 16),
      _pack,
    );
    _rect(24, 12, 52, 7, _shade, 1.5);
    _rect(23, 84, 54, 6, _shade, 1.5);
    _band(22.5, 28, 55, 18);
    _inside(50, 65);
  }

  void _roll() {
    _path(
      Path()
        ..moveTo(6, 32)
        ..lineTo(14, 35)
        ..lineTo(14, 67)
        ..lineTo(6, 70)
        ..close()
        ..moveTo(94, 32)
        ..lineTo(86, 35)
        ..lineTo(86, 67)
        ..lineTo(94, 70)
        ..close(),
      _shade,
    );
    _rect(12, 30, 76, 42, _pack, 5);
    _rect(12, 64, 76, 8, _shade, 4);
    _band(18, 39, 40, 18, 4);
    _inside(73, 48);
  }

  void _box() {
    _path(
      Path()
        ..moveTo(72, 18)
        ..lineTo(82, 12)
        ..lineTo(82, 80)
        ..lineTo(72, 88)
        ..close(),
      _shade,
    );
    _path(
      Path()
        ..moveTo(22, 18)
        ..lineTo(32, 12)
        ..lineTo(82, 12)
        ..lineTo(72, 18)
        ..close(),
      _mix(_pack, _white, 0.3),
    );
    _rect(22, 18, 50, 70, _pack);
    _band(22, 28, 50, 18);
    _inside(47, 66);
  }

  void _carton() {
    _line(
      Path()
        ..moveTo(58, 20)
        ..lineTo(62, 5)
        ..lineTo(70, 4),
      _white,
      2.6,
    );
    _path(
      Path()
        ..moveTo(66, 22)
        ..lineTo(75, 17)
        ..lineTo(75, 86)
        ..lineTo(66, 92)
        ..close(),
      _shade,
    );
    _path(
      Path()
        ..moveTo(28, 22)
        ..lineTo(37, 17)
        ..lineTo(75, 17)
        ..lineTo(66, 22)
        ..close(),
      _mix(_pack, _white, 0.3),
    );
    _rect(28, 22, 38, 70, _pack);
    _band(28, 36, 38, 17);
    _drop(47, 72, _label);
  }

  void _bottle() {
    _rect(41, 8, 18, 12, _label == _white ? _shade : _label, 2);
    _path(
      Path()
        ..moveTo(42, 20)
        ..lineTo(58, 20)
        ..cubicTo(58, 30, 72, 30, 72, 42)
        ..lineTo(72, 86)
        ..quadraticBezierTo(72, 92, 66, 92)
        ..lineTo(34, 92)
        ..quadraticBezierTo(28, 92, 28, 86)
        ..lineTo(28, 42)
        ..cubicTo(28, 30, 42, 30, 42, 20),
      _pack,
    );
    _band(28, 48, 44, 26);
  }

  void _drink() {
    final isClear = category.toLowerCase() == 'water and soda' && _pack == _sky;
    final drink = switch (name.toLowerCase()) {
      final text when RegExp('coca|thums|pepsi').hasMatch(text) => const Color(0xFF3A211A),
      _ when isClear => _mix(_sky, _white, 0.55),
      _ => _mix(_pack, _white, 0.25),
    };
    _rect(43, 5, 14, 8, _pack, 2);
    _path(
      Path()
        ..moveTo(44, 13)
        ..lineTo(56, 13)
        ..cubicTo(56, 26, 68, 26, 68, 40)
        ..quadraticBezierTo(64, 62, 68, 72)
        ..lineTo(67, 90)
        ..quadraticBezierTo(66, 94, 62, 94)
        ..lineTo(38, 94)
        ..quadraticBezierTo(34, 94, 33, 90)
        ..lineTo(32, 72)
        ..quadraticBezierTo(36, 62, 32, 40)
        ..cubicTo(32, 26, 44, 26, 44, 13),
      drink,
    );
    _rect(32, 40, 36, 24, _pack);
    _rect(32, 61, 36, 3, _label);
    _word(50, 50.5, 32, _pack);
    _line(
      Path()
        ..moveTo(39, 70)
        ..lineTo(39, 85),
      _white.withValues(alpha: 0.4),
      2.4,
    );
  }

  void _pump() {
    _line(
      Path()
        ..moveTo(50, 26)
        ..lineTo(50, 12)
        ..lineTo(32, 12)
        ..lineTo(31, 16),
      _label,
      5,
    );
    _rect(41, 23, 18, 9, _label, 2);
    _rect(27, 32, 46, 60, _pack, 12);
    _band(27, 48, 46, 22);
  }

  void _jug() {
    _rect(30, 8, 17, 9, _label, 2);
    _path(
      Path()
        ..fillType = PathFillType.evenOdd
        ..moveTo(31, 17)
        ..lineTo(46, 17)
        ..lineTo(48, 22)
        ..lineTo(70, 22)
        ..quadraticBezierTo(80, 22, 80, 34)
        ..lineTo(80, 86)
        ..quadraticBezierTo(80, 92, 74, 92)
        ..lineTo(26, 92)
        ..quadraticBezierTo(20, 92, 20, 86)
        ..lineTo(20, 40)
        ..quadraticBezierTo(20, 28, 31, 17)
        ..addRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(52, 30, 20, 13), const Radius.circular(6)),
        ),
      _pack,
    );
    _band(20, 54, 60, 24);
  }

  void _jar() {
    _rect(28, 12, 44, 14, _label == _white ? _shade : _label, 4);
    _rect(33, 24, 34, 8, _shade);
    _rect(22, 29, 56, 63, _pack, 11);
    _rect(22, 44, 56, 28, _cream);
    _word(50, 58, 50, _cream, max: 12);
  }

  void _can() {
    const metal = Color(0xFFD5D9DC);
    _rect(33, 8, 34, 84, metal, 6);
    _rect(29, 15, 42, 70, _pack, 4);
    _rect(29, 15, 8, 70, _mix(_pack, _white, 0.25), 4);
    _band(29, 38, 42, 22);
  }

  void _cup() {
    _path(
      Path()
        ..moveTo(22, 26)
        ..lineTo(78, 26)
        ..lineTo(70, 86)
        ..quadraticBezierTo(69, 90, 65, 90)
        ..lineTo(35, 90)
        ..quadraticBezierTo(31, 90, 30, 86)
        ..close(),
      _pack,
    );
    _rect(18, 18, 64, 10, _label, 4);
    _path(
      Path()
        ..moveTo(25, 42)
        ..lineTo(75, 42)
        ..lineTo(72, 66)
        ..lineTo(28, 66)
        ..close(),
      _label,
    );
    _word(50, 54, 40, _label);
  }

  void _tube() {
    _rect(38, 80, 24, 13, _label == _white ? _shade : _label, 3);
    _path(
      Path()
        ..moveTo(24, 10)
        ..lineTo(76, 10)
        ..cubicTo(76, 45, 66, 60, 64, 80)
        ..lineTo(36, 80)
        ..cubicTo(34, 60, 24, 45, 24, 10),
      _pack,
    );
    _rect(23, 7, 54, 7, _mix(_pack, _dark, 0.12), 1.5);
    _path(
      Path()
        ..moveTo(25, 26)
        ..lineTo(75, 26)
        ..cubicTo(74, 36, 71, 44, 70, 48)
        ..lineTo(30, 48)
        ..cubicTo(29, 44, 26, 36, 25, 26),
      _label,
    );
    _word(50, 37, 40, _label);
  }

  void _book() {
    _rect(25, 13, 54, 76, _mix(_white, _dark, 0.12), 3);
    _rect(22, 10, 54, 76, _pack, 3);
    _rect(22, 10, 9, 76, _shade, 3);
    _rect(37, 24, 33, 24, _white, 2);
    _word(53.5, 32, 29, _white, max: 8);
    for (final y in const [39.0, 43.5]) {
      _rect(41, y, 25, 1.2, _mix(_white, _dark, 0.3));
    }
  }

  void _battery() {
    for (final x in const [24.0, 54.0]) {
      _rect(x + 7, 10, 8, 8, const Color(0xFFC9CDD1), 1.5);
      _rect(x, 16, 22, 74, _red, 3);
      _rect(x, 16, 22, 18, _dark, 3);
      _rect(x + 9.5, 21, 3, 9, _white);
      _rect(x + 6.5, 24, 9, 3, _white);
    }
    _canvas
      ..save()
      ..translate(35, 62)
      ..rotate(-pi / 2);
    _word(0, 0, 44, _red);
    _canvas.restore();
  }

  // Loose food

  void _bowl() {
    final text = name.toLowerCase();
    final grain = switch (text) {
      _ when text.contains('rice') => const Color(0xFFF7F2E4),
      _ when text.contains('jowar') => _cream,
      _ when text.contains('bajra') => const Color(0xFFA9A588),
      _ when text.contains('ragi') => const Color(0xFF8E3F2E),
      _ when text.contains('masoor') => const Color(0xFFF0824F),
      _ when text.contains('rajma') => const Color(0xFF8C2F2A),
      _ when text.contains('urad') => const Color(0xFFF3EAD0),
      _ when text.contains('kabuli') => const Color(0xFFE6C48F),
      _ => const Color(0xFFF0BE3C),
    };
    final isLarge = RegExp('rajma|kabuli').hasMatch(text);
    final isLong = text.contains('rice');
    final edge = grain.computeLuminance() < 0.15
        ? _mix(grain, _dark, 0.5)
        : _mix(grain, _brown, 0.28);
    final heap = Path()
      ..moveTo(17, 54)
      ..cubicTo(30, 20, 70, 20, 83, 54)
      ..close();
    _path(heap, _mix(grain, _brown, 0.12));
    _canvas
      ..save()
      ..clipPath(heap);
    // The same name always gets the same pile.
    final random = Random(name.length * 31 + (name.isEmpty ? 0 : name.codeUnitAt(0)));
    final step = isLarge ? 8.5 : 6.0;
    for (var y = 26.0; y < 58; y += step * 0.75) {
      for (var x = 16.0; x < 86; x += step) {
        _canvas
          ..save()
          ..translate(x + random.nextDouble() * 3, y + random.nextDouble() * 2)
          ..rotate(random.nextDouble() * pi);
        final (w, h) = isLarge
            ? (9.0, 6.8)
            : isLong
            ? (text.contains('basmati') ? 8.5 : 6.5, 2.4)
            : (4.8, 4.4);
        _oval(0.4, 0.6, w, h, edge);
        _oval(0, 0, w * 0.92, h * 0.88, grain);
        _canvas.restore();
      }
    }
    _canvas.restore();
    const bowl = _teal;
    _path(
      Path()
        ..moveTo(12, 54)
        ..lineTo(88, 54)
        ..cubicTo(86, 78, 70, 88, 50, 88)
        ..cubicTo(30, 88, 14, 78, 12, 54),
      bowl,
    );
    _rect(10, 51, 80, 7, _mix(bowl, _white, 0.25), 3.5);
    _rect(38, 86, 24, 5, _mix(bowl, _dark, 0.2), 2);
  }

  void _loose() {
    final text = name.toLowerCase();
    final draw = <String, VoidCallback>{
      'onion': _onion,
      'potato': _potato,
      'tomato': _tomato,
      'ginger': _ginger,
      'garlic': _garlic,
      'chilli': _chilli,
      'coriander': () => _bunch(_green, isWide: false),
      'spinach': () => _bunch(_mix(_green, _dark, 0.12), isWide: true),
      'carrot': _carrot,
      'cauliflower': _cauliflower,
      'finger': _okra,
      'lemon': _lemon,
      'banana': _banana,
      'apple': _apple,
      'pomegranate': _pomegranate,
      'papaya': _papaya,
      'coconut': _coconut,
      'egg': _eggs,
      'pav': _pav,
      'bread': _bread,
      'jaggery': _jaggery,
      'sugar': _sugar,
    };
    for (final MapEntry(key: word, value: picture) in draw.entries) {
      if (text.contains(word)) return picture();
    }
    _basket();
  }

  /// A leaf that points up from where it grows.
  void _leafAt(double x, double y, double turn, double length, double width, Color colour) {
    _canvas
      ..save()
      ..translate(x, y)
      ..rotate(turn);
    _path(
      Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(width, -length * 0.5, 0, -length)
        ..quadraticBezierTo(-width, -length * 0.5, 0, 0),
      colour,
    );
    _line(
      Path()
        ..moveTo(0, 0)
        ..lineTo(0, -length * 0.75),
      _mix(colour, _white, 0.25),
      1,
    );
    _canvas.restore();
  }

  void _onion() {
    const skin = Color(0xFFB5446E);
    _path(
      Path()
        ..moveTo(50, 10)
        ..cubicTo(50, 30, 88, 32, 88, 60)
        ..cubicTo(88, 80, 68, 88, 50, 88)
        ..cubicTo(32, 88, 12, 80, 12, 60)
        ..cubicTo(12, 32, 50, 30, 50, 10),
      skin,
    );
    for (final dx in const [-26.0, -9.0, 9.0, 26.0]) {
      _line(
        Path()
          ..moveTo(50, 26)
          ..quadraticBezierTo(50 + dx * 1.6, 58, 50 + dx * 0.35, 86),
        _mix(skin, _white, 0.3),
        1.8,
      );
    }
    _line(
      Path()
        ..moveTo(44, 88)
        ..lineTo(41, 93)
        ..moveTo(50, 88)
        ..lineTo(50, 94)
        ..moveTo(56, 88)
        ..lineTo(59, 93),
      _tan,
      1.8,
    );
  }

  void _potato() {
    const skin = Color(0xFFC99A5B);
    _path(
      Path()
        ..moveTo(18, 54)
        ..cubicTo(16, 28, 44, 18, 62, 26)
        ..cubicTo(84, 32, 92, 56, 78, 72)
        ..cubicTo(64, 86, 20, 86, 18, 54),
      skin,
    );
    for (final (x, y) in const [
      (36.0, 44.0),
      (58.0, 38.0),
      (48.0, 62.0),
      (70.0, 56.0),
      (32.0, 62.0),
    ]) {
      _oval(x, y, 5, 3, _mix(skin, _brown, 0.5));
    }
  }

  void _tomato() {
    _oval(50, 56, 74, 64, _red);
    _oval(34, 44, 12, 8, _mix(_red, _white, 0.4));
    for (var i = 0; i < 5; i++) {
      _leafAt(50, 28, -pi / 2 - 0.35 + i * (pi + 0.7) / 4, 20, 7, _green);
    }
    _line(
      Path()
        ..moveTo(50, 28)
        ..lineTo(52, 15),
      _green,
      4,
    );
  }

  void _ginger() {
    const skin = Color(0xFFD9B27C);
    for (final (x, y, w, h, turn) in const [
      (48.0, 58.0, 68.0, 27.0, -0.2),
      (31.0, 40.0, 22.0, 36.0, -0.3),
      (62.0, 36.0, 21.0, 36.0, 0.35),
      (73.0, 65.0, 22.0, 32.0, -0.6),
    ]) {
      _canvas
        ..save()
        ..translate(x, y)
        ..rotate(turn);
      _oval(0, 0, w, h, skin);
      _canvas.restore();
    }
    final lines = Path();
    for (final (x, y) in const [
      (34.0, 58.0),
      (46.0, 55.0),
      (58.0, 52.0),
      (27.0, 36.0),
      (61.0, 32.0),
    ]) {
      lines
        ..moveTo(x - 4, y - 4)
        ..quadraticBezierTo(x + 2, y, x, y + 7);
    }
    _line(lines, _mix(skin, _brown, 0.4), 1.6);
  }

  void _garlic() {
    const skin = Color(0xFFF3EADF);
    final edge = _mix(skin, _purple, 0.28);
    _path(
      Path()
        ..moveTo(45, 10)
        ..lineTo(55, 10)
        ..cubicTo(54, 34, 86, 38, 84, 64)
        ..cubicTo(82, 84, 64, 88, 50, 88)
        ..cubicTo(36, 88, 18, 84, 16, 64)
        ..cubicTo(14, 38, 46, 34, 45, 10),
      skin,
    );
    _line(
      Path()
        ..moveTo(49, 30)
        ..cubicTo(26, 46, 28, 74, 44, 87)
        ..moveTo(51, 30)
        ..cubicTo(74, 46, 72, 74, 56, 87),
      edge,
      2,
    );
    _line(
      Path()
        ..moveTo(42, 89)
        ..lineTo(58, 89),
      _tan,
      3.5,
    );
  }

  void _chilli() {
    for (final (dx, dy, colour) in [(8.0, -8.0, _mix(_green, _dark, 0.15)), (-6.0, 6.0, _leaf)]) {
      _path(
        Path()
          ..moveTo(68 + dx, 26 + dy)
          ..cubicTo(74 + dx, 50 + dy, 52 + dx, 76 + dy, 18 + dx, 80 + dy)
          ..cubicTo(40 + dx, 66 + dy, 48 + dx, 46 + dy, 54 + dx, 28 + dy)
          ..close(),
        colour,
      );
      _oval(61 + dx, 27 + dy, 17, 8, _mix(_green, _dark, 0.35));
      _line(
        Path()
          ..moveTo(61 + dx, 25 + dy)
          ..quadraticBezierTo(62 + dx, 17 + dy, 69 + dx, 15 + dy),
        _mix(_green, _dark, 0.35),
        3,
      );
    }
  }

  void _bunch(Color colour, {required bool isWide}) {
    final stem = _mix(colour, _white, 0.35);
    for (var i = -3; i <= 3; i++) {
      final x = 50 + i * 11.0;
      final y = 36.0 + i.abs() * 4;
      _line(
        Path()
          ..moveTo(50 + i * 2.5, 92)
          ..quadraticBezierTo(50 + i * 3.0, 64, x, y),
        stem,
        2.6,
      );
    }
    for (var i = -3; i <= 3; i++) {
      final x = 50 + i * 11.0;
      final y = 40.0 + i.abs() * 4;
      final shade = i.isEven ? colour : _mix(colour, _leaf, 0.55);
      if (isWide) {
        _leafAt(x, y + 14, i * 0.2, 42, 17, shade);
      } else {
        for (final turn in const [-1.1, 0.0, 1.1]) {
          _leafAt(x, y, i * 0.15 + turn, 19, 10, shade);
        }
      }
    }
    _rect(39, 70, 22, 6, _red, 3);
  }

  void _carrot() {
    for (final turn in const [-0.5, 0.0, 0.5]) {
      _leafAt(64, 34, 0.75 + turn, 30, 9, turn == 0 ? _leaf : _green);
    }
    _path(
      Path()
        ..moveTo(52, 28)
        ..cubicTo(64, 24, 76, 36, 71, 48)
        ..quadraticBezierTo(50, 78, 14, 88)
        ..quadraticBezierTo(24, 52, 52, 28),
      _orange,
    );
    _line(
      Path()
        ..moveTo(48, 38)
        ..lineTo(56, 45)
        ..moveTo(60, 56)
        ..lineTo(53, 51)
        ..moveTo(36, 54)
        ..lineTo(43, 60)
        ..moveTo(30, 70)
        ..lineTo(35, 74),
      _mix(_orange, _brown, 0.4),
      2,
    );
  }

  void _cauliflower() {
    for (final turn in const [-1.1, -0.6, 0.6, 1.1]) {
      _leafAt(50, 88, turn, 58, 22, turn.abs() > 1 ? _green : _leaf);
    }
    const head = Color(0xFFF5EED9);
    for (final (x, y, r) in const [
      (30.0, 48.0, 25.0),
      (70.0, 48.0, 25.0),
      (40.0, 34.0, 25.0),
      (60.0, 34.0, 25.0),
      (50.0, 48.0, 30.0),
      (38.0, 62.0, 25.0),
      (62.0, 62.0, 25.0),
    ]) {
      _oval(x, y + 1.5, r, r, _mix(head, _tan, 0.35));
      _oval(x, y, r - 1.5, r - 2, head);
    }
    _leafAt(40, 92, -0.35, 34, 18, _green);
    _leafAt(60, 92, 0.35, 34, 18, _green);
  }

  void _okra() {
    for (final (x, turn, colour) in [
      (34.0, -0.25, _green),
      (52.0, 0.05, _leaf),
      (70.0, 0.3, _green),
    ]) {
      _canvas
        ..save()
        ..translate(x, 50)
        ..rotate(turn);
      _path(
        Path()
          ..moveTo(-8, -24)
          ..lineTo(8, -24)
          ..quadraticBezierTo(9, 12, 0, 38)
          ..quadraticBezierTo(-9, 12, -8, -24),
        colour,
      );
      _line(
        Path()
          ..moveTo(-2.5, -20)
          ..lineTo(-1, 24)
          ..moveTo(3, -20)
          ..lineTo(1, 24),
        _mix(colour, _white, 0.3),
        1.2,
      );
      _rect(-9, -29, 18, 7, _mix(_green, _dark, 0.3), 3);
      _line(
        Path()
          ..moveTo(0, -29)
          ..lineTo(0, -37),
        _mix(_green, _dark, 0.3),
        3.5,
      );
      _canvas.restore();
    }
  }

  void _lemon() {
    const peel = Color(0xFFF7D83B);
    _canvas
      ..save()
      ..translate(42, 44)
      ..rotate(-0.4);
    _oval(0, 0, 62, 46, peel);
    _oval(-31, 0, 12, 12, peel);
    _oval(31, 0, 12, 12, peel);
    _oval(-12, -11, 14, 6, _mix(peel, _white, 0.5));
    _canvas.restore();
    _oval(66, 66, 42, 42, peel);
    _oval(66, 66, 36, 36, _white);
    for (var i = 0; i < 8; i++) {
      final from = i * pi / 4 + 0.08;
      _path(
        Path()
          ..moveTo(66, 66)
          ..arcTo(const Rect.fromLTWH(50, 50, 32, 32), from, pi / 4 - 0.16, false)
          ..close(),
        _mix(peel, _white, 0.25),
      );
    }
  }

  void _banana() {
    for (final (turn, colour) in [
      (0.32, _mix(_yellow, _orange, 0.3)),
      (0.0, _yellow),
      (-0.32, _mix(_yellow, _white, 0.2)),
    ]) {
      _canvas
        ..save()
        ..translate(72, 18)
        ..rotate(turn);
      _path(
        Path()
          ..moveTo(-4, 0)
          ..cubicTo(-2, 36, -24, 56, -56, 56)
          ..cubicTo(-52, 68, -20, 72, 0, 54)
          ..cubicTo(14, 40, 10, 14, 4, 0)
          ..close(),
        colour,
      );
      _oval(-55, 60, 5, 8, _brown);
      _canvas.restore();
    }
    _rect(66, 9, 12, 14, _brown, 3);
  }

  void _apple() {
    _path(
      Path()
        ..moveTo(50, 32)
        ..cubicTo(66, 20, 88, 28, 86, 54)
        ..cubicTo(84, 76, 68, 92, 56, 89)
        ..quadraticBezierTo(50, 86, 44, 89)
        ..cubicTo(32, 92, 16, 76, 14, 54)
        ..cubicTo(12, 28, 34, 20, 50, 32),
      _red,
    );
    _oval(29, 46, 9, 16, _mix(_red, _white, 0.4));
    _line(
      Path()
        ..moveTo(50, 34)
        ..quadraticBezierTo(49, 20, 55, 11),
      _brown,
      4,
    );
    _leafAt(53, 24, 1.1, 24, 9, _leaf);
  }

  void _pomegranate() {
    const skin = Color(0xFFC4344A);
    _path(
      Path()
        ..moveTo(40, 28)
        ..lineTo(36, 10)
        ..lineTo(45, 17)
        ..lineTo(50, 8)
        ..lineTo(55, 17)
        ..lineTo(64, 10)
        ..lineTo(60, 28)
        ..close(),
      skin,
    );
    _oval(50, 57, 70, 66, skin);
    _oval(55, 60, 44, 42, _cream);
    for (final (x, y) in const [
      (45.0, 50.0),
      (55.0, 47.0),
      (65.0, 51.0),
      (41.0, 60.0),
      (51.0, 58.0),
      (61.0, 60.0),
      (69.0, 61.0),
      (46.0, 70.0),
      (56.0, 69.0),
      (65.0, 70.0),
    ]) {
      _oval(x, y, 8, 9, const Color(0xFFA81836));
      _oval(x - 1.4, y - 2, 2, 2.4, _pink);
    }
  }

  void _papaya() {
    Path half(double grow) => Path()
      ..moveTo(50, 8 + grow)
      ..cubicTo(62 - grow, 24, 78 - grow, 46, 78 - grow, 64)
      ..cubicTo(78 - grow, 82 - grow, 66, 93 - grow, 50, 93 - grow)
      ..cubicTo(34, 93 - grow, 22 + grow, 82 - grow, 22 + grow, 64)
      ..cubicTo(22 + grow, 46, 38 + grow, 24, 50, 8 + grow);
    _path(half(0), _mix(_leaf, _yellow, 0.35));
    _path(half(4), const Color(0xFFF58A3C));
    _oval(50, 65, 24, 38, _mix(_orange, _yellow, 0.45));
    for (final (x, y) in const [
      (50.0, 52.0),
      (45.0, 58.0),
      (55.0, 59.0),
      (50.0, 64.0),
      (44.0, 68.0),
      (56.0, 69.0),
      (50.0, 74.0),
    ]) {
      _oval(x, y, 5, 6, _dark);
    }
  }

  void _coconut() {
    _oval(40, 44, 60, 60, _brown);
    final hairs = Path();
    for (final (x, y) in const [
      (24.0, 30.0),
      (38.0, 22.0),
      (20.0, 48.0),
      (34.0, 40.0),
      (50.0, 28.0),
    ]) {
      hairs
        ..moveTo(x, y)
        ..lineTo(x - 3, y + 7);
    }
    _line(hairs, _tan, 1.6);
    _oval(64, 64, 58, 56, _mix(_brown, _dark, 0.2));
    _oval(64, 64, 51, 49, _white);
    _oval(64, 66, 34, 31, _mix(_white, _sky, 0.22));
  }

  void _eggs() {
    final isDozen = name.contains('12');
    void egg(double x, double y, double s, Color colour) {
      _path(
        Path()
          ..moveTo(x, y - 17 * s)
          ..cubicTo(x + 9 * s, y - 17 * s, x + 13 * s, y - 2 * s, x + 13 * s, y + 4 * s)
          ..cubicTo(x + 13 * s, y + 18 * s, x - 13 * s, y + 18 * s, x - 13 * s, y + 4 * s)
          ..cubicTo(x - 13 * s, y - 2 * s, x - 9 * s, y - 17 * s, x, y - 17 * s),
        colour,
      );
    }

    final shell = _mix(_cream, _white, 0.55);
    if (isDozen) {
      for (final x in const [25.0, 41.0, 58.0, 75.0]) {
        egg(x, 38, 0.72, _mix(shell, _tan, 0.3));
      }
    }
    for (final x in const [27.0, 50.0, 73.0]) {
      egg(x, 52, 0.95, shell);
    }
    const tray = Color(0xFFA9A096);
    _rect(8, 57, 84, 26, tray, 6);
    for (final x in const [27.0, 50.0, 73.0]) {
      _oval(x, 70, 15, 13, _mix(tray, _dark, 0.15));
    }
  }

  void _pav() {
    const crust = Color(0xFFC97B36);
    for (final (x, y) in const [(35.0, 40.0), (65.0, 40.0), (35.0, 64.0), (65.0, 64.0)]) {
      _rect(x - 18, y - 16, 36, 35, _mix(crust, _cream, 0.6), 9);
      _rect(x - 18, y - 16, 36, 28, crust, 12);
      _oval(x - 4, y - 8, 17, 6, _mix(crust, _white, 0.35));
    }
  }

  void _bread() {
    const crust = Color(0xFFB87333);
    void slice(double x, Color edge, Color inside) {
      for (final (grow, colour) in [(0.0, edge), (4.0, inside)]) {
        _path(
          Path()
            ..moveTo(x + 6 + grow, 86 - grow)
            ..lineTo(x + 6 + grow, 48)
            ..cubicTo(x - 6 + grow, 42, x + grow, 18 + grow, x + 18, 18 + grow)
            ..lineTo(x + 38, 18 + grow)
            ..cubicTo(x + 56 - grow, 18 + grow, x + 62 - grow, 42, x + 50 - grow, 48)
            ..lineTo(x + 50 - grow, 86 - grow)
            ..close(),
          colour,
        );
      }
    }

    slice(34, _mix(crust, _dark, 0.2), _tan);
    slice(24, _mix(crust, _dark, 0.1), _tan);
    slice(10, crust, _cream);
  }

  void _jaggery() {
    const block = Color(0xFFB9702B);
    _path(
      Path()
        ..moveTo(18, 40)
        ..lineTo(34, 24)
        ..lineTo(84, 24)
        ..lineTo(70, 40)
        ..close(),
      _mix(block, _white, 0.3),
    );
    _path(
      Path()
        ..moveTo(70, 40)
        ..lineTo(84, 24)
        ..lineTo(84, 60)
        ..lineTo(70, 78)
        ..close(),
      _mix(block, _dark, 0.25),
    );
    _rect(18, 40, 52, 38, block);
    _line(
      Path()
        ..moveTo(28, 52)
        ..lineTo(38, 50)
        ..moveTo(46, 64)
        ..lineTo(58, 62)
        ..moveTo(28, 68)
        ..lineTo(34, 67),
      _mix(block, _dark, 0.25),
      2,
    );
    _path(
      Path()
        ..moveTo(66, 84)
        ..lineTo(72, 72)
        ..lineTo(86, 74)
        ..lineTo(90, 86)
        ..close(),
      _mix(block, _white, 0.12),
    );
  }

  void _sugar() {
    void cube(double x, double y) {
      _path(
        Path()
          ..moveTo(x, y)
          ..lineTo(x + 8, y - 8)
          ..lineTo(x + 36, y - 8)
          ..lineTo(x + 28, y)
          ..close(),
        _white,
      );
      _path(
        Path()
          ..moveTo(x + 28, y)
          ..lineTo(x + 36, y - 8)
          ..lineTo(x + 36, y + 18)
          ..lineTo(x + 28, y + 28)
          ..close(),
        const Color(0xFFC4D3DC),
      );
      _rect(x, y, 28, 28, const Color(0xFFE3ECF1));
      for (final (dx, dy) in const [
        (7.0, 8.0),
        (18.0, 6.0),
        (12.0, 16.0),
        (21.0, 20.0),
        (6.0, 22.0),
      ]) {
        _rect(x + dx, y + dy, 2, 2, _white);
      }
    }

    cube(32, 28);
    cube(12, 58);
    cube(50, 58);
  }

  /// For fruit, vegetables and other loose food without a drawing of its own.
  void _basket() {
    _oval(34, 42, 28, 28, _red);
    _oval(64, 42, 28, 28, _orange);
    _oval(50, 34, 28, 28, _leaf);
    _path(
      Path()
        ..moveTo(12, 48)
        ..lineTo(88, 48)
        ..lineTo(78, 86)
        ..lineTo(22, 86)
        ..close(),
      _tan,
    );
    _rect(9, 45, 82, 9, _mix(_tan, _brown, 0.4), 4);
    for (final x in const [30.0, 43.0, 57.0, 70.0]) {
      _line(
        Path()
          ..moveTo(x, 58)
          ..lineTo(50 + (x - 50) * 0.85, 82),
        _mix(_tan, _brown, 0.4),
        2,
      );
    }
  }
}
