// Generates first drafts of the cute things path lessons (SPEC Faz 7) from
// simple geometric parts (tool/src/draft_kit.dart). The drafts are meant to
// be opened and refined in Studio; once a lesson has been edited there, do
// not regenerate it.
//
// Existing lesson folders are left alone unless `--force` is given.
//
// Run from the repo root with Flutter's Dart:
//   dart run packages/lesson_core/tool/gen_cute_path.dart [--force]
import 'dart:math' as math;

import 'package:lesson_core/lesson_core.dart';

import 'src/draft_kit.dart';

Pt on(double cx, double cy, double rx, double ry, double deg) =>
    Pt(cx + rx * math.cos(rad(deg)), cy + ry * math.sin(rad(deg)));

List<Pt> rect(double x0, double y0, double x1, double y1) => pts([
  [x0, y0],
  [x1, y0],
  [x1, y1],
  [x0, y1],
  [x0, y0],
]);

Stroke ground(double y, {double x0 = 180, double x1 = 820}) => guide(
  pts([
    [x0, y],
    [x1, y],
  ]),
);

Stroke middle({double y0 = 200, double y1 = 820}) => guide(
  pts([
    [500, y0],
    [500, y1],
  ]),
);

/// Two dot eyes and a smile: the face every cute thing gets.
List<Stroke> face(double cx, double cy, {double gap = 45, double size = 1}) => [
  line(circle(cx - gap, cy, 13 * size), width: 7),
  line(circle(cx + gap, cy, 13 * size), width: 7),
  line(arc(cx, cy + 35 * size, 38 * size, 26 * size, 20, 160), width: 6),
];

List<Stroke> both(List<Pt> left, {double width = 8}) => [
  line(left, width: width),
  line(mirrorX(left), width: width),
];

bool _inside(Pt p, List<Pt> polygon) {
  var inside = false;
  for (var i = 0, j = polygon.length - 1; i < polygon.length; j = i++) {
    final a = polygon[i];
    final b = polygon[j];
    if ((a.y > p.y) != (b.y > p.y) &&
        p.x < (b.x - a.x) * (p.y - a.y) / (b.y - a.y) + a.x) {
      inside = !inside;
    }
  }
  return inside;
}

/// The part of [points] outside every shape in [shapes] (the longest run):
/// a line that seems to come out from behind them.
List<Pt> outside(List<Pt> points, List<List<Pt>> shapes) {
  var best = <Pt>[];
  var run = <Pt>[];
  for (final p in points) {
    if (shapes.any((s) => _inside(p, s))) {
      if (run.length > best.length) best = run;
      run = [];
    } else {
      run.add(p);
    }
  }
  return run.length > best.length ? run : best;
}

/// A fluffy cloud around ([cx], [cy]) with a flat bottom.
List<Pt> cloud(double cx, double cy, double w) {
  final h = w * 0.55;
  return curve([
    [cx - w / 2, cy + h * 0.35],
    [cx - w / 2 - 8, cy],
    [cx - w * 0.3, cy - h * 0.3],
    [cx - w * 0.12, cy - h * 0.62],
    [cx + w * 0.12, cy - h * 0.58],
    [cx + w * 0.3, cy - h * 0.32],
    [cx + w / 2 + 8, cy],
    [cx + w / 2, cy + h * 0.35],
  ], closed: true);
}

