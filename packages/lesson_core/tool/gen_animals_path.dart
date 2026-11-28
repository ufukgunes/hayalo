// Generates first drafts of the animals path lessons (SPEC Faz 7) from
// simple geometric parts (tool/src/draft_kit.dart). The drafts are meant to
// be opened and refined in Studio; once a lesson has been edited there, do
// not regenerate it.
//
// Existing lesson folders are left alone unless `--force` is given.
//
// Run from the repo root with Flutter's Dart:
//   dart run packages/lesson_core/tool/gen_animals_path.dart [--force]
import 'dart:math' as math;

import 'package:lesson_core/lesson_core.dart';

import 'src/draft_kit.dart';

/// A point on an ellipse at [deg] degrees (0 = right, 90 = down).
Pt on(double cx, double cy, double rx, double ry, double deg) =>
    Pt(cx + rx * math.cos(rad(deg)), cy + ry * math.sin(rad(deg)));

/// A leg hanging from [top]: down, a rounded foot, back up.
List<Pt> leg(double x, double top, double bottom, double half) => curve([
  [x - half, top],
  [x - half - 2, bottom - half * 0.6],
  [x, bottom],
  [x + half + 2, bottom - half * 0.6],
  [x + half, top],
]);

/// A straight leg: two lines and a flat foot.
List<Pt> stick(double x, double top, double bottom, double half) => pts([
  [x - half, top],
  [x - half, bottom],
  [x + half, bottom],
  [x + half, top],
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

/// An eye: a circle with a dot looking forward.
List<Stroke> eye(double x, double y, double r, {double dx = 0}) => [
  line(circle(x, y, r), width: 6),
  line(circle(x + dx, y + r * 0.15, r * 0.4), width: 6),
];

List<Stroke> both(List<Pt> left) => [line(left), line(mirrorX(left))];

final List<LessonDraft> drafts = [
  // --- 1: cat --------------------------------------------------------------
  LessonDraft(
    name: 'cat_01',
    difficulty: 1,
    titleTr: 'Kedi',
    titleEn: 'Cat',
    skills: ['circle', 'triangle', 'line'],
    preset: AnimPreset.wiggle,
    regions: [
      region(
        'tail',
        [
          [630, 540],
          [820, 540],
          [820, 790],
          [630, 790],
        ],
        RegionMotion.swing,
        [640, 730],
      ),
    ],
    steps: (s) {
      final earL = [on(500, 370, 140, 120, 215), const Pt(395, 195)];
      earL.add(on(500, 370, 140, 120, 250));
      s
        ..draw(
          'Kâğıdın ortasından aşağı hafifçe bir çizgi çiz.',
          'Lightly draw a line down the middle of the paper.',
          [middle()],
        )
        ..draw(
          'Üst tarafa kocaman yuvarlak bir kafa çiz.',
          'Draw a big round head near the top.',
          [line(ellipse(500, 370, 140, 120))],
        )
        ..draw(
          'Kafanın üstüne iki sivri kulak ekle.',
          'Add two pointy ears on top of the head.',
          both(earL),
        )
        ..draw(
          'Kafanın altına armut gibi bir gövde çiz.',
          'Draw a body like a pear under the head.',
          [
            line(
              curve([
                [420, 470],
                [362, 590],
                [372, 750],
                [500, 800],
                [628, 750],
                [638, 590],
                [580, 470],
              ]),
            ),
          ],
        )
        ..draw(
          'Gövdenin önüne iki ön ayak çiz.',
          'Draw two front paws on the body.',
          both(
            curve([
              [440, 640],
              [438, 760],
              [465, 795],
              [492, 760],
              [490, 650],
            ]),
          ),
        )
        ..draw(
          'Yana doğru kıvrılan uzun bir kuyruk ekle.',
          'Add a long tail curling up at the side.',
          [
            line(
              curve([
                [636, 730],
                [735, 745],
                [775, 655],
                [722, 575],
              ]),
            ),
          ],
        )
        ..draw(
          'Yüzünü çiz: iki göz, küçük bir burun ve ağız.',
          'Draw the face: two eyes, a little nose and a mouth.',
          [
            ...eye(455, 360, 20),
            ...eye(545, 360, 20),
            line(
              pts([
                [488, 405],
                [512, 405],
                [500, 420],
                [488, 405],
              ]),
              width: 6,
            ),
            line(arc(486, 420, 14, 12, 10, 170), width: 6),
            line(arc(514, 420, 14, 12, 10, 170), width: 6),
          ],
        )
        ..draw(
          'Her yanağa üç bıyık çiz.',
          'Draw three whiskers on each cheek.',
          [
            for (final w in [
              [
                [430, 405],
                [345, 390],
              ],
              [
                [430, 420],
                [340, 425],
              ],
              [
                [432, 435],
                [350, 462],
              ],
            ]) ...[line(pts(w), width: 5), line(mirrorX(pts(w)), width: 5)],
          ],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Kedine çizgiler ya da benekler çiz.',
          'Your turn! Give your cat stripes or spots.',
        );
    },
  ),

  // --- 2: caterpillar --------------------------------------------------------
  LessonDraft(
    name: 'caterpillar_01',
    difficulty: 1,
    titleTr: 'Tırtıl',
    titleEn: 'Caterpillar',
    skills: ['circle', 'wavy_line', 'pattern'],
    preset: AnimPreset.swim,
    amplitude: 0.06,
    steps: (s) {
      const body = [
        [255.0, 575.0],
        [350.0, 545.0],
        [445.0, 570.0],
        [540.0, 545.0],
      ];
      s
        ..draw(
          'Hafifçe dalgalı bir çizgi çiz. Tırtıl bu çizginin üstünde duracak.',
          'Lightly draw a wavy line. The caterpillar will sit on it.',
          [guide(wave(200, 760, 560, 25, 2))],
        )
        ..draw(
          'Sağ uca kocaman bir daire çiz: bu tırtılın kafası.',
          'Draw a big circle at the right end: the head.',
          [line(circle(665, 505, 85))],
        )
        ..draw(
          'Kafanın arkasına birbirine değen dört daire çiz.',
          'Draw four circles behind the head, all touching.',
          [for (final c in body.reversed) line(circle(c[0], c[1], 62))],
        )
        ..draw(
          'Kafaya iki göz ve kocaman bir gülümseme çiz.',
          'Give the head two eyes and a big smile.',
          [
            ...eye(640, 485, 17, dx: 4),
            ...eye(698, 485, 17, dx: 4),
            line(arc(670, 525, 40, 28, 20, 160), width: 6),
          ],
        )
        ..draw(
          'Kafanın üstüne ucu yuvarlak iki anten ekle.',
          'Add two antennae with round tips on top of the head.',
          [
            line(
              curve([
                [630, 428],
                [612, 380],
                [598, 352],
              ]),
              width: 6,
            ),
            line(circle(594, 340, 13), width: 6),
            line(
              curve([
                [695, 425],
                [712, 378],
                [728, 350],
              ]),
              width: 6,
            ),
            line(circle(732, 338, 13), width: 6),
          ],
        )
        ..draw(
          'Her dairenin altına iki küçük bacak çiz.',
          'Draw two little legs under each circle.',
          [
            for (final c in body) ...[
              line(
                pts([
                  [c[0] - 18, c[1] + 59],
                  [c[0] - 24, c[1] + 92],
                ]),
                width: 6,
              ),
              line(
                pts([
                  [c[0] + 18, c[1] + 59],
                  [c[0] + 24, c[1] + 92],
                ]),
                width: 6,
              ),
            ],
          ],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Tırtılına renkli benekler ve çizgiler çiz.',
          'Your turn! Give your caterpillar colourful spots and stripes.',
        );
    },
  ),

  // --- 3: snail ---------------------------------------------------------------
  LessonDraft(
    name: 'snail_01',
    difficulty: 1,
    titleTr: 'Salyangoz',
    titleEn: 'Snail',
    skills: ['spiral', 'circle', 'curve'],
    preset: AnimPreset.swim,
    amplitude: 0.05,
    steps: (s) {
      // A curl: from the shell's edge, two turns inward.
      final spiral = <Pt>[
        for (var i = 0; i <= 72; i++)
          on(
            455,
            465,
            165 - 135 * i / 72,
            165 - 135 * i / 72,
            90 + 720 * i / 72,
          ),
      ];
      s
        ..draw(
          'Kâğıdın altına hafifçe yatay bir çizgi çiz: yer burası.',
          'Lightly draw a line near the bottom: the ground.',
          [ground(682)],
        )
        ..draw(
          'Büyük bir daire çiz: salyangozun kabuğu.',
          'Draw a big circle: the snail\'s shell.',
          [line(circle(455, 465, 165, start: 90))],
        )
        ..draw(
          'Kabuğun içine, dıştan içe dönen bir sarmal çiz.',
          'Inside the shell, draw a curl that winds inward.',
          [line(spiral, width: 7)],
        )
        ..draw(
          'Kabuğun altına, öne doğru uzanan yumuşak bir gövde çiz.',
          'Draw a soft body under the shell, stretching to the front.',
          [
            line(
              curve([
                [250, 640],
                [238, 668],
                [300, 682],
                [600, 682],
                [742, 662],
                [790, 600],
                [800, 520],
                [772, 458],
                [716, 452],
                [686, 502],
                [680, 575],
                [612, 625],
              ]),
            ),
          ],
        )
        ..draw(
          'Başına ucu yuvarlak iki uzun göz sapı ekle.',
          'Add two long eye stalks with round tips on its head.',
          [
            line(
              pts([
                [738, 458],
                [716, 365],
              ]),
              width: 6,
            ),
            ...eye(712, 348, 18),
            line(
              pts([
                [776, 466],
                [802, 375],
              ]),
              width: 6,
            ),
            ...eye(806, 358, 18),
          ],
        )
        ..draw(
          'Yüzüne küçük bir gülümseme çiz.',
          'Draw a little smile on its face.',
          [line(arc(762, 552, 24, 18, 20, 160), width: 6)],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Kabuğunu desenlerle süsle.',
          'Your turn! Decorate the shell with patterns.',
        );
    },
  ),

  // --- 4: ladybug -------------------------------------------------------------
  LessonDraft(
    name: 'ladybug_01',
    difficulty: 2,
    titleTr: 'Uğur Böceği',
    titleEn: 'Ladybug',
    skills: ['circle', 'symmetry', 'pattern'],
    preset: AnimPreset.walk,
    regions: [
      region(
        'legs_left',
        [
          [180, 400],
          [318, 400],
          [318, 730],
          [180, 730],
        ],
        RegionMotion.swing,
        [300, 560],
      ),
      region(
        'legs_right',
        [
          [682, 400],
          [820, 400],
          [820, 730],
          [682, 730],
        ],
        RegionMotion.swing,
        [700, 560],
      ),
    ],
    steps: (s) {
      final legs = [
        for (final a in [200.0, 180.0, 155.0])
          [on(500, 560, 210, 210, a), on(500, 560, 295, 285, a + 4)],
      ];
      s
        ..draw(
          'Kâğıdın ortasından aşağı hafifçe bir çizgi çiz.',
          'Lightly draw a line down the middle of the paper.',
          [middle(y0: 230, y1: 800)],
        )
        ..draw(
          'Çizginin üstüne kocaman bir daire çiz: uğur böceğinin sırtı.',
          'Draw a big circle on the line: the ladybug\'s back.',
          [line(circle(500, 560, 210, start: 270))],
        )
        ..draw(
          'Dairenin üstüne yarım daire şeklinde bir kafa çiz.',
          'Draw a half-circle head on top of the circle.',
          [line(arc(500, 360, 92, 82, 180, 360))],
        )
        ..draw(
          'Sırtın ortasından aşağı bir çizgi çiz: kanatların ayrıldığı yer.',
          'Draw a line down the middle of the back, where the wings meet.',
          [
            line(
              pts([
                [500, 350],
                [500, 770],
              ]),
            ),
          ],
        )
        ..draw(
          'Kanatlara altı yuvarlak benek çiz.',
          'Draw six round spots on the wings.',
          [
            for (final c in [
              [420, 470],
              [580, 470],
              [392, 590],
              [608, 590],
              [445, 690],
              [555, 690],
            ])
              line(circle(c[0].toDouble(), c[1].toDouble(), 30), width: 7),
          ],
        )
        ..draw(
          'Kafaya iki göz ve iki kıvrık anten ekle.',
          'Give the head two eyes and two curly antennae.',
          [
            ...eye(465, 325, 15),
            ...eye(535, 325, 15),
            line(
              curve([
                [462, 285],
                [430, 225],
                [395, 215],
              ]),
              width: 6,
            ),
            line(
              curve([
                [538, 285],
                [570, 225],
                [605, 215],
              ]),
              width: 6,
            ),
          ],
        )
        ..draw('Her yana üç bacak çiz.', 'Draw three legs on each side.', [
          for (final l in legs) ...[
            line(l, width: 7),
            line(mirrorX(l), width: 7),
          ],
        ])
        ..erase()
        ..free(
          'Şimdi sıra sende! Uğur böceğine daha çok benek çiz.',
          'Your turn! Draw more spots on your ladybug.',
        );
    },
  ),

  // --- 5: butterfly -----------------------------------------------------------
  LessonDraft(
    name: 'butterfly_01',
    difficulty: 2,
    titleTr: 'Kelebek',
    titleEn: 'Butterfly',
    skills: ['oval', 'symmetry', 'pattern'],
    preset: AnimPreset.fly,
    scene: 'sky',
    regions: [
      region(
        'wing_left',
        [
          [150, 230],
          [472, 230],
          [472, 790],
          [150, 790],
        ],
        RegionMotion.flap,
        [476, 520],
      ),
      region(
        'wing_right',
        [
          [528, 230],
          [850, 230],
          [850, 790],
          [528, 790],
        ],
        RegionMotion.flap,
        [524, 520],
      ),
    ],
    steps: (s) {
      final upper = curve([
        [474, 432],
        [404, 330],
        [292, 268],
        [205, 298],
        [192, 400],
        [258, 492],
        [378, 528],
        [474, 532],
      ]);
      final lower = curve([
        [474, 548],
        [380, 560],
        [292, 612],
        [272, 702],
        [332, 760],
        [420, 730],
        [474, 640],
      ]);
      s
        ..draw(
          'Kâğıdın ortasından aşağı hafifçe bir çizgi çiz.',
          'Lightly draw a line down the middle of the paper.',
          [middle(y0: 220, y1: 800)],
        )
        ..draw(
          'Çizginin üstüne ince uzun bir gövde çiz.',
          'Draw a long thin body on the line.',
          [line(ellipse(500, 540, 28, 165, start: 270))],
        )
        ..draw(
          'Gövdenin tepesine yuvarlak bir kafa çiz.',
          'Draw a round head on top of the body.',
          [line(circle(500, 335, 42, start: 90))],
        )
        ..draw(
          'İki yana kocaman üst kanatlar çiz.',
          'Draw two big upper wings, one on each side.',
          both(upper),
        )
        ..draw(
          'Altlarına daha küçük iki kanat ekle.',
          'Add two smaller wings below them.',
          both(lower),
        )
        ..draw(
          'Kafaya iki anten, iki göz ve bir gülümseme çiz.',
          'Give the head two antennae, two eyes and a smile.',
          [
            ...both(
              curve([
                [486, 296],
                [462, 225],
                [428, 202],
              ]),
            ).map((k) => Stroke(points: k.points, width: 6)),
            line(circle(485, 330, 7), width: 6),
            line(circle(515, 330, 7), width: 6),
            line(arc(500, 344, 14, 10, 20, 160), width: 5),
          ],
        )
        ..draw(
          'Kanatlara yuvarlak desenler çiz. İki taraf aynı olsun.',
          'Draw round patterns on the wings. Make both sides the same.',
          [
            for (final c in [
              [318, 392, 44],
              [370, 652, 30],
            ]) ...[
              line(
                circle(c[0].toDouble(), c[1].toDouble(), c[2].toDouble()),
                width: 6,
              ),
              line(
                circle(
                  1000 - c[0].toDouble(),
                  c[1].toDouble(),
                  c[2].toDouble(),
                ),
                width: 6,
              ),
            ],
          ],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Kanatları kendi desenlerinle süsle.',
          'Your turn! Decorate the wings with your own patterns.',
        );
    },
  ),

  // --- 6: rabbit --------------------------------------------------------------
  LessonDraft(
    name: 'rabbit_01',
    difficulty: 2,
    titleTr: 'Tavşan',
    titleEn: 'Rabbit',
    skills: ['oval', 'circle', 'symmetry'],
    preset: AnimPreset.hop,
    steps: (s) {
      s
        ..draw(
          'Kâğıdın ortasından aşağı hafifçe bir çizgi çiz.',
          'Lightly draw a line down the middle of the paper.',
          [middle(y0: 110, y1: 830)],
        )
        ..draw('Yuvarlak bir kafa çiz.', 'Draw a round head.', [
          line(ellipse(500, 420, 125, 110, start: 90)),
        ])
        ..draw(
          'Kafanın üstüne iki uzun kulak çiz.',
          'Draw two long ears on top of the head.',
          both(
            curve([
              [455, 318],
              [420, 205],
              [425, 125],
              [465, 112],
              [492, 190],
              [491, 311],
            ]),
          ),
        )
        ..draw(
          'Kulakların içine birer çizgi daha çiz.',
          'Draw another line inside each ear.',
          [
            for (final k in both(
              curve([
                [449, 292],
                [442, 195],
                [458, 150],
                [474, 200],
                [478, 292],
              ]),
            ))
              Stroke(points: k.points, width: 6),
          ],
        )
        ..draw(
          'Kafanın altına tombul bir gövde çiz.',
          'Draw a chubby body under the head.',
          [
            line(
              curve([
                [420, 505],
                [360, 610],
                [365, 740],
                [500, 780],
                [635, 740],
                [640, 610],
                [580, 505],
              ]),
            ),
          ],
        )
        ..draw(
          'Gövdenin altına iki yuvarlak ayak ekle.',
          'Add two round feet under the body.',
          [
            line(ellipse(435, 785, 62, 28)),
            line(ellipse(565, 785, 62, 28, start: 0)),
          ],
        )
        ..draw(
          'Yüzünü çiz: iki göz, küçük bir burun ve ağız.',
          'Draw the face: two eyes, a little nose and a mouth.',
          [
            ...eye(455, 408, 16),
            ...eye(545, 408, 16),
            line(
              pts([
                [488, 444],
                [512, 444],
                [500, 458],
                [488, 444],
              ]),
              width: 6,
            ),
            line(arc(487, 466, 13, 12, 10, 170), width: 6),
            line(arc(513, 466, 13, 12, 10, 170), width: 6),
          ],
        )
        ..draw(
          'Gövdeye yuvarlak bir karın çiz.',
          'Draw a round tummy on the body.',
          [line(ellipse(500, 660, 72, 78, start: 270), width: 7)],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Tavşanına bir havuç ya da bir fiyonk çiz.',
          'Your turn! Draw your rabbit a carrot or a bow.',
        );
    },
  ),

  // --- 7: frog ----------------------------------------------------------------
  LessonDraft(
    name: 'frog_01',
    difficulty: 2,
    titleTr: 'Kurbağa',
    titleEn: 'Frog',
    skills: ['oval', 'circle', 'arc'],
    preset: AnimPreset.hop,
    steps: (s) {
      final legL = curve([
        [385, 662],
        [352, 728],
        [302, 762],
      ]);
      final toes = <List<Pt>>[
        pts([
          [302, 762],
          [252, 748],
        ]),
        pts([
          [302, 762],
          [255, 784],
        ]),
        pts([
          [302, 762],
          [282, 808],
        ]),
      ];
      s
        ..draw(
          'Kâğıdın ortasına hafifçe yatay bir çizgi çiz.',
          'Lightly draw a line across the middle of the paper.',
          [ground(520, x0: 230, x1: 770)],
        )
        ..draw(
          'Çizginin üstüne geniş bir oval çiz: kurbağanın gövdesi.',
          'Draw a wide oval on the line: the frog\'s body.',
          [line(ellipse(500, 520, 230, 160))],
        )
        ..draw(
          'Tepeye, ovalin kenarından taşan iki büyük göz çiz.',
          'Draw two big eyes on top, poking out of the oval.',
          [
            line(circle(400, 372, 66, start: 90)),
            line(circle(600, 372, 66, start: 90)),
          ],
        )
        ..draw(
          'Gözlerin içine birer göz bebeği çiz.',
          'Draw a pupil inside each eye.',
          [
            line(circle(405, 380, 26), width: 7),
            line(circle(595, 380, 26), width: 7),
          ],
        )
        ..draw(
          'Kocaman bir gülümseme ve iki yanak çiz.',
          'Draw a huge smile and two cheeks.',
          [
            line(arc(500, 500, 150, 72, 20, 160)),
            line(circle(325, 560, 22), width: 6),
            line(circle(675, 560, 22), width: 6),
          ],
        )
        ..draw(
          'Altına iki bacak ve üçer parmak çiz.',
          'Draw two legs underneath with three toes each.',
          [
            ...both(legL),
            for (final t in toes) ...[
              line(t, width: 6),
              line(mirrorX(t), width: 6),
            ],
          ],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Kurbağana benekler ya da bir taç çiz.',
          'Your turn! Give your frog spots or a crown.',
        );
    },
  ),

  // --- 8: mouse ---------------------------------------------------------------
  LessonDraft(
    name: 'mouse_01',
    difficulty: 3,
    titleTr: 'Fare',
    titleEn: 'Mouse',
    skills: ['oval', 'circle', 'curve'],
    preset: AnimPreset.walk,
    regions: [
      region(
        'tail',
        [
          [700, 440],
          [890, 440],
          [890, 700],
          [700, 700],
        ],
        RegionMotion.swing,
        [712, 640],
      ),
    ],
    steps: (s) {
      s
        ..draw(
          'Kâğıdın altına hafifçe yatay bir çizgi çiz: yer burası.',
          'Lightly draw a line near the bottom: the ground.',
          [ground(728)],
        )
        ..draw(
          'Sola doğru sivrilen, damla gibi bir gövde çiz.',
          'Draw a body like a drop, pointing to the left.',
          [
            line(
              curve([
                [232, 600],
                [300, 502],
                [440, 442],
                [600, 452],
                [708, 540],
                [718, 648],
                [640, 702],
                [420, 708],
                [300, 682],
              ], closed: true),
            ),
          ],
        )
        ..draw(
          'Gövdenin tepesine büyük, yuvarlak bir kulak çiz.',
          'Draw a big round ear on top of the body.',
          [
            line(circle(440, 425, 75, start: 90)),
            line(circle(440, 430, 42, start: 90), width: 6),
          ],
        )
        ..draw(
          'Bir göz ve burnun ucuna yuvarlak bir burun çiz.',
          'Draw an eye, and a round nose at the tip.',
          [...eye(330, 548, 17, dx: -4), line(circle(240, 600, 15), width: 7)],
        )
        ..draw('Burnun yanına bıyıklar ekle.', 'Add whiskers by the nose.', [
          line(
            pts([
              [262, 612],
              [185, 590],
            ]),
            width: 5,
          ),
          line(
            pts([
              [262, 624],
              [180, 632],
            ]),
            width: 5,
          ),
        ])
        ..draw(
          'Gövdenin altına iki küçük ayak çiz.',
          'Draw two little feet under the body.',
          [line(ellipse(400, 716, 38, 16)), line(ellipse(610, 712, 38, 16))],
        )
        ..draw(
          'Arkasına kıvrılan uzun ince bir kuyruk çiz.',
          'Draw a long thin tail curling behind it.',
          [
            line(
              curve([
                [714, 640],
                [792, 662],
                [836, 600],
                [800, 540],
                [842, 470],
              ]),
              width: 7,
            ),
          ],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Faren için bir parça peynir çiz.',
          'Your turn! Draw a piece of cheese for your mouse.',
        );
    },
  ),

  // --- 9: owl -----------------------------------------------------------------
  LessonDraft(
    name: 'owl_01',
    difficulty: 3,
    titleTr: 'Baykuş',
    titleEn: 'Owl',
    skills: ['oval', 'circle', 'pattern'],
    preset: AnimPreset.fly,
    regions: [
      region(
        'wing_left',
        [
          [230, 450],
          [318, 450],
          [318, 720],
          [230, 720],
        ],
        RegionMotion.flap,
        [316, 470],
      ),
      region(
        'wing_right',
        [
          [682, 450],
          [770, 450],
          [770, 720],
          [682, 720],
        ],
        RegionMotion.flap,
        [684, 470],
      ),
    ],
    steps: (s) {
      final tuft = [
        on(500, 520, 190, 240, 233),
        const Pt(350, 235),
        on(500, 520, 190, 240, 252),
      ];
      final wing = curve([
        [314, 470],
        [262, 560],
        [275, 652],
        [372, 700],
      ]);
      s
        ..draw(
          'Kâğıdın ortasından aşağı hafifçe bir çizgi çiz.',
          'Lightly draw a line down the middle of the paper.',
          [middle(y0: 230, y1: 810)],
        )
        ..draw(
          'Çizginin üstüne kocaman bir yumurta çiz: baykuşun gövdesi.',
          'Draw a huge egg on the line: the owl\'s body.',
          [line(ellipse(500, 520, 190, 240, start: 90))],
        )
        ..draw(
          'Tepesine iki sivri tüy kulak ekle.',
          'Add two pointy feather ears on top.',
          both(tuft),
        )
        ..draw(
          'İki kocaman göz çiz, içlerine birer göz bebeği.',
          'Draw two huge eyes with a pupil in each.',
          [
            line(circle(430, 418, 62)),
            line(circle(570, 418, 62)),
            line(circle(440, 424, 24), width: 7),
            line(circle(560, 424, 24), width: 7),
          ],
        )
        ..draw(
          'Gözlerin arasına küçük üçgen bir gaga çiz.',
          'Draw a little triangle beak between the eyes.',
          [
            line(
              pts([
                [480, 470],
                [520, 470],
                [500, 515],
                [480, 470],
              ]),
              width: 7,
            ),
          ],
        )
        ..draw(
          'İki yana birer kanat çiz.',
          'Draw a wing on each side.',
          both(wing),
        )
        ..draw(
          'Karnına küçük U harfleri gibi tüyler çiz.',
          'Draw little U-shaped feathers on its tummy.',
          [
            for (final c in [
              [440, 585],
              [500, 585],
              [560, 585],
              [470, 640],
              [530, 640],
              [500, 695],
            ])
              line(
                arc(c[0].toDouble(), c[1].toDouble(), 22, 16, 10, 170),
                width: 6,
              ),
          ],
        )
        ..draw(
          'Altına üçer parmaklı iki ayak çiz.',
          'Draw two feet with three toes each.',
          [
            for (final x in [460.0, 540.0])
              for (final dx in [-16.0, 0.0, 16.0])
                line(
                  pts([
                    [x + dx * 0.5, 756],
                    [x + dx, 790],
                  ]),
                  width: 6,
                ),
          ],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Baykuşunun tüylerini süsle.',
          'Your turn! Decorate your owl\'s feathers.',
        );
    },
  ),

  // --- 10: bird ---------------------------------------------------------------
  LessonDraft(
    name: 'bird_01',
    difficulty: 3,
    titleTr: 'Kuş',
    titleEn: 'Bird',
    skills: ['circle', 'triangle', 'curve'],
    preset: AnimPreset.fly,
    scene: 'sky',
    regions: [
      region(
        'wing',
        [
          [372, 220],
          [580, 220],
          [580, 478],
          [372, 478],
        ],
        RegionMotion.flap,
        [450, 470],
      ),
    ],
    steps: (s) {
      s
        ..draw(
          'Hafifçe büyük bir daire çiz. Kuş bu dairenin içine sığacak.',
          'Lightly draw a big circle. The bird will fit inside it.',
          [guide(circle(480, 520, 200))],
        )
        ..draw('Tombul, oval bir gövde çiz.', 'Draw a plump oval body.', [
          line(ellipse(470, 540, 180, 150)),
        ])
        ..draw(
          'Gövdenin sağ üstüne yuvarlak bir kafa çiz.',
          'Draw a round head at the top right of the body.',
          [line(circle(615, 420, 90, start: 90))],
        )
        ..draw(
          'Kafaya sivri bir gaga ve bir göz ekle.',
          'Add a pointy beak and an eye to the head.',
          [
            line([
              on(615, 420, 90, 90, -10),
              const Pt(766, 428),
              on(615, 420, 90, 90, 15),
            ]),
            ...eye(636, 402, 15, dx: 4),
          ],
        )
        ..draw(
          'Sırtından yukarı kalkmış bir kanat çiz.',
          'Draw a wing rising up from its back.',
          [
            line(
              curve([
                [398, 470],
                [418, 330],
                [520, 250],
                [565, 300],
                [540, 420],
                [500, 468],
              ]),
            ),
          ],
        )
        ..draw(
          'Arkasına yelpaze gibi bir kuyruk çiz.',
          'Draw a tail like a fan at the back.',
          [
            line(
              pts([
                [298, 500],
                [190, 450],
                [215, 545],
                [190, 630],
                [298, 590],
              ]),
            ),
          ],
        )
        ..draw('Altına iki ince bacak çiz.', 'Draw two thin legs underneath.', [
          for (final x in [450.0, 515.0]) ...[
            line(
              pts([
                [x, 688],
                [x - 6, 760],
              ]),
              width: 6,
            ),
            line(
              pts([
                [x - 32, 772],
                [x - 6, 760],
                [x + 22, 774],
              ]),
              width: 6,
            ),
          ],
        ])
        ..erase()
        ..free(
          'Şimdi sıra sende! Kuşunun tüylerini renklendir.',
          'Your turn! Colour in your bird\'s feathers.',
        );
    },
  ),

  // --- 11: bear ---------------------------------------------------------------
  LessonDraft(
    name: 'bear_01',
    difficulty: 3,
    titleTr: 'Ayı',
    titleEn: 'Bear',
    skills: ['oval', 'circle', 'curve'],
    preset: AnimPreset.walk,
    regions: [
      region(
        'legs_front',
        [
          [555, 630],
          [725, 630],
          [725, 790],
          [555, 790],
        ],
        RegionMotion.swing,
        [640, 650],
      ),
      region(
        'legs_back',
        [
          [275, 615],
          [445, 615],
          [445, 790],
          [275, 790],
        ],
        RegionMotion.swing,
        [360, 640],
      ),
    ],
    steps: (s) {
      double bottom(double x) =>
          540 + 150 * math.sqrt(1 - math.pow((x - 500) / 230, 2)) - 12;
      s
        ..draw(
          'Kâğıdın altına hafifçe yatay bir çizgi çiz: yer burası.',
          'Lightly draw a line near the bottom: the ground.',
          [ground(770)],
        )
        ..draw(
          'Büyük bir oval çiz: ayının gövdesi.',
          'Draw a big oval: the bear\'s body.',
          [line(ellipse(500, 540, 230, 150))],
        )
        ..draw(
          'Gövdenin sağ üstüne yuvarlak bir kafa çiz.',
          'Draw a round head at the top right of the body.',
          [line(circle(742, 448, 95, start: 90))],
        )
        ..draw(
          'Kafanın üstüne iki yuvarlak kulak ekle.',
          'Add two round ears on top of the head.',
          [
            line(arc(698, 372, 30, 30, 120, 330)),
            line(arc(786, 372, 30, 30, 210, 420)),
          ],
        )
        ..draw(
          'Öne doğru bir burun çiz, ucuna da yuvarlak bir burun ekle.',
          'Draw a snout at the front with a round nose on the tip.',
          [
            line(ellipse(818, 474, 50, 38, start: 270)),
            line(circle(855, 462, 13), width: 7),
          ],
        )
        ..draw(
          'Bir göz ve küçük bir ağız çiz.',
          'Draw an eye and a little mouth.',
          [
            line(circle(752, 428, 12), width: 7),
            line(arc(820, 492, 18, 12, 20, 160), width: 6),
          ],
        )
        ..draw(
          'Gövdenin altına dört kalın bacak çiz.',
          'Draw four thick legs under the body.',
          [
            for (final x in [320.0, 405.0, 595.0, 680.0])
              line(leg(x, bottom(x), 764, 36)),
          ],
        )
        ..draw(
          'Arkasına minik, yuvarlak bir kuyruk ekle.',
          'Add a tiny round tail at the back.',
          [line(arc(268, 500, 22, 22, 60, 300), width: 7)],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Ayına tüyler ya da bir şapka çiz.',
          'Your turn! Draw fur or a hat on your bear.',
        );
    },
  ),

  // --- 12: fox ----------------------------------------------------------------
  LessonDraft(
    name: 'fox_01',
    difficulty: 4,
    titleTr: 'Tilki',
    titleEn: 'Fox',
    skills: ['triangle', 'oval', 'curve'],
    preset: AnimPreset.walk,
    regions: [
      region(
        'legs_front',
        [
          [565, 620],
          [685, 620],
          [685, 790],
          [565, 790],
        ],
        RegionMotion.swing,
        [622, 640],
      ),
      region(
        'legs_back',
        [
          [295, 620],
          [415, 620],
          [415, 790],
          [295, 790],
        ],
        RegionMotion.swing,
        [352, 640],
      ),
      region(
        'tail',
        [
          [120, 300],
          [298, 300],
          [298, 560],
          [120, 560],
        ],
        RegionMotion.swing,
        [292, 520],
      ),
    ],
    steps: (s) {
      double bottom(double x) =>
          560 + 110 * math.sqrt(1 - math.pow((x - 470) / 190, 2)) - 10;
      s
        ..draw(
          'Kâğıdın altına hafifçe yatay bir çizgi çiz: yer burası.',
          'Lightly draw a line near the bottom: the ground.',
          [ground(770)],
        )
        ..draw(
          'Yatay bir oval çiz: tilkinin gövdesi.',
          'Draw a flat oval: the fox\'s body.',
          [line(ellipse(470, 560, 190, 110))],
        )
        ..draw(
          'Sağ üste, sivri burunlu bir kafa çiz.',
          'Draw a head with a pointy snout at the top right.',
          [
            line(
              curve([
                [622, 500],
                [650, 402],
                [720, 372],
                [790, 420],
                [870, 470],
                [790, 510],
                [690, 530],
              ], closed: true),
            ),
          ],
        )
        ..draw(
          'Kafanın üstüne iki büyük üçgen kulak ekle.',
          'Add two big triangle ears on top of the head.',
          [
            line(
              pts([
                [655, 398],
                [652, 300],
                [712, 376],
              ]),
            ),
            line(
              pts([
                [716, 375],
                [744, 288],
                [770, 404],
              ]),
            ),
          ],
        )
        ..draw(
          'Bir göz ve burnun ucuna yuvarlak bir burun çiz.',
          'Draw an eye, and a round nose at the tip of the snout.',
          [
            line(circle(742, 436, 11), width: 7),
            line(circle(866, 470, 13), width: 7),
          ],
        )
        ..draw(
          'Gövdenin altına dört ince bacak çiz.',
          'Draw four thin legs under the body.',
          [
            for (final x in [322.0, 392.0, 572.0, 642.0])
              line(stick(x, bottom(x), 764, 12), width: 7),
          ],
        )
        ..draw(
          'Arkasına kocaman, kabarık bir kuyruk çiz.',
          'Draw a huge fluffy tail at the back.',
          [
            line(
              curve([
                [292, 510],
                [196, 470],
                [150, 384],
                [208, 328],
                [262, 398],
                [318, 494],
              ]),
            ),
          ],
        )
        ..draw(
          'Kuyruğun ucunu ve göğsünü bir çizgiyle ayır: oralar beyaz.',
          'Mark off the tip of the tail and the chest: they are white.',
          [
            line(
              curve([
                [162, 412],
                [205, 388],
                [226, 345],
              ]),
              width: 6,
            ),
            line(
              curve([
                [640, 524],
                [606, 590],
                [622, 640],
              ]),
              width: 6,
            ),
          ],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Tilkinin etrafına ağaçlar ya da çiçekler çiz.',
          'Your turn! Draw trees or flowers around your fox.',
        );
    },
  ),

  // --- 13: dog ----------------------------------------------------------------
  LessonDraft(
    name: 'dog_01',
    difficulty: 4,
    titleTr: 'Köpek',
    titleEn: 'Dog',
    skills: ['circle', 'oval', 'curve'],
    preset: AnimPreset.walk,
    regions: [
      region(
        'legs_front',
        [
          [530, 620],
          [670, 620],
          [670, 795],
          [530, 795],
        ],
        RegionMotion.swing,
        [598, 640],
      ),
      region(
        'legs_back',
        [
          [300, 620],
          [440, 620],
          [440, 795],
          [300, 795],
        ],
        RegionMotion.swing,
        [366, 640],
      ),
      region(
        'tail',
        [
          [170, 320],
          [300, 320],
          [300, 525],
          [170, 525],
        ],
        RegionMotion.flap,
        [286, 505],
      ),
    ],
    steps: (s) {
      s
        ..draw(
          'Kâğıdın altına hafifçe yatay bir çizgi çiz: yer burası.',
          'Lightly draw a line near the bottom: the ground.',
          [ground(778)],
        )
        ..draw(
          'Köşeleri yuvarlak, uzun bir gövde çiz.',
          'Draw a long body with round corners.',
          [
            line(
              curve([
                [300, 482],
                [600, 470],
                [682, 540],
                [652, 640],
                [320, 652],
                [262, 562],
              ], closed: true),
            ),
          ],
        )
        ..draw(
          'Gövdenin önüne, biraz yukarıya yuvarlak bir kafa çiz.',
          'Draw a round head at the front, a little higher up.',
          [line(circle(700, 420, 105, start: 90))],
        )
        ..draw(
          'Kafanın önüne oval bir burun çiz.',
          'Draw an oval snout at the front of the head.',
          [line(ellipse(800, 458, 62, 44, start: 270))],
        )
        ..draw(
          'Kafanın yanına aşağı sarkan uzun bir kulak çiz.',
          'Draw a long floppy ear hanging down the side of the head.',
          [
            line(
              curve([
                [652, 336],
                [602, 380],
                [596, 470],
                [640, 502],
                [668, 432],
              ]),
            ),
          ],
        )
        ..draw(
          'Bir göz, yuvarlak bir burun ve bir ağız çiz.',
          'Draw an eye, a round nose and a mouth.',
          [
            line(circle(720, 398, 13), width: 7),
            line(circle(856, 444, 17), width: 7),
            line(arc(804, 482, 30, 18, 20, 160), width: 6),
          ],
        )
        ..draw(
          'Gövdenin altına dört bacak çiz.',
          'Draw four legs under the body.',
          [
            for (final x in [335.0, 400.0, 565.0, 630.0])
              line(leg(x, 630, 770, 25)),
          ],
        )
        ..draw(
          'Arkasına yukarı kalkmış bir kuyruk çiz.',
          'Draw a tail sticking up at the back.',
          [
            line(
              curve([
                [282, 502],
                [222, 432],
                [208, 360],
              ]),
              width: 10,
            ),
          ],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Köpeğine benekler ya da bir tasma çiz.',
          'Your turn! Give your dog spots or a collar.',
        );
    },
  ),

  // --- 14: elephant -----------------------------------------------------------
  LessonDraft(
    name: 'elephant_01',
    difficulty: 4,
    titleTr: 'Fil',
    titleEn: 'Elephant',
    skills: ['oval', 'circle', 'curve'],
    preset: AnimPreset.walk,
    regions: [
      region(
        'trunk',
        [
          [745, 500],
          [880, 500],
          [880, 735],
          [745, 735],
        ],
        RegionMotion.swing,
        [800, 500],
      ),
      region(
        'legs_front',
        [
          [470, 640],
          [680, 640],
          [680, 795],
          [470, 795],
        ],
        RegionMotion.swing,
        [570, 660],
      ),
      region(
        'legs_back',
        [
          [240, 640],
          [440, 640],
          [440, 795],
          [240, 795],
        ],
        RegionMotion.swing,
        [340, 660],
      ),
    ],
    steps: (s) {
      double bottom(double x) =>
          530 + 170 * math.sqrt(1 - math.pow((x - 450) / 240, 2)) - 14;
      s
        ..draw(
          'Kâğıdın altına hafifçe yatay bir çizgi çiz: yer burası.',
          'Lightly draw a line near the bottom: the ground.',
          [ground(785)],
        )
        ..draw(
          'Kocaman bir oval çiz: filin gövdesi.',
          'Draw a huge oval: the elephant\'s body.',
          [line(ellipse(450, 530, 240, 170))],
        )
        ..draw(
          'Gövdenin sağ üstüne yuvarlak bir kafa çiz.',
          'Draw a round head at the top right of the body.',
          [line(circle(700, 450, 118, start: 90))],
        )
        ..draw(
          'Kafanın yanına kocaman, sarkık bir kulak çiz.',
          'Draw a huge floppy ear on the side of the head.',
          [
            line(
              curve([
                [646, 368],
                [562, 398],
                [540, 500],
                [590, 582],
                [664, 562],
              ]),
            ),
          ],
        )
        ..draw(
          'Kafanın önünden aşağı kıvrılan uzun bir hortum çiz.',
          'Draw a long trunk curling down from the front of the head.',
          [
            line(
              curve([
                [812, 452],
                [850, 540],
                [845, 640],
                [810, 704],
                [768, 700],
                [785, 660],
                [790, 600],
                [760, 545],
              ]),
            ),
          ],
        )
        ..draw('Bir göz çiz.', 'Draw an eye.', [...eye(736, 420, 14, dx: 3)])
        ..draw(
          'Gövdenin altına dört kalın bacak çiz.',
          'Draw four thick legs under the body.',
          [
            for (final x in [290.0, 390.0, 520.0, 620.0])
              line(leg(x, bottom(x), 776, 40)),
          ],
        )
        ..draw(
          'Arkasına ucu püsküllü ince bir kuyruk ekle.',
          'Add a thin tail with a tuft at the end.',
          [
            line(
              pts([
                [213, 520],
                [175, 600],
              ]),
              width: 6,
            ),
            line(
              pts([
                [160, 598],
                [175, 600],
                [168, 628],
                [175, 600],
                [190, 622],
              ]),
              width: 6,
            ),
          ],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Filine bir battaniye ya da çiçekler çiz.',
          'Your turn! Draw a blanket or flowers on your elephant.',
        );
    },
  ),

  // --- 15: giraffe ------------------------------------------------------------
  LessonDraft(
    name: 'giraffe_01',
    difficulty: 5,
    titleTr: 'Zürafa',
    titleEn: 'Giraffe',
    skills: ['oval', 'line', 'pattern'],
    preset: AnimPreset.walk,
    regions: [
      region(
        'legs_front',
        [
          [490, 615],
          [605, 615],
          [605, 830],
          [490, 830],
        ],
        RegionMotion.swing,
        [545, 640],
      ),
      region(
        'legs_back',
        [
          [270, 615],
          [385, 615],
          [385, 830],
          [270, 830],
        ],
        RegionMotion.swing,
        [325, 640],
      ),
    ],
    steps: (s) {
      double bottom(double x) =>
          560 + 95 * math.sqrt(1 - math.pow((x - 430) / 170, 2)) - 10;
      s
        ..draw(
          'Hafifçe iki çizgi çiz: altta yer, ortada yukarı uzanan boyun.',
          'Lightly draw two lines: the ground, and the neck going up.',
          [
            ground(816),
            guide(
              pts([
                [560, 500],
                [682, 210],
              ]),
            ),
          ],
        )
        ..draw(
          'Yatay bir oval çiz: zürafanın gövdesi.',
          'Draw a flat oval: the giraffe\'s body.',
          [line(ellipse(430, 560, 170, 95))],
        )
        ..draw(
          'Yardımcı çizginin iki yanına, yukarı uzanan iki çizgi çiz: boyun.',
          'Draw two lines going up on both sides of the helper line: '
              'the neck.',
          [
            line(
              pts([
                [520, 482],
                [640, 224],
              ]),
            ),
            line(
              pts([
                [594, 536],
                [702, 246],
              ]),
            ),
          ],
        )
        ..draw(
          'Boynun tepesine uzunca bir kafa çiz.',
          'Draw a longish head on top of the neck.',
          [
            line(
              curve([
                [630, 222],
                [652, 170],
                [722, 160],
                [790, 196],
                [778, 240],
                [700, 252],
              ], closed: true),
            ),
          ],
        )
        ..draw(
          'Kafaya iki küçük boynuz ve bir kulak ekle.',
          'Add two little horns and an ear to the head.',
          [
            line(
              pts([
                [664, 168],
                [656, 122],
              ]),
              width: 7,
            ),
            line(circle(654, 112, 10), width: 7),
            line(
              pts([
                [702, 161],
                [702, 113],
              ]),
              width: 7,
            ),
            line(circle(702, 103, 10), width: 7),
            line(
              pts([
                [640, 190],
                [598, 168],
                [632, 212],
              ]),
              width: 7,
            ),
          ],
        )
        ..draw(
          'Bir göz ve bir burun deliği çiz.',
          'Draw an eye and a nostril.',
          [
            line(circle(708, 196, 10), width: 7),
            line(circle(768, 208, 5), width: 6),
          ],
        )
        ..draw(
          'Gövdenin altına dört uzun ince bacak çiz.',
          'Draw four long thin legs under the body.',
          [
            for (final x in [298.0, 365.0, 512.0, 578.0])
              line(stick(x, bottom(x), 808, 13), width: 7),
          ],
        )
        ..draw(
          'Arkasına ucu püsküllü bir kuyruk ekle.',
          'Add a tail with a tuft at the end.',
          [
            line(
              pts([
                [262, 540],
                [222, 636],
              ]),
              width: 6,
            ),
            line(
              pts([
                [208, 634],
                [222, 636],
                [214, 664],
                [222, 636],
                [238, 658],
              ]),
              width: 6,
            ),
          ],
        )
        ..draw(
          'Gövdesine ve boynuna yuvarlak lekeler çiz.',
          'Draw round patches on its body and neck.',
          [
            for (final c in [
              [360, 535, 26],
              [450, 590, 28],
              [530, 540, 24],
              [320, 600, 20],
              [609, 380, 20],
              [642, 300, 17],
            ])
              line(
                circle(c[0].toDouble(), c[1].toDouble(), c[2].toDouble()),
                width: 6,
              ),
          ],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Zürafanın yanına uzun bir ağaç çiz.',
          'Your turn! Draw a tall tree next to your giraffe.',
        );
    },
  ),
];

void main(List<String> args) => writeDrafts(
  args,
  pathId: 'animals',
  scene: 'forest',
  drafts: drafts,
  title: const {'tr': 'Hayvanlar', 'en': 'Animals'},
  order: 2,
);
