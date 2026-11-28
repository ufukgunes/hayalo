// Generates first drafts of the Türkiye culture path (SPEC Faz 7): things
// a child in Türkiye knows and a global app would not draw. Shown only when
// the app is in Turkish (`locales` in paths.json).
//
// Existing lesson folders are left alone unless `--force` is given.
//
// Run from the repo root with Flutter's Dart:
//   dart run packages/lesson_core/tool/gen_turkiye_path.dart [--force]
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

Stroke middle({double y0 = 150, double y1 = 850}) => guide(
  pts([
    [500, y0],
    [500, y1],
  ]),
);

List<Stroke> both(List<Pt> left, {double width = 8}) => [
  line(left, width: width),
  line(mirrorX(left), width: width),
];

final List<LessonDraft> drafts = [
  // --- 1: tulip --------------------------------------------------------------
  LessonDraft(
    name: 'tulip_01',
    difficulty: 1,
    titleTr: 'Lale',
    titleEn: 'Tulip',
    skills: ['curve', 'zigzag', 'symmetry'],
    preset: AnimPreset.wiggle,
    scene: 'forest',
    regions: [
      region(
        'flower',
        [
          [330, 170],
          [670, 170],
          [670, 470],
          [330, 470],
        ],
        RegionMotion.swing,
        [500, 740],
      ),
    ],
    steps: (s) => s
      ..draw(
        'Kâğıdın ortasından aşağı hafifçe bir çizgi çiz.',
        'Lightly draw a line down the middle of the paper.',
        [middle()],
      )
      ..draw(
        'Üst tarafa bir fincan gibi, altı yuvarlak bir çiçek çiz.',
        'Near the top, draw a flower like a cup with a round bottom.',
        [
          line(
            curve([
              [402, 250],
              [392, 360],
              [430, 430],
              [500, 452],
              [570, 430],
              [608, 360],
              [598, 250],
            ]),
          ),
        ],
      )
      ..draw(
        'Tepesine üç sivri taç yaprak çiz.',
        'Draw three pointy petals across the top.',
        [
          line(
            pts([
              [402, 250],
              [452, 318],
              [500, 222],
              [548, 318],
              [598, 250],
            ]),
          ),
        ],
      )
      ..draw(
        'Ortadaki yaprağı bir çizgiyle belirt.',
        'Mark the middle petal with a line.',
        [
          line(
            curve([
              [500, 300],
              [484, 370],
              [500, 440],
            ]),
            width: 6,
          ),
        ],
      )
      ..draw(
        'Aşağı uzun, ince bir sap çiz: yan yana iki çizgi.',
        'Draw a long thin stem going down: two lines side by side.',
        [
          line(
            pts([
              [484, 448],
              [486, 760],
              [514, 760],
              [516, 448],
            ]),
          ),
        ],
      )
      ..draw(
        'Sapın iki yanına uzun, sivri yapraklar ekle.',
        'Add long pointed leaves on both sides of the stem.',
        [
          line(
            curve([
              [486, 740],
              [420, 680],
              [392, 590],
              [460, 640],
              [486, 680],
            ]),
          ),
          line(
            curve([
              [514, 700],
              [580, 630],
              [608, 540],
              [544, 600],
              [514, 640],
            ]),
          ),
        ],
      )
      ..erase()
      ..free(
        'Şimdi sıra sende! Laleni renklendir ya da yanına bir lale daha çiz.',
        'Your turn! Colour your tulip or draw another one next to it.',
      ),
  ),

  // --- 2: simit -------------------------------------------------------------
  LessonDraft(
    name: 'simit_01',
    difficulty: 1,
    titleTr: 'Simit',
    titleEn: 'Simit',
    skills: ['circle', 'line', 'pattern'],
    preset: AnimPreset.spin,
    steps: (s) => s
      ..draw(
        'Hafifçe büyük bir daire çiz. Simit bu dairenin içine sığacak.',
        'Lightly draw a big circle. The simit will fit inside it.',
        [guide(circle(500, 500, 260))],
      )
      ..draw('Büyük, yuvarlak bir halka çiz.', 'Draw a big round ring.', [
        line(circle(500, 500, 230)),
      ])
      ..draw(
        'Ortasına küçük bir delik çiz.',
        'Draw a small hole in the middle.',
        [line(circle(500, 500, 82))],
      )
      ..draw(
        'Halkanın üstüne burgu gibi eğik çizgiler çiz.',
        'Draw slanted lines around the ring, like a twist.',
        [
          for (var a = 0.0; a < 360; a += 30)
            line([
              on(500, 500, 100, 100, a),
              on(500, 500, 212, 212, a + 16),
            ], width: 6),
        ],
      )
      ..draw(
        'Her yerine minik susamlar serp.',
        'Sprinkle tiny sesame seeds all over it.',
        [
          for (var a = 15.0; a < 360; a += 45)
            for (final r in [140.0, 185.0])
              line(
                ellipse(
                  500 + r * math.cos(rad(a + r / 9)),
                  500 + r * math.sin(rad(a + r / 9)),
                  8,
                  5,
                ),
                width: 5,
              ),
        ],
      )
      ..erase()
      ..free(
        'Şimdi sıra sende! Simidinin yanına bir bardak çay çiz.',
        'Your turn! Draw a glass of tea next to your simit.',
      ),
  ),

  // --- 3: tea glass ---------------------------------------------------------
  LessonDraft(
    name: 'tea_glass_01',
    difficulty: 2,
    titleTr: 'Çay Bardağı',
    titleEn: 'Tea Glass',
    skills: ['curve', 'oval', 'symmetry'],
    preset: AnimPreset.wiggle,
    steps: (s) => s
      ..draw(
        'Kâğıdın ortasından aşağı hafifçe bir çizgi çiz.',
        'Lightly draw a line down the middle of the paper.',
        [middle(y0: 160, y1: 820)],
      )
      ..draw(
        'Altta yassı bir oval çiz: tabak.',
        'Draw a flat oval at the bottom: the saucer.',
        [line(ellipse(500, 760, 190, 45))],
      )
      ..draw(
        'Tabağın üstüne, ortası ince, üstü ve altı geniş bir bardak çiz. '
            'Bir lale gibi!',
        'On the saucer, draw a glass that is thin in the middle and wide at '
            'the top and bottom. Like a tulip!',
        both(
          curve([
            [402, 322],
            [416, 450],
            [456, 540],
            [440, 640],
            [420, 730],
          ]),
        ),
      )
      ..draw(
        'Bardağın ağzına bir oval, dibine bir yay çiz.',
        'Draw an oval for the rim and a curve for the bottom.',
        [line(ellipse(500, 322, 98, 22)), line(arc(500, 730, 80, 18, 0, 180))],
      )
      ..draw(
        'Bardağın içine çayın yüzeyini çiz.',
        'Draw the top of the tea inside the glass.',
        [
          line(
            pts([
              [408, 384],
              [592, 384],
            ]),
            width: 6,
          ),
        ],
      )
      ..draw(
        'Bardaktan yükselen iki kıvrık buhar çiz.',
        'Draw two curly wisps of steam rising from the glass.',
        [
          line(
            wavyLine(const Pt(468, 300), const Pt(450, 170), 14, 2),
            width: 6,
          ),
          line(
            wavyLine(const Pt(532, 300), const Pt(550, 170), 14, 2),
            width: 6,
          ),
        ],
      )
      ..erase()
      ..free(
        'Şimdi sıra sende! Tabağa iki kesme şeker ve bir kaşık çiz.',
        'Your turn! Draw two sugar cubes and a spoon on the saucer.',
      ),
  ),

  // --- 4: Van cat -----------------------------------------------------------
  LessonDraft(
    name: 'van_cat_01',
    difficulty: 2,
    titleTr: 'Van Kedisi',
    titleEn: 'Van Cat',
    skills: ['circle', 'oval', 'curve'],
    preset: AnimPreset.wiggle,
    regions: [
      region(
        'tail',
        [
          [600, 640],
          [800, 640],
          [800, 800],
          [600, 800],
        ],
        RegionMotion.swing,
        [610, 740],
      ),
    ],
    steps: (s) {
      final ear = [
        on(500, 350, 135, 120, 212),
        const Pt(392, 190),
        on(500, 350, 135, 120, 248),
      ];
      s
        ..draw(
          'Kâğıdın ortasından aşağı hafifçe bir çizgi çiz.',
          'Lightly draw a line down the middle of the paper.',
          [middle(y0: 160, y1: 820)],
        )
        ..draw(
          'Yuvarlak, kabarık bir kafa çiz.',
          'Draw a round, fluffy head.',
          [line(ellipse(500, 350, 135, 120))],
        )
        ..draw(
          'Kafanın üstüne iki büyük kulak ekle.',
          'Add two big ears on top of the head.',
          both(ear),
        )
        ..draw(
          'Kafanın altına tombul bir gövde çiz.',
          'Draw a chubby body under the head.',
          [
            line(
              curve([
                [418, 462],
                [352, 590],
                [366, 750],
                [500, 790],
                [634, 750],
                [648, 590],
                [582, 462],
              ]),
            ),
          ],
        )
        ..draw(
          'Göğsüne kabarık tüyler gibi dalgalı bir çizgi çiz.',
          'Draw a wavy line on its chest, like fluffy fur.',
          [line(wave(430, 570, 520, 14, 3), width: 6)],
        )
        ..draw(
          'İki badem göz çiz. Van kedisinin bir gözü mavi, öteki sarıdır!',
          'Draw two almond eyes. A Van cat has one blue eye and one yellow '
              'eye!',
          [
            line(ellipse(450, 345, 26, 18), width: 6),
            line(ellipse(550, 345, 26, 18), width: 6),
            line(circle(450, 345, 8), width: 6),
            line(circle(550, 345, 8), width: 6),
          ],
        )
        ..draw(
          'Küçük bir burun, ağız ve bıyıklar ekle.',
          'Add a little nose, a mouth and whiskers.',
          [
            line(
              pts([
                [488, 392],
                [512, 392],
                [500, 406],
                [488, 392],
              ]),
              width: 6,
            ),
            line(arc(487, 410, 13, 11, 10, 170), width: 6),
            line(arc(513, 410, 13, 11, 10, 170), width: 6),
            for (final w in [
              [
                [430, 395],
                [345, 382],
              ],
              [
                [430, 410],
                [342, 418],
              ],
            ]) ...[line(pts(w), width: 5), line(mirrorX(pts(w)), width: 5)],
          ],
        )
        ..draw(
          'Önüne dolanan kabarık bir kuyruk çiz.',
          'Draw a fluffy tail wrapping around the front.',
          [
            line(
              curve([
                [632, 742],
                [710, 760],
                [752, 712],
                [716, 676],
                [646, 704],
              ]),
            ),
          ],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Bir gözünü maviye, ötekini sarıya boya.',
          'Your turn! Colour one eye blue and the other yellow.',
        );
    },
  ),

  // --- 5: kite (April 23rd) ------------------------------------------------
  LessonDraft(
    name: 'kite_01',
    difficulty: 2,
    titleTr: 'Uçurtma',
    titleEn: 'Kite',
    skills: ['line', 'triangle', 'wavy_line'],
    preset: AnimPreset.wiggle,
    scene: 'sky',
    season: 'apr23',
    regions: [
      region(
        'tail',
        [
          [420, 625],
          [600, 625],
          [600, 870],
          [420, 870],
        ],
        RegionMotion.swing,
        [500, 625],
      ),
    ],
    steps: (s) {
      List<Pt> bow(double x, double y) => pts([
        [x - 30, y - 18],
        [x + 30, y + 18],
        [x + 30, y - 18],
        [x - 30, y + 18],
        [x - 30, y - 18],
      ]);
      s
        ..draw(
          'Kâğıdın ortasından aşağı hafifçe bir çizgi çiz.',
          'Lightly draw a line down the middle of the paper.',
          [middle(y0: 140, y1: 860)],
        )
        ..draw(
          'Büyük bir baklava dilimi çiz: uçurtma.',
          'Draw a big diamond: the kite.',
          [
            line(
              pts([
                [500, 150],
                [700, 380],
                [500, 620],
                [300, 380],
                [500, 150],
              ]),
            ),
          ],
        )
        ..draw(
          'İçine birbirini kesen iki çubuk çiz.',
          'Draw two sticks crossing inside it.',
          [
            line(
              pts([
                [500, 150],
                [500, 620],
              ]),
              width: 6,
            ),
            line(
              pts([
                [300, 380],
                [700, 380],
              ]),
              width: 6,
            ),
          ],
        )
        ..draw(
          'Alttan sarkan kıvrık bir kuyruk çiz.',
          'Draw a wiggly tail hanging from the bottom.',
          [
            line(
              curve([
                [500, 620],
                [540, 690],
                [470, 770],
                [520, 850],
              ]),
              width: 6,
            ),
          ],
        )
        ..draw(
          'Kuyruğa iki küçük fiyonk bağla.',
          'Tie two little bows on the tail.',
          [line(bow(522, 692), width: 6), line(bow(478, 772), width: 6)],
        )
        ..draw(
          'Uçurtmaya gülen bir yüz çiz.',
          'Draw a smiling face on the kite.',
          [
            line(circle(455, 300, 13), width: 7),
            line(circle(545, 300, 13), width: 7),
            line(arc(500, 450, 50, 34, 20, 160), width: 7),
          ],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Uçurtmanı renklendir. 23 Nisan\'da gökyüzü '
              'uçurtmalarla dolar!',
          'Your turn! Colour your kite. On April 23rd, Children\'s Day, the '
              'sky in Türkiye fills with kites!',
        );
    },
  ),

  // --- 6: Cappadocia balloon ------------------------------------------------
  LessonDraft(
    name: 'hot_air_balloon_01',
    difficulty: 3,
    titleTr: 'Kapadokya Balonu',
    titleEn: 'Cappadocia Balloon',
    skills: ['curve', 'square', 'line'],
    preset: AnimPreset.swim,
    amplitude: 0.04,
    scene: 'sky',
    steps: (s) => s
      ..draw(
        'Kâğıdın ortasından aşağı hafifçe bir çizgi çiz.',
        'Lightly draw a line down the middle of the paper.',
        [middle(y0: 120, y1: 760)],
      )
      ..draw(
        'Altı daralan kocaman bir balon çiz.',
        'Draw a huge balloon that gets narrower at the bottom.',
        [
          line(
            curve([
              [400, 520],
              [310, 420],
              [290, 290],
              [360, 180],
              [500, 140],
              [640, 180],
              [710, 290],
              [690, 420],
              [600, 520],
            ]),
          ),
          line(
            pts([
              [400, 520],
              [600, 520],
            ]),
          ),
        ],
      )
      ..draw(
        'Balonun üstüne yukarıdan aşağı üç eğri çizgi çiz.',
        'Draw three curved lines down the balloon.',
        [
          line(
            curve([
              [450, 520],
              [402, 330],
              [432, 160],
            ]),
            width: 6,
          ),
          line(
            pts([
              [500, 140],
              [500, 520],
            ]),
            width: 6,
          ),
          line(
            curve([
              [550, 520],
              [598, 330],
              [568, 160],
            ]),
            width: 6,
          ),
        ],
      )
      ..draw('Altına iki ip çiz.', 'Draw two ropes underneath.', [
        line(
          pts([
            [420, 522],
            [446, 640],
          ]),
          width: 6,
        ),
        line(
          pts([
            [580, 522],
            [554, 640],
          ]),
          width: 6,
        ),
      ])
      ..draw(
        'İplerin ucuna bir sepet çiz.',
        'Draw a basket at the end of the ropes.',
        [line(rect(440, 640, 560, 722))],
      )
      ..draw(
        'Sepete hasır gibi çizgiler çiz.',
        'Draw lines on the basket, like wicker.',
        [
          line(
            pts([
              [440, 672],
              [560, 672],
            ]),
            width: 5,
          ),
          line(
            pts([
              [480, 640],
              [480, 722],
            ]),
            width: 5,
          ),
          line(
            pts([
              [520, 640],
              [520, 722],
            ]),
            width: 5,
          ),
        ],
      )
      ..erase()
      ..free(
        'Şimdi sıra sende! Altına Kapadokya\'nın peri bacalarını çiz.',
        'Your turn! Draw the fairy chimneys of Cappadocia below it.',
      ),
  ),

  // --- 7: seagull -----------------------------------------------------------
  LessonDraft(
    name: 'seagull_01',
    difficulty: 3,
    titleTr: 'Martı',
    titleEn: 'Seagull',
    skills: ['oval', 'curve', 'triangle'],
    preset: AnimPreset.fly,
    scene: 'sky',
    regions: [
      region(
        'wing_back',
        [
          [230, 280],
          [470, 280],
          [470, 500],
          [230, 500],
        ],
        RegionMotion.flap,
        [440, 490],
      ),
      region(
        'wing_front',
        [
          [500, 250],
          [700, 250],
          [700, 485],
          [500, 485],
        ],
        RegionMotion.flap,
        [540, 480],
      ),
    ],
    steps: (s) => s
      ..draw(
        'Kâğıdın ortasına hafifçe yatay bir çizgi çiz.',
        'Lightly draw a line across the middle of the paper.',
        [
          guide(
            pts([
              [250, 520],
              [770, 520],
            ]),
          ),
        ],
      )
      ..draw(
        'Çizginin üstüne tombul, yatay bir oval çiz: martının gövdesi.',
        'Draw a plump flat oval on the line: the seagull\'s body.',
        [line(ellipse(500, 525, 150, 62))],
      )
      ..draw(
        'Sağ uca yuvarlak bir kafa çiz.',
        'Draw a round head at the right end.',
        [line(circle(642, 478, 55, start: 90))],
      )
      ..draw(
        'Kafaya sivri bir gaga ve bir göz ekle.',
        'Add a pointy beak and an eye to the head.',
        [
          line([
            on(642, 478, 55, 55, -20),
            const Pt(752, 492),
            on(642, 478, 55, 55, 18),
          ]),
          line(circle(652, 466, 9), width: 7),
        ],
      )
      ..draw(
        'Sırtından yukarı kalkmış iki kanat çiz.',
        'Draw two wings rising up from its back.',
        [
          line(
            curve([
              [472, 474],
              [390, 380],
              [252, 300],
              [322, 418],
              [402, 502],
            ]),
          ),
          line(
            curve([
              [544, 470],
              [582, 362],
              [684, 270],
              [630, 410],
              [606, 480],
            ]),
          ),
        ],
      )
      ..draw(
        'Arkasına küçük, köşeli bir kuyruk çiz.',
        'Draw a small square tail at the back.',
        [
          line(
            pts([
              [354, 508],
              [292, 484],
              [300, 548],
              [356, 540],
            ]),
          ),
        ],
      )
      ..erase()
      ..free(
        'Şimdi sıra sende! Martının altına dalgalar ve bir vapur çiz.',
        'Your turn! Draw waves and a ferry under your seagull.',
      ),
  ),
];

void main(List<String> args) => writeDrafts(
  args,
  pathId: 'turkiye',
  scene: 'room',
  drafts: drafts,
  title: const {'tr': "Türkiye'den", 'en': 'From Türkiye'},
  order: 4,
  locales: const ['tr'],
);