final List<LessonDraft> drafts = [
  // --- 1: apple --------------------------------------------------------------
  LessonDraft(
    name: 'apple_01',
    difficulty: 1,
    titleTr: 'Elma',
    titleEn: 'Apple',
    skills: ['circle', 'curve'],
    preset: AnimPreset.wiggle,
    steps: (s) => s
      ..draw(
        'Hafifçe büyük bir daire çiz. Elma bu dairenin içine sığacak.',
        'Lightly draw a big circle. The apple will fit inside it.',
        [guide(circle(500, 545, 230))],
      )
      ..draw(
        'Tepesi hafifçe içe giren yuvarlak bir elma çiz.',
        'Draw a round apple with a little dip at the top.',
        [
          line(
            curve([
              [500, 365],
              [600, 322],
              [718, 380],
              [740, 540],
              [662, 720],
              [560, 762],
              [500, 735],
              [440, 762],
              [338, 720],
              [260, 540],
              [282, 380],
              [400, 322],
            ], closed: true),
          ),
        ],
      )
      ..draw('Tepesine kısa bir sap çiz.', 'Draw a short stem on top.', [
        line(
          curve([
            [500, 362],
            [505, 300],
            [525, 250],
          ]),
          width: 10,
        ),
      ])
      ..draw('Sapın yanına bir yaprak ekle.', 'Add a leaf next to the stem.', [
        line(
          curve([
            [512, 302],
            [580, 252],
            [652, 262],
            [600, 312],
          ], closed: true),
        ),
      ])
      ..draw(
        'Elmaya gülen bir yüz çiz.',
        'Draw a smiling face on the apple.',
        face(500, 525),
      )
      ..erase()
      ..draw(
        'Bir kenarına küçük, eğri bir parıltı çizgisi çiz.',
        'Draw a small curved shine line near one edge.',
        [line(arc(372, 470, 48, 64, 195, 255), width: 6)],
      )
      ..free(
        'Şimdi sıra sende! Elmana renk ver ya da bir solucan arkadaş çiz.',
        'Your turn! Colour your apple or draw a little worm friend.',
      ),
  ),

  // --- 2: balloon ------------------------------------------------------------
  LessonDraft(
    name: 'balloon_01',
    difficulty: 1,
    titleTr: 'Balon',
    titleEn: 'Balloon',
    skills: ['oval', 'triangle', 'wavy_line'],
    preset: AnimPreset.wiggle,
    scene: 'sky',
    regions: [
      region(
        'string',
        [
          [430, 640],
          [570, 640],
          [570, 850],
          [430, 850],
        ],
        RegionMotion.swing,
        [500, 640],
      ),
    ],
    steps: (s) => s
      ..draw(
        'Kâğıdın ortasından aşağı hafifçe bir çizgi çiz.',
        'Lightly draw a line down the middle of the paper.',
        [middle(y0: 190, y1: 840)],
      )
      ..draw(
        'Çizginin üstüne yumurta gibi bir balon çiz.',
        'Draw a balloon like an egg on the line.',
        [
          line(
            curve([
              [500, 200],
              [640, 258],
              [682, 420],
              [602, 560],
              [500, 610],
              [398, 560],
              [318, 420],
              [360, 258],
            ], closed: true),
          ),
        ],
      )
      ..draw(
        'Altına küçük bir üçgen düğüm çiz.',
        'Draw a little triangle knot at the bottom.',
        [
          line(
            pts([
              [478, 642],
              [500, 610],
              [522, 642],
              [478, 642],
            ]),
            width: 7,
          ),
        ],
      )
      ..draw(
        'Düğümden aşağı kıvrık bir ip çiz.',
        'Draw a wiggly string down from the knot.',
        [
          line(
            curve([
              [500, 642],
              [530, 700],
              [470, 762],
              [510, 832],
            ]),
            width: 6,
          ),
        ],
      )
      ..draw(
        'Balona gülen bir yüz çiz.',
        'Draw a smiling face on the balloon.',
        face(500, 410),
      )
      ..draw(
        'Bir kenarına eğri bir parıltı çizgisi çiz.',
        'Draw a curved shine line near one edge.',
        [line(arc(432, 340, 52, 72, 190, 250), width: 6)],
      )
      ..erase()
      ..free(
        'Şimdi sıra sende! Balonuna desenler çiz ya da yanına bir balon daha ekle.',
        'Your turn! Draw patterns on your balloon or add another one.',
      ),
  ),

  // --- 3: sun ------------------------------------------------------------------
  LessonDraft(
    name: 'sun_01',
    difficulty: 1,
    titleTr: 'Güneş',
    titleEn: 'Sun',
    skills: ['circle', 'line'],
    preset: AnimPreset.spin,
    scene: 'sky',
    steps: (s) {
      List<Stroke> rays(double from) => [
        for (var a = from; a < from + 360; a += 90)
          line([on(500, 500, 150, 150, a), on(500, 500, 265, 265, a)]),
      ];
      s
        ..draw(
          'Hafifçe büyük bir daire çiz: ışınlar buraya kadar uzanacak.',
          'Lightly draw a big circle: the rays will reach out to it.',
          [guide(circle(500, 500, 265))],
        )
        ..draw(
          'Ortaya yuvarlak bir güneş çiz.',
          'Draw a round sun in the middle.',
          [line(circle(500, 500, 150))],
        )
        ..draw(
          'Yukarı, aşağı, sağa ve sola dört ışın çiz.',
          'Draw four rays: up, down, left and right.',
          rays(0),
        )
        ..draw(
          'Aralarına dört ışın daha çiz.',
          'Draw four more rays in between.',
          rays(45),
        )
        ..draw(
          'Mutlu, kapalı gözler ve kocaman bir gülümseme çiz.',
          'Draw happy closed eyes and a big smile.',
          [
            line(arc(445, 478, 26, 18, 200, 340), width: 7),
            line(arc(555, 478, 26, 18, 200, 340), width: 7),
            line(arc(500, 525, 60, 40, 20, 160), width: 7),
            line(circle(418, 540, 20), width: 6),
            line(circle(582, 540, 20), width: 6),
          ],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Güneşine gözlük çiz ya da ışınlarını süsle.',
          'Your turn! Give your sun sunglasses or decorate its rays.',
        );
    },
  ),

  // --- 4: ice cream ------------------------------------------------------------
  LessonDraft(
    name: 'icecream_01',
    difficulty: 1,
    titleTr: 'Dondurma',
    titleEn: 'Ice Cream',
    skills: ['triangle', 'curve', 'pattern'],
    preset: AnimPreset.wiggle,
    steps: (s) => s
      ..draw(
        'Kâğıdın ortasından aşağı hafifçe bir çizgi çiz.',
        'Lightly draw a line down the middle of the paper.',
        [middle(y0: 170, y1: 830)],
      )
      ..draw(
        'Ucu aşağıda olan uzun bir üçgen çiz: külah.',
        'Draw a long triangle pointing down: the cone.',
        [
          line(
            pts([
              [370, 480],
              [500, 820],
              [630, 480],
            ]),
          ),
        ],
      )
      ..draw(
        'Külahın üstüne kabarık bir top dondurma çiz.',
        'Draw a fluffy scoop of ice cream on top of the cone.',
        [
          line(
            curve([
              [360, 480],
              [330, 400],
              [380, 320],
              [460, 282],
              [540, 282],
              [620, 320],
              [670, 400],
              [640, 480],
            ]),
          ),
        ],
      )
      ..draw(
        'Dondurmanın altını dalgalı bir çizgiyle kapat: eriyor!',
        'Close the bottom of the scoop with a wavy line: it is melting!',
        [
          line(
            curve([
              [360, 480],
              [400, 512],
              [440, 486],
              [480, 516],
              [520, 486],
              [560, 516],
              [600, 486],
              [640, 480],
            ]),
          ),
        ],
      )
      ..draw(
        'Külahın üstüne çapraz çizgiler çiz.',
        'Draw criss-cross lines on the cone.',
        [
          for (final l in [
            [
              [393, 540],
              [569, 640],
            ],
            [
              [424, 620],
              [546, 700],
            ],
            [
              [607, 540],
              [431, 640],
            ],
            [
              [577, 620],
              [454, 700],
            ],
          ])
            line(pts(l), width: 6),
        ],
      )
      ..draw(
        'Tepesine saplı bir kiraz koy.',
        'Put a cherry with a stem on top.',
        [
          line(circle(500, 252, 30, start: 90)),
          line(
            curve([
              [506, 222],
              [520, 176],
              [546, 160],
            ]),
            width: 6,
          ),
        ],
      )
      ..draw(
        'Dondurmaya gülen bir yüz çiz.',
        'Draw a smiling face on the ice cream.',
        face(500, 395, gap: 42, size: 0.9),
      )
      ..erase()
      ..free(
        'Şimdi sıra sende! Dondurmana renkli şekerler serp.',
        'Your turn! Add colourful sprinkles to your ice cream.',
      ),
  ),

  // --- 5: cupcake --------------------------------------------------------------
  LessonDraft(
    name: 'cupcake_01',
    difficulty: 2,
    titleTr: 'Kek',
    titleEn: 'Cupcake',
    skills: ['line', 'wavy_line', 'curve'],
    preset: AnimPreset.wiggle,
    steps: (s) => s
      ..draw(
        'Kâğıdın ortasına hafifçe yatay bir çizgi çiz.',
        'Lightly draw a line across the middle of the paper.',
        [ground(565, x0: 260, x1: 740)],
      )
      ..draw(
        'Çizginin altına aşağı doğru daralan bir kap çiz.',
        'Draw a cup under the line that gets narrower at the bottom.',
        [
          line(
            pts([
              [332, 565],
              [382, 800],
              [618, 800],
              [668, 565],
            ]),
          ),
        ],
      )
      ..draw(
        'Kabın üstüne dik çizgiler çiz.',
        'Draw straight lines down the cup.',
        [
          for (final x in [410.0, 470.0, 530.0, 590.0])
            line(
              pts([
                [x, 575],
                [500 + (x - 500) * 0.8, 790],
              ]),
              width: 6,
            ),
        ],
      )
      ..draw(
        'Kabın üstüne dalgalı bir çizgi çiz: kremanın kenarı.',
        'Draw a wavy line on top of the cup: the edge of the icing.',
        [line(wave(310, 690, 565, 18, 4))],
      )
      ..draw(
        'Dalgalı çizginin üstüne yuvarlak bir krema tepesi çiz.',
        'Draw a round heap of icing over the wavy line.',
        [
          line(
            curve([
              [310, 565],
              [318, 470],
              [400, 402],
              [452, 332],
              [522, 296],
              [602, 342],
              [652, 422],
              [690, 565],
            ]),
          ),
        ],
      )
      ..draw(
        'En tepeye yuvarlak bir kiraz koy.',
        'Put a round cherry on the very top.',
        [line(circle(522, 266, 30, start: 90))],
      )
      ..draw(
        'Kremaya gülen bir yüz çiz.',
        'Draw a smiling face on the icing.',
        face(500, 455, gap: 48, size: 0.9),
      )
      ..erase()
      ..free(
        'Şimdi sıra sende! Kekine renkli şekerler serp.',
        'Your turn! Add colourful sprinkles to your cupcake.',
      ),
  ),

  // --- 6: house ----------------------------------------------------------------
  LessonDraft(
    name: 'house_01',
    difficulty: 2,
    titleTr: 'Ev',
    titleEn: 'House',
    skills: ['square', 'triangle', 'line'],
    preset: AnimPreset.wiggle,
    steps: (s) => s
      ..draw(
        'Kâğıdın ortasına hafifçe yatay bir çizgi çiz.',
        'Lightly draw a line across the middle of the paper.',
        [ground(475, x0: 250, x1: 750)],
      )
      ..draw(
        'Çizginin altına büyük bir kare çiz: evin duvarları.',
        'Draw a big square under the line: the walls.',
        [
          line(
            pts([
              [322, 475],
              [322, 800],
              [678, 800],
              [678, 475],
            ]),
          ),
        ],
      )
      ..draw(
        'Duvarların üstüne üçgen bir çatı çiz.',
        'Draw a triangle roof on top of the walls.',
        [
          line(
            pts([
              [280, 480],
              [500, 250],
              [720, 480],
              [280, 480],
            ]),
          ),
        ],
      )
      ..draw(
        'Ortaya, tepesi yuvarlak bir kapı ve kapı kolu çiz.',
        'Draw a door with a round top in the middle, and a handle.',
        [
          line(
            curve([
              [450, 800],
              [450, 672],
              [500, 630],
              [550, 672],
              [550, 800],
            ]),
          ),
          line(circle(532, 730, 9), width: 6),
        ],
      )
      ..draw(
        'İki yana birer kare pencere çiz.',
        'Draw a square window on each side.',
        [line(rect(358, 540, 428, 610)), line(rect(572, 540, 642, 610))],
      )
      ..draw(
        'Pencerelerin ortasına artı şeklinde çizgiler çiz.',
        'Draw a plus sign in the middle of each window.',
        [
          for (final x in [393.0, 607.0]) ...[
            line(
              pts([
                [x, 540],
                [x, 610],
              ]),
              width: 6,
            ),
            line(
              pts([
                [x - 35, 575],
                [x + 35, 575],
              ]),
              width: 6,
            ),
          ],
        ],
      )
      ..draw(
        'Çatının sağına bir baca çiz.',
        'Draw a chimney on the right side of the roof.',
        [
          line(
            pts([
              [600, 355],
              [600, 282],
              [650, 282],
              [650, 407],
            ]),
          ),
        ],
      )
      ..erase()
      ..free(
        'Şimdi sıra sende! Evinin önüne çiçekler ya da bir yol çiz.',
        'Your turn! Draw flowers or a path in front of your house.',
      ),
  ),

  // --- 7: flower ---------------------------------------------------------------
  LessonDraft(
    name: 'flower_01',
    difficulty: 2,
    titleTr: 'Saksıda Çiçek',
    titleEn: 'Potted Flower',
    skills: ['circle', 'oval', 'pattern'],
    preset: AnimPreset.wiggle,
    regions: [
      region(
        'flower',
        [
          [300, 120],
          [700, 120],
          [700, 455],
          [300, 455],
        ],
        RegionMotion.swing,
        [500, 640],
      ),
    ],
    steps: (s) {
      List<Pt> petal(double a) => [
        on(500, 320, 60, 60, a - 28),
        on(500, 320, 130, 130, a - 20),
        on(500, 320, 172, 172, a),
        on(500, 320, 130, 130, a + 20),
        on(500, 320, 60, 60, a + 28),
      ];
      s
        ..draw(
          'Kâğıdın ortasından aşağı hafifçe bir çizgi çiz.',
          'Lightly draw a line down the middle of the paper.',
          [middle(y0: 150, y1: 810)],
        )
        ..draw(
          'Üst tarafa yuvarlak bir çiçek göbeği çiz.',
          'Draw a round flower centre near the top.',
          [line(circle(500, 320, 60))],
        )
        ..draw(
          'Göbeğin etrafına altı yaprak çiz.',
          'Draw six petals around the centre.',
          [
            for (var a = -90.0; a < 270; a += 60)
              line(
                curve([
                  for (final p in petal(a)) [p.x, p.y],
                ]),
              ),
          ],
        )
        ..draw('Aşağı doğru bir sap çiz.', 'Draw a stem going down.', [
          line(
            curve([
              [500, 380],
              [512, 500],
              [496, 640],
            ]),
            width: 9,
          ),
        ])
        ..draw(
          'Sapın iki yanına birer yaprak ekle.',
          'Add a leaf on each side of the stem.',
          [
            line(
              curve([
                [504, 520],
                [430, 470],
                [388, 500],
                [440, 542],
              ], closed: true),
            ),
            line(
              curve([
                [502, 580],
                [580, 540],
                [622, 560],
                [570, 602],
              ], closed: true),
            ),
          ],
        )
        ..draw(
          'Altına kenarlı bir saksı çiz.',
          'Draw a flower pot with a rim underneath.',
          [
            line(rect(380, 640, 620, 690)),
            line(
              pts([
                [400, 690],
                [430, 800],
                [570, 800],
                [600, 690],
              ]),
            ),
          ],
        )
        ..draw(
          'Çiçeğin göbeğine küçük bir yüz çiz.',
          'Draw a little face on the flower centre.',
          [
            line(circle(480, 310, 8), width: 6),
            line(circle(520, 310, 8), width: 6),
            line(arc(500, 332, 20, 14, 20, 160), width: 6),
          ],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Saksına desenler çiz.',
          'Your turn! Draw patterns on your flower pot.',
        );
    },
  ),

  // --- 8: mushroom -------------------------------------------------------------
  LessonDraft(
    name: 'mushroom_01',
    difficulty: 2,
    titleTr: 'Mantar',
    titleEn: 'Mushroom',
    skills: ['arc', 'circle', 'curve'],
    preset: AnimPreset.hop,
    scene: 'forest',
    steps: (s) => s
      ..draw(
        'Kâğıdın ortasına hafifçe yatay bir çizgi çiz.',
        'Lightly draw a line across the middle of the paper.',
        [ground(505, x0: 230, x1: 770)],
      )
      ..draw(
        'Çizginin üstüne büyük bir kubbe çiz: mantarın şapkası.',
        'Draw a big dome on the line: the mushroom\'s cap.',
        [
          line(
            curve([
              [260, 505],
              [280, 380],
              [380, 290],
              [500, 260],
              [620, 290],
              [720, 380],
              [740, 505],
            ]),
          ),
        ],
      )
      ..draw(
        'Şapkanın altını hafif kavisli bir çizgiyle kapat.',
        'Close the bottom of the cap with a gently curved line.',
        [
          line(
            curve([
              [260, 505],
              [380, 525],
              [500, 530],
              [620, 525],
              [740, 505],
            ]),
          ),
        ],
      )
      ..draw(
        'Şapkanın altına tombul bir sap çiz.',
        'Draw a chubby stalk under the cap.',
        [
          line(
            curve([
              [420, 522],
              [400, 650],
              [410, 760],
              [500, 782],
              [590, 760],
              [600, 650],
              [580, 522],
            ]),
          ),
        ],
      )
      ..draw('Şapkaya yuvarlak benekler çiz.', 'Draw round spots on the cap.', [
        for (final c in [
          [380, 405, 36],
          [522, 342, 30],
          [632, 425, 32],
          [470, 455, 22],
        ])
          line(
            circle(c[0].toDouble(), c[1].toDouble(), c[2].toDouble()),
            width: 7,
          ),
      ])
      ..draw(
        'Sapın üstüne gülen bir yüz çiz.',
        'Draw a smiling face on the stalk.',
        face(500, 625, gap: 38, size: 0.9),
      )
      ..erase()
      ..free(
        'Şimdi sıra sende! Mantarının yanına çimenler ve böcekler çiz.',
        'Your turn! Draw grass and little bugs around your mushroom.',
      ),
  ),

  // --- 9: rainbow --------------------------------------------------------------
  LessonDraft(
    name: 'rainbow_01',
    difficulty: 3,
    titleTr: 'Gökkuşağı',
    titleEn: 'Rainbow',
    skills: ['arc', 'curve', 'pattern'],
    preset: AnimPreset.wiggle,
    scene: 'sky',
    steps: (s) {
      final left = cloud(265, 640, 230);
      final right = cloud(735, 640, 230);
      List<Stroke> bands(List<double> radii) => [
        for (final r in radii)
          line(outside(arc(500, 660, r, r, 180, 360), [left, right])),
      ];
      s
        ..draw(
          'Kâğıdın altına hafifçe yatay bir çizgi çiz.',
          'Lightly draw a line across the bottom of the paper.',
          [ground(700, x0: 140, x1: 860)],
        )
        ..draw(
          'Çizginin solunda kabarık bir bulut çiz.',
          'Draw a fluffy cloud on the left of the line.',
          [line(left)],
        )
        ..draw(
          'Sağ tarafa da bir bulut çiz.',
          'Draw another cloud on the right.',
          [line(right)],
        )
        ..draw(
          'Bir buluttan ötekine kocaman bir yay çiz.',
          'Draw a huge arch from one cloud to the other.',
          bands([300]),
        )
        ..draw(
          'İçine biraz daha küçük iki yay çiz.',
          'Draw two slightly smaller arches inside it.',
          bands([255, 210]),
        )
        ..draw(
          'En içe son bir yay ekle.',
          'Add one last arch on the inside.',
          bands([165]),
        )
        ..draw(
          'Bulutlara gülen yüzler çiz.',
          'Draw smiling faces on the clouds.',
          [
            ...face(265, 635, gap: 32, size: 0.7),
            ...face(735, 635, gap: 32, size: 0.7),
          ],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Gökkuşağını renklendir ya da güneş ekle.',
          'Your turn! Colour the rainbow or add a sun.',
        );
    },
  ),

  // --- 10: rocket --------------------------------------------------------------
  LessonDraft(
    name: 'rocket_01',
    difficulty: 3,
    titleTr: 'Roket',
    titleEn: 'Rocket',
    skills: ['curve', 'circle', 'zigzag'],
    preset: AnimPreset.hop,
    scene: 'sky',
    steps: (s) => s
      ..draw(
        'Kâğıdın ortasından aşağı hafifçe bir çizgi çiz.',
        'Lightly draw a line down the middle of the paper.',
        [middle(y0: 180, y1: 850)],
      )
      ..draw(
        'Ucu sivri, uzun bir roket gövdesi çiz.',
        'Draw a tall rocket body with a pointy tip.',
        [
          line(
            curve([
              [420, 702],
              [410, 452],
              [440, 322],
              [500, 200],
              [560, 322],
              [590, 452],
              [580, 702],
            ]),
          ),
          line(
            pts([
              [420, 702],
              [580, 702],
            ]),
          ),
        ],
      )
      ..draw(
        'Ortasına yuvarlak bir pencere çiz.',
        'Draw a round window in the middle.',
        [line(circle(500, 420, 50)), line(circle(500, 420, 30), width: 6)],
      )
      ..draw(
        'İki yanına birer kanat çiz.',
        'Draw a fin on each side.',
        both(
          pts([
            [414, 560],
            [330, 660],
            [340, 742],
            [418, 690],
          ]),
        ),
      )
      ..draw(
        'Gövdenin üstüne yatay bir şerit çiz.',
        'Draw a stripe across the body.',
        [
          line(
            pts([
              [413, 600],
              [587, 600],
            ]),
            width: 7,
          ),
        ],
      )
      ..draw('Altına zikzak bir alev çiz.', 'Draw a zigzag flame underneath.', [
        line(
          pts([
            [440, 702],
            [460, 782],
            [480, 742],
            [500, 832],
            [520, 742],
            [540, 782],
            [560, 702],
          ]),
        ),
      ])
      ..erase()
      ..free(
        'Şimdi sıra sende! Roketinin etrafına yıldızlar ve gezegenler çiz.',
        'Your turn! Draw stars and planets around your rocket.',
      ),
  ),

  // --- 11: car -----------------------------------------------------------------
  LessonDraft(
    name: 'car_01',
    difficulty: 3,
    titleTr: 'Araba',
    titleEn: 'Car',
    skills: ['circle', 'square', 'curve'],
    preset: AnimPreset.hop,
    steps: (s) => s
      ..draw(
        'Kâğıdın altına hafifçe yatay bir çizgi çiz: yol burası.',
        'Lightly draw a line near the bottom: the road.',
        [ground(765, x0: 160, x1: 840)],
      )
      ..draw(
        'Köşeleri yuvarlak, uzun bir araba gövdesi çiz.',
        'Draw a long car body with round corners.',
        [
          line(
            curve([
              [232, 640],
              [242, 560],
              [300, 540],
              [700, 540],
              [770, 572],
              [780, 640],
              [760, 692],
              [240, 692],
            ], closed: true),
          ),
        ],
      )
      ..draw(
        'Üstüne kubbe gibi bir tavan çiz.',
        'Draw a roof like a dome on top.',
        [
          line(
            curve([
              [330, 545],
              [382, 432],
              [462, 402],
              [600, 402],
              [660, 452],
              [700, 545],
            ]),
          ),
        ],
      )
      ..draw(
        'Tavanın içine iki pencere çiz.',
        'Draw two windows inside the roof.',
        [
          line(
            pts([
              [372, 535],
              [406, 452],
              [490, 437],
              [490, 535],
              [372, 535],
            ]),
            width: 7,
          ),
          line(
            pts([
              [520, 535],
              [520, 437],
              [590, 437],
              [640, 472],
              [656, 535],
              [520, 535],
            ]),
            width: 7,
          ),
        ],
      )
      ..draw(
        'Altına iki büyük tekerlek çiz.',
        'Draw two big wheels underneath.',
        [line(circle(340, 700, 65)), line(circle(660, 700, 65))],
      )
      ..draw(
        'Tekerleklerin ortasına küçük daireler ve öne bir far çiz.',
        'Draw small circles in the wheels and a headlight at the front.',
        [
          line(circle(340, 700, 22), width: 7),
          line(circle(660, 700, 22), width: 7),
          line(circle(745, 600, 18), width: 7),
        ],
      )
      ..erase()
      ..free(
        'Şimdi sıra sende! Arabana çizgiler ve bir numara çiz.',
        'Your turn! Draw stripes and a number on your car.',
      ),
  ),

  // --- 12: teapot --------------------------------------------------------------
  LessonDraft(
    name: 'teapot_01',
    difficulty: 3,
    titleTr: 'Çaydanlık',
    titleEn: 'Teapot',
    skills: ['circle', 'curve', 'pattern'],
    preset: AnimPreset.wiggle,
    steps: (s) => s
      ..draw(
        'Kâğıdın ortasına hafifçe yatay bir çizgi çiz.',
        'Lightly draw a line across the middle of the paper.',
        [ground(560, x0: 220, x1: 780)],
      )
      ..draw(
        'Çizginin üstüne tombul, yuvarlak bir gövde çiz.',
        'Draw a chubby round body on the line.',
        [line(ellipse(500, 560, 200, 170))],
      )
      ..draw(
        'Tepesine bir kapak ve yuvarlak bir tutamak çiz.',
        'Draw a lid on top with a round knob.',
        [
          line(arc(500, 418, 110, 60, 180, 360)),
          line(circle(500, 336, 22, start: 90)),
        ],
      )
      ..draw(
        'Sağ tarafa yukarı kıvrılan bir ağız çiz.',
        'Draw a spout curving up on the right.',
        [
          line(
            curve([
              [694, 510],
              [770, 470],
              [815, 395],
            ]),
          ),
          line(
            curve([
              [690, 600],
              [790, 520],
              [840, 405],
            ]),
          ),
          line(
            pts([
              [815, 395],
              [840, 405],
            ]),
          ),
        ],
      )
      ..draw('Sol tarafa bir kulp çiz.', 'Draw a handle on the left.', [
        line(
          curve([
            [318, 492],
            [225, 470],
            [200, 560],
            [232, 640],
            [318, 628],
          ]),
        ),
      ])
      ..draw(
        'Gövdeye gülen bir yüz çiz.',
        'Draw a smiling face on the body.',
        face(500, 540, gap: 55),
      )
      ..erase()
      ..free(
        'Şimdi sıra sende! Çaydanlığını çiçeklerle süsle.',
        'Your turn! Decorate your teapot with flowers.',
      ),
  ),

  // --- 13: robot ---------------------------------------------------------------
  LessonDraft(
    name: 'robot_01',
    difficulty: 4,
    titleTr: 'Robot',
    titleEn: 'Robot',
    skills: ['square', 'circle', 'symmetry'],
    preset: AnimPreset.walk,
    regions: [
      region(
        'legs_left',
        [
          [370, 642],
          [490, 642],
          [490, 830],
          [370, 830],
        ],
        RegionMotion.swing,
        [435, 650],
      ),
      region(
        'legs_right',
        [
          [510, 642],
          [630, 642],
          [630, 830],
          [510, 830],
        ],
        RegionMotion.swing,
        [565, 650],
      ),
      region(
        'arm_left',
        [
          [250, 400],
          [358, 400],
          [358, 670],
          [250, 670],
        ],
        RegionMotion.swing,
        [340, 420],
      ),
      region(
        'arm_right',
        [
          [642, 400],
          [750, 400],
          [750, 670],
          [642, 670],
        ],
        RegionMotion.swing,
        [660, 420],
      ),
    ],
    steps: (s) => s
      ..draw(
        'Kâğıdın ortasından aşağı hafifçe bir çizgi çiz.',
        'Lightly draw a line down the middle of the paper.',
        [middle(y0: 110, y1: 830)],
      )
      ..draw('Üste kare bir kafa çiz.', 'Draw a square head at the top.', [
        line(rect(400, 200, 600, 360)),
      ])
      ..draw(
        'Kafanın tepesine ucu yuvarlak bir anten ekle.',
        'Add an antenna with a round tip on top of the head.',
        [
          line(
            pts([
              [500, 200],
              [500, 142],
            ]),
            width: 7,
          ),
          line(circle(500, 128, 14), width: 7),
        ],
      )
      ..draw(
        'Kısa bir boyun ve büyük, kare bir gövde çiz.',
        'Draw a short neck and a big square body.',
        [
          line(
            pts([
              [470, 360],
              [470, 390],
            ]),
          ),
          line(
            pts([
              [530, 360],
              [530, 390],
            ]),
          ),
          line(rect(360, 390, 640, 640)),
        ],
      )
      ..draw(
        'Yüzünü çiz: iki yuvarlak göz ve kare bir ağız.',
        'Draw the face: two round eyes and a square mouth.',
        [
          line(circle(455, 268, 25), width: 7),
          line(circle(545, 268, 25), width: 7),
          line(rect(450, 310, 550, 336), width: 6),
          line(
            pts([
              [483, 310],
              [483, 336],
            ]),
            width: 5,
          ),
          line(
            pts([
              [517, 310],
              [517, 336],
            ]),
            width: 5,
          ),
        ],
      )
      ..draw(
        'İki yana kollar ve yuvarlak eller çiz.',
        'Draw arms on both sides with round hands.',
        [
          ...both(
            pts([
              [360, 415],
              [310, 415],
              [310, 600],
              [360, 600],
            ]),
          ),
          line(circle(335, 628, 26)),
          line(circle(665, 628, 26)),
        ],
      )
      ..draw(
        'Altına iki bacak ve ayak çiz.',
        'Draw two legs and feet underneath.',
        [
          ...both(
            pts([
              [400, 640],
              [400, 780],
              [470, 780],
              [470, 640],
            ]),
          ),
          ...both(rect(385, 780, 482, 815)),
        ],
      )
      ..draw(
        'Gövdeye iki düğme ve bir ekran çiz.',
        'Draw two buttons and a screen on the body.',
        [
          line(circle(460, 470, 18), width: 7),
          line(circle(540, 470, 18), width: 7),
          line(rect(430, 530, 570, 590), width: 7),
        ],
      )
      ..erase()
      ..free(
        'Şimdi sıra sende! Robotuna ışıklar ve vidalar ekle.',
        'Your turn! Add lights and bolts to your robot.',
      ),
  ),

  // --- 14: teddy bear ----------------------------------------------------------
  LessonDraft(
    name: 'teddy_01',
    difficulty: 4,
    titleTr: 'Oyuncak Ayı',
    titleEn: 'Teddy Bear',
    skills: ['circle', 'oval', 'symmetry'],
    preset: AnimPreset.wiggle,
    regions: [
      region(
        'arm_right',
        [
          [612, 470],
          [740, 470],
          [740, 680],
          [612, 680],
        ],
        RegionMotion.swing,
        [628, 525],
      ),
    ],
    steps: (s) => s
      ..draw(
        'Kâğıdın ortasından aşağı hafifçe bir çizgi çiz.',
        'Lightly draw a line down the middle of the paper.',
        [middle(y0: 160, y1: 830)],
      )
      ..draw('Üste yuvarlak bir kafa çiz.', 'Draw a round head at the top.', [
        line(circle(500, 330, 125, start: 90)),
      ])
      ..draw(
        'Kafanın iki yanına yuvarlak kulaklar çiz.',
        'Draw round ears on both sides of the head.',
        [
          line(arc(392, 226, 50, 50, 110, 400)),
          line(arc(608, 226, 50, 50, 140, 430)),
          line(circle(395, 230, 25), width: 6),
          line(circle(605, 230, 25), width: 6),
        ],
      )
      ..draw(
        'Ortaya oval bir burun bölgesi ve küçük bir burun çiz.',
        'Draw an oval snout in the middle with a little nose.',
        [
          line(ellipse(500, 378, 58, 44, start: 90)),
          line(ellipse(500, 362, 18, 12), width: 7),
        ],
      )
      ..draw(
        'İki göz ve gülen bir ağız çiz.',
        'Draw two eyes and a smiling mouth.',
        [
          line(circle(455, 300, 13), width: 7),
          line(circle(545, 300, 13), width: 7),
          line(
            pts([
              [500, 374],
              [500, 392],
            ]),
            width: 6,
          ),
          line(arc(486, 392, 14, 12, 0, 160), width: 6),
          line(arc(514, 392, 14, 12, 20, 180), width: 6),
        ],
      )
      ..draw(
        'Kafanın altına yuvarlak bir gövde çiz.',
        'Draw a round body under the head.',
        [line(ellipse(500, 605, 150, 170, start: 270))],
      )
      ..draw(
        'Gövdenin ortasına oval bir karın çiz.',
        'Draw an oval tummy in the middle of the body.',
        [line(ellipse(500, 625, 85, 100), width: 7)],
      )
      ..draw(
        'İki yana kısa, yuvarlak kollar çiz.',
        'Draw short round arms on both sides.',
        both(
          curve([
            [372, 520],
            [300, 560],
            [290, 630],
            [340, 652],
            [390, 602],
          ]),
        ),
      )
      ..draw(
        'Altına iki oval ayak ve tabanlarına yuvarlak patiler çiz.',
        'Draw two oval feet with round paw pads underneath.',
        [
          line(ellipse(410, 760, 75, 55)),
          line(ellipse(590, 760, 75, 55, start: 0)),
          line(circle(410, 765, 26), width: 6),
          line(circle(590, 765, 26), width: 6),
        ],
      )
      ..erase()
      ..free(
        'Şimdi sıra sende! Ayıcığına bir fiyonk ya da yamalar çiz.',
        'Your turn! Give your teddy bear a bow or some patches.',
      ),
  ),

  // --- 15: train ---------------------------------------------------------------
  LessonDraft(
    name: 'train_01',
    difficulty: 5,
    titleTr: 'Tren',
    titleEn: 'Train',
    skills: ['square', 'circle', 'line'],
    preset: AnimPreset.hop,
    steps: (s) => s
      ..draw(
        'Kâğıdın altına hafifçe yatay bir çizgi çiz: raylar burada.',
        'Lightly draw a line near the bottom: the tracks go here.',
        [ground(735, x0: 130, x1: 870)],
      )
      ..draw(
        'Sol tarafa uzun bir dikdörtgen çiz: vagon.',
        'Draw a long rectangle on the left: the wagon.',
        [line(rect(180, 470, 400, 650))],
      )
      ..draw(
        'Ortaya uzun, dik bir dikdörtgen ve üstüne geniş bir dam çiz.',
        'Draw a tall rectangle in the middle with a wide roof on top.',
        [
          line(rect(440, 340, 580, 650)),
          line(
            pts([
              [422, 340],
              [598, 340],
            ]),
            width: 10,
          ),
        ],
      )
      ..draw(
        'Sağına, ucu yuvarlak bir lokomotif gövdesi çiz.',
        'Draw the engine to its right, with a round front.',
        [
          line([
            const Pt(580, 470),
            const Pt(780, 470),
            ...arc(780, 560, 48, 90, 270, 450),
            const Pt(580, 650),
          ]),
        ],
      )
      ..draw(
        'Lokomotifin üstüne bir baca çiz.',
        'Draw a chimney on top of the engine.',
        [
          line(
            pts([
              [702, 470],
              [692, 382],
              [752, 382],
              [742, 470],
            ]),
          ),
          line(
            pts([
              [680, 382],
              [764, 382],
            ]),
          ),
        ],
      )
      ..draw(
        'Kabine kare bir pencere çiz.',
        'Draw a square window in the cab.',
        [line(rect(470, 382, 550, 460), width: 7)],
      )
      ..draw(
        'Altına yuvarlak tekerlekler çiz.',
        'Draw round wheels underneath.',
        [
          line(circle(500, 690, 45)),
          line(circle(640, 692, 40)),
          line(circle(752, 692, 40)),
          line(circle(240, 688, 38)),
          line(circle(340, 688, 38)),
        ],
      )
      ..draw(
        'Vagonu lokomotife kısa bir çizgiyle bağla.',
        'Join the wagon to the engine with a short line.',
        [
          line(
            pts([
              [400, 600],
              [440, 600],
            ]),
            width: 9,
          ),
        ],
      )
      ..draw(
        'Bacadan çıkan iki duman bulutu çiz.',
        'Draw two puffs of smoke coming out of the chimney.',
        [
          line(circle(720, 346, 35, start: 90)),
          line(circle(766, 296, 40, start: 135)),
        ],
      )
      ..erase()
      ..free(
        'Şimdi sıra sende! Vagona yolcular ya da oyuncaklar çiz.',
        'Your turn! Draw passengers or toys in the wagon.',
      ),
  ),
];

void main(List<String> args) => writeDrafts(
  args,
  pathId: 'cute',
  scene: 'room',
  drafts: drafts,
  title: const {'tr': 'Sevimli Nesneler', 'en': 'Cute Things'},
  order: 3,
);
