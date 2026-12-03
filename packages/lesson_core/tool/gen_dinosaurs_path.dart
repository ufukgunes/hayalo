// Generates first drafts of the dinosaurs path lessons (SPEC Faz 7, the
// first monthly pack) from simple geometric parts (tool/src/draft_kit.dart).
// The drafts are meant to be opened and refined in Studio; once a lesson has
// been edited there, do not regenerate it.
//
// Existing lesson folders are left alone unless `--force` is given.
//
// Run from the repo root with Flutter's Dart:
//   dart run packages/lesson_core/tool/gen_dinosaurs_path.dart [--force]
import 'dart:math' as math;

import 'package:lesson_core/lesson_core.dart';

import 'src/draft_kit.dart';

/// A point on an ellipse at [deg] degrees (0 = right, 90 = down).
Pt on(double cx, double cy, double rx, double ry, double deg) =>
    Pt(cx + rx * math.cos(rad(deg)), cy + ry * math.sin(rad(deg)));

/// A point of an ellipse turned by [tilt] degrees, [t] degrees along it.
Pt tiltedAt(double cx, double cy, double rx, double ry, double tilt, double t) {
  final x = rx * math.cos(rad(t));
  final y = ry * math.sin(rad(t));
  final c = math.cos(rad(tilt));
  final s = math.sin(rad(tilt));
  return Pt(cx + x * c - y * s, cy + x * s + y * c);
}

/// An ellipse turned by [tilt] degrees (negative: rising to the right).
List<Pt> tilted(
  double cx,
  double cy,
  double rx,
  double ry,
  double tilt, {
  double start = 180,
}) => [
  for (var i = 0; i <= 36; i++) tiltedAt(cx, cy, rx, ry, tilt, start + i * 10),
];

/// Where a vertical line at [x] meets [outline]: its lowest point there, or
/// the highest with [top].
double edgeY(List<Pt> outline, double x, {bool top = false}) {
  double? best;
  for (var i = 1; i < outline.length; i++) {
    final a = outline[i - 1];
    final b = outline[i];
    if ((a.x - x) * (b.x - x) > 0 || a.x == b.x) continue;
    final y = a.y + (b.y - a.y) * (x - a.x) / (b.x - a.x);
    if (best == null || (top ? y < best : y > best)) best = y;
  }
  return best!;
}

List<num> xy(Pt p) => [p.x, p.y];

/// A leg hanging from [body] at [x]: both sides start on the body's edge
/// (so the outline stays closed), a rounded foot at [bottom].
List<Pt> legUnder(List<Pt> body, double x, double bottom, double half) =>
    curve([
      [x - half, edgeY(body, x - half) - 4],
      [x - half - 2, bottom - half * 0.6],
      [x, bottom],
      [x + half + 2, bottom - half * 0.6],
      [x + half, edgeY(body, x + half) - 4],
    ]);

/// A straight leg like a pillar under [body], with a flat foot.
List<Pt> pillarUnder(List<Pt> body, double x, double bottom, double half) =>
    pts([
      [x - half, edgeY(body, x - half) - 4],
      [x - half, bottom],
      [x + half, bottom],
      [x + half, edgeY(body, x + half) - 4],
    ]);

/// Triangles standing on an ellipse's edge at the [at] angles: [half]
/// degrees wide at the base, [height] tall.
List<Stroke> spikes(
  double cx,
  double cy,
  double rx,
  double ry,
  List<double> at, {
  double half = 8,
  double height = 45,
  double width = 7,
}) => [
  for (final a in at)
    line(
      pts([
        xy(on(cx, cy, rx, ry, a - half)),
        xy(on(cx, cy, rx + height, ry + height, a)),
        xy(on(cx, cy, rx, ry, a + half)),
      ]),
      width: width,
    ),
];

Stroke ground(double y, {double x0 = 160, double x1 = 840}) => guide(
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

/// A small smile under ([x], [y]).
Stroke smile(double x, double y, double rx, double ry) =>
    line(arc(x, y, rx, ry, 20, 160), width: 6);

AnimRegion box(
  String id,
  double x0,
  double y0,
  double x1,
  double y1,
  RegionMotion motion,
  List<num> pivot,
) => region(
  id,
  [
    [x0, y0],
    [x1, y0],
    [x1, y1],
    [x0, y1],
  ],
  motion,
  pivot,
);

const _groundTr = 'Kâğıdın altına hafifçe yatay bir çizgi çiz: yer burası.';
const _groundEn = 'Lightly draw a line near the bottom: the ground.';

final List<LessonDraft> drafts = [
  // --- 1: egg -----------------------------------------------------------------
  LessonDraft(
    name: 'egg_01',
    difficulty: 1,
    titleTr: 'Dinozor Yumurtası',
    titleEn: 'Dinosaur Egg',
    skills: ['oval', 'zigzag', 'circle'],
    preset: AnimPreset.wiggle,
    regions: [
      box('head', 380, 285, 620, 472, RegionMotion.swing, [500, 476]),
    ],
    steps: (s) {
      // The shell below the crack: the egg cut at y = 480.
      final shell = arc(500, 560, 190, 240, 199.5, -19.5);
      s
        ..draw(_groundTr, _groundEn, [ground(800)])
        ..draw(
          'Yumurtanın alt yarısını çiz: kocaman bir U harfi gibi.',
          'Draw the bottom half of the egg, like a big letter U.',
          [line(shell)],
        )
        ..draw(
          'U harfinin iki ucunu zikzak bir çatlakla birleştir.',
          'Join the two ends of the U with a zigzag crack.',
          [
            line(
              pts([
                xy(shell.first),
                [365, 445],
                [410, 495],
                [455, 445],
                [500, 495],
                [545, 445],
                [590, 495],
                [635, 445],
                xy(shell.last),
              ]),
            ),
          ],
        )
        ..draw(
          'Çatlaktan çıkan yuvarlak bir kafa çiz: yavru dinozor!',
          'Draw a round head popping out of the crack: a baby dinosaur!',
          [line(arc(500, 470, 105, 135, 180, 360))],
        )
        ..draw(
          'Kafaya iki göz ve bir gülümseme çiz.',
          'Give the head two eyes and a smile.',
          [
            ...eye(462, 405, 17, dx: 3),
            ...eye(538, 405, 17, dx: 3),
            smile(500, 432, 32, 22),
          ],
        )
        ..draw(
          'Kafasının üstüne küçük bir kabuk parçası çiz: şapka gibi.',
          'Draw a little piece of shell on its head, like a hat.',
          [
            line([
              ...pts([
                [440, 352],
                [470, 330],
                [500, 352],
                [530, 330],
                [560, 352],
              ]),
              ...arc(500, 352, 60, 50, 0, -180).skip(1),
            ]),
          ],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Yumurtanın kabuğuna benekler çiz.',
          'Your turn! Draw spots on the eggshell.',
        );
    },
  ),

  // --- 2: baby dinosaur -------------------------------------------------------
  LessonDraft(
    name: 'baby_01',
    difficulty: 1,
    titleTr: 'Bebek Dinozor',
    titleEn: 'Baby Dinosaur',
    skills: ['oval', 'circle', 'zigzag'],
    preset: AnimPreset.hop,
    steps: (s) {
      final body = ellipse(470, 600, 170, 140);
      s
        ..draw(_groundTr, _groundEn, [ground(785)])
        ..draw(
          'Büyük bir oval çiz: dinozorun gövdesi.',
          'Draw a big oval: the dinosaur\'s body.',
          [line(body)],
        )
        ..draw(
          'Gövdenin sağ üstüne yuvarlak bir kafa çiz.',
          'Draw a round head at the top right of the body.',
          [line(circle(630, 432, 105, start: 90))],
        )
        ..draw(
          'Arkasına ucu sivri bir kuyruk ekle.',
          'Add a pointy tail at the back.',
          [
            line(
              curve([
                xy(on(470, 600, 170, 140, 201)),
                [225, 585],
                [140, 690],
                [245, 688],
                xy(on(470, 600, 170, 140, 158)),
              ]),
            ),
          ],
        )
        ..draw(
          'Gövdenin altına iki tombul bacak çiz.',
          'Draw two chubby legs under the body.',
          [
            for (final x in [405.0, 545.0])
              line(legUnder(body, x, 780, 40)),
          ],
        )
        ..draw(
          'Sırtına küçük üçgen dikenler çiz.',
          'Draw little triangle spikes along its back.',
          spikes(470, 600, 170, 140, [212, 236, 260, 284], half: 10, height: 40),
        )
        ..draw(
          'Kafaya bir göz, bir burun deliği ve kocaman bir gülümseme çiz.',
          'Give the head an eye, a nostril and a big smile.',
          [
            ...eye(662, 408, 18, dx: 4),
            line(circle(716, 424, 5), width: 6),
            smile(672, 455, 45, 25),
          ],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Bebek dinozora benekler çiz.',
          'Your turn! Give your baby dinosaur spots.',
        );
    },
  ),

  // --- 3: stegosaurus ---------------------------------------------------------
  LessonDraft(
    name: 'stegosaurus_01',
    difficulty: 2,
    titleTr: 'Stegozor',
    titleEn: 'Stegosaurus',
    skills: ['oval', 'triangle', 'curve'],
    preset: AnimPreset.walk,
    regions: [
      box('legs_front', 500, 640, 680, 795, RegionMotion.swing, [580, 660]),
      box('legs_back', 280, 640, 460, 795, RegionMotion.swing, [370, 660]),
      box('tail', 70, 470, 250, 690, RegionMotion.swing, [250, 560]),
    ],
    steps: (s) {
      final body = ellipse(470, 560, 230, 150);
      s
        ..draw(_groundTr, _groundEn, [ground(790)])
        ..draw(
          'Kocaman bir oval çiz: stegozorun gövdesi.',
          'Draw a huge oval: the stegosaurus\'s body.',
          [line(body)],
        )
        ..draw(
          'Önüne küçük bir kafa çiz.',
          'Draw a small head at the front.',
          [
            line(
              curve([
                xy(on(470, 560, 230, 150, -15)),
                [760, 515],
                [825, 550],
                [810, 600],
                [740, 612],
                xy(on(470, 560, 230, 150, 20)),
              ]),
            ),
          ],
        )
        ..draw(
          'Sırtına büyük üçgen plakalar çiz.',
          'Draw big triangle plates along its back.',
          spikes(
            470,
            560,
            230,
            150,
            [218, 243, 268, 293, 318],
            half: 10,
            height: 85,
            width: 8,
          ),
        )
        ..draw(
          'Arkasına uzun bir kuyruk çiz.',
          'Draw a long tail at the back.',
          [
            line(
              curve([
                xy(on(470, 560, 230, 150, 195)),
                [170, 555],
                [90, 600],
                [170, 612],
                xy(on(470, 560, 230, 150, 168)),
              ]),
            ),
          ],
        )
        ..draw(
          'Kuyruğun ucuna dört sivri diken ekle.',
          'Add four sharp spikes near the end of the tail.',
          [
            for (final p in [
              [
                [122, 584],
                [100, 520],
                [148, 572],
              ],
              [
                [160, 565],
                [148, 498],
                [188, 553],
              ],
              [
                [122, 610],
                [104, 670],
                [148, 612],
              ],
              [
                [162, 612],
                [154, 676],
                [190, 610],
              ],
            ])
              line(pts(p), width: 7),
          ],
        )
        ..draw(
          'Gövdenin altına dört kalın bacak çiz.',
          'Draw four thick legs under the body.',
          [
            for (final x in [330.0, 410.0, 540.0, 620.0])
              line(legUnder(body, x, 780, 34)),
          ],
        )
        ..draw(
          'Bir göz ve küçük bir gülümseme çiz.',
          'Draw an eye and a little smile.',
          [...eye(772, 548, 11, dx: 2), smile(790, 575, 22, 10)],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Plakalarını desenlerle süsle.',
          'Your turn! Decorate the plates with patterns.',
        );
    },
  ),

  // --- 4: brachiosaurus -------------------------------------------------------
  LessonDraft(
    name: 'brachiosaurus_01',
    difficulty: 2,
    titleTr: 'Brakiyozor',
    titleEn: 'Brachiosaurus',
    skills: ['oval', 'line', 'curve'],
    preset: AnimPreset.walk,
    regions: [
      box('legs_front', 420, 640, 560, 830, RegionMotion.swing, [485, 660]),
      box('legs_back', 245, 640, 385, 830, RegionMotion.swing, [315, 660]),
    ],
    steps: (s) {
      final body = ellipse(400, 580, 190, 115);
      final neckLeft = Pt(500, edgeY(body, 500, top: true));
      final neckRight = Pt(575, edgeY(body, 575, top: true));
      s
        ..draw(
          'Hafifçe iki çizgi çiz: altta yer, ortada yukarı uzanan boyun.',
          'Lightly draw two lines: the ground, and the neck going up.',
          [
            ground(816),
            guide(
              pts([
                [540, 510],
                [680, 215],
              ]),
            ),
          ],
        )
        ..draw(
          'Yatay bir oval çiz: brakiyozorun gövdesi.',
          'Draw a flat oval: the brachiosaurus\'s body.',
          [line(body)],
        )
        ..draw(
          'Yardımcı çizginin iki yanına yukarı uzanan iki çizgi çiz: '
              'uzun boyun.',
          'Draw two lines going up on both sides of the helper line: '
              'the long neck.',
          [
            line(
              pts([
                xy(neckLeft),
                [640, 218],
              ]),
            ),
            line(
              pts([
                xy(neckRight),
                [712, 242],
              ]),
            ),
          ],
        )
        ..draw(
          'Boynun tepesine küçük bir kafa çiz.',
          'Draw a small head on top of the neck.',
          [
            line(
              curve([
                [628, 222],
                [650, 172],
                [720, 160],
                [790, 190],
                [782, 236],
                [712, 250],
              ], closed: true),
            ),
          ],
        )
        ..draw(
          'Arkasına uzun, ince bir kuyruk çiz.',
          'Draw a long, thin tail at the back.',
          [
            line(
              curve([
                xy(on(400, 580, 190, 115, 195)),
                [140, 585],
                [70, 650],
                [150, 640],
                xy(on(400, 580, 190, 115, 168)),
              ]),
            ),
          ],
        )
        ..draw(
          'Gövdenin altına sütun gibi dört bacak çiz.',
          'Draw four legs like pillars under the body.',
          [
            for (final x in [280.0, 350.0, 450.0, 520.0])
              line(pillarUnder(body, x, 808, 24)),
          ],
        )
        ..draw(
          'Bir göz, bir burun deliği ve bir gülümseme çiz.',
          'Draw an eye, a nostril and a smile.',
          [
            ...eye(712, 196, 10, dx: 2),
            line(circle(770, 198, 4), width: 6),
            smile(748, 216, 20, 9),
          ],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Sırtına benekler ya da çizgiler çiz.',
          'Your turn! Draw spots or stripes on its back.',
        );
    },
  ),

  // --- 5: pteranodon ----------------------------------------------------------
  LessonDraft(
    name: 'pteranodon_01',
    difficulty: 3,
    titleTr: 'Pteranodon',
    titleEn: 'Pteranodon',
    skills: ['oval', 'triangle', 'symmetry'],
    preset: AnimPreset.fly,
    regions: [
      box('wing_left', 120, 380, 452, 610, RegionMotion.flap, [456, 515]),
      box('wing_right', 548, 380, 880, 610, RegionMotion.flap, [544, 515]),
    ],
    steps: (s) {
      final body = ellipse(500, 530, 55, 110);
      final wing = curve([
        [460, 455],
        [330, 405],
        [145, 412],
        [212, 485],
        [295, 512],
        [372, 560],
        [452, 578],
      ]);
      s
        ..draw(
          'Kâğıdın ortasından aşağı hafifçe bir çizgi çiz.',
          'Lightly draw a line down the middle of the paper.',
          [middle(y0: 250, y1: 680)],
        )
        ..draw(
          'Çizginin üstüne dik bir oval çiz: gövde.',
          'Draw a tall oval on the line: the body.',
          [line(body)],
        )
        ..draw(
          'Gövdenin üstüne yuvarlak bir kafa çiz.',
          'Draw a round head on top of the body.',
          [line(circle(500, 368, 52, start: 90))],
        )
        ..draw(
          'Kafaya öne doğru uzun bir gaga, arkaya sivri bir ibik çiz.',
          'Give the head a long beak at the front and a pointy crest at '
              'the back.',
          [
            line(
              pts([
                [546, 348],
                [690, 374],
                [546, 394],
              ]),
            ),
            line(
              pts([
                [462, 334],
                [345, 296],
                [452, 376],
              ]),
            ),
          ],
        )
        ..draw(
          'İki yana kocaman kanatlar çiz.',
          'Draw huge wings on both sides.',
          [line(wing), line(mirrorX(wing))],
        )
        ..draw(
          'Her kanada kıvrımlı bir çizgi çiz.',
          'Draw a curved line on each wing.',
          [
            line(
              curve([
                [456, 490],
                [340, 452],
                [205, 428],
              ]),
              width: 6,
            ),
            line(
              mirrorX(
                curve([
                  [456, 490],
                  [340, 452],
                  [205, 428],
                ]),
              ),
              width: 6,
            ),
          ],
        )
        ..draw('Bir göz çiz.', 'Draw an eye.', [...eye(516, 358, 11, dx: 3)])
        ..erase()
        ..free(
          'Şimdi sıra sende! Kanatlarına desenler çiz.',
          'Your turn! Draw patterns on its wings.',
        );
    },
  ),

  // --- 6: triceratops ---------------------------------------------------------
  LessonDraft(
    name: 'triceratops_01',
    difficulty: 3,
    titleTr: 'Triseratops',
    titleEn: 'Triceratops',
    skills: ['oval', 'circle', 'triangle'],
    preset: AnimPreset.walk,
    regions: [
      box('legs_front', 440, 640, 610, 795, RegionMotion.swing, [520, 660]),
      box('legs_back', 255, 640, 425, 795, RegionMotion.swing, [340, 660]),
    ],
    steps: (s) {
      final body = ellipse(420, 570, 200, 135);
      s
        ..draw(_groundTr, _groundEn, [ground(790)])
        ..draw(
          'Kocaman bir oval çiz: triseratopsun gövdesi.',
          'Draw a huge oval: the triceratops\'s body.',
          [line(body)],
        )
        ..draw(
          'Gövdenin sağ üstüne büyük bir yarım daire çiz: yaka.',
          'Draw a big half circle at the top right of the body: the frill.',
          // From the body's edge to where the head's top will be.
          [line(arc(650, 455, 120, 120, 180, 360))],
        )
        ..draw(
          'Yakanın önüne uzun bir kafa çiz: ucu gaga gibi.',
          'Draw a long head in front of the frill, with a beak at the tip.',
          [
            line(
              curve([
                [610, 470],
                [700, 440],
                [790, 462],
                [842, 520],
                [800, 565],
                [715, 580],
                [630, 560],
              ], closed: true),
            ),
          ],
        )
        ..draw(
          'Kafaya üç boynuz ekle: ikisi uzun, biri küçük.',
          'Add three horns to the head: two long ones and a small one.',
          [
            line(
              pts([
                [678, 450],
                [735, 345],
                [712, 446],
              ]),
            ),
            line(
              pts([
                [726, 446],
                [800, 352],
                [758, 452],
              ]),
            ),
            line(
              pts([
                [800, 482],
                [832, 432],
                [826, 500],
              ]),
            ),
          ],
        )
        ..draw(
          'Arkasına kısa bir kuyruk çiz.',
          'Draw a short tail at the back.',
          [
            line(
              curve([
                xy(on(420, 570, 200, 135, 195)),
                [150, 570],
                [88, 622],
                [160, 620],
                xy(on(420, 570, 200, 135, 165)),
              ]),
            ),
          ],
        )
        ..draw(
          'Gövdenin altına dört kalın bacak çiz.',
          'Draw four thick legs under the body.',
          [
            for (final x in [300.0, 380.0, 480.0, 560.0])
              line(legUnder(body, x, 782, 36)),
          ],
        )
        ..draw(
          'Bir göz ve gülümseyen bir ağız çiz.',
          'Draw an eye and a smiling mouth.',
          [...eye(742, 495, 12, dx: 3), smile(782, 528, 28, 14)],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Yakasını desenlerle süsle.',
          'Your turn! Decorate its frill with patterns.',
        );
    },
  ),

  // --- 7: ankylosaurus --------------------------------------------------------
  LessonDraft(
    name: 'ankylosaurus_01',
    difficulty: 3,
    titleTr: 'Ankilozor',
    titleEn: 'Ankylosaurus',
    skills: ['arc', 'circle', 'triangle'],
    preset: AnimPreset.walk,
    regions: [
      box('legs_front', 505, 650, 675, 790, RegionMotion.swing, [590, 665]),
      box('legs_back', 270, 650, 440, 790, RegionMotion.swing, [355, 665]),
      box('tail', 30, 570, 236, 700, RegionMotion.swing, [236, 625]),
    ],
    steps: (s) {
      final dome = [
        ...arc(470, 630, 240, 175, 180, 360),
        ...curve([
          [710, 630],
          [640, 672],
          [470, 682],
          [300, 672],
          [230, 630],
        ]).skip(1),
      ];
      s
        ..draw(_groundTr, _groundEn, [ground(780)])
        ..draw(
          'Yarım daireye benzeyen geniş bir gövde çiz.',
          'Draw a wide body that looks like half a circle.',
          [line(dome)],
        )
        ..draw(
          'Önüne küçük bir kafa çiz.',
          'Draw a small head at the front.',
          [
            line(
              curve([
                xy(on(470, 630, 240, 175, -12)),
                [770, 575],
                [818, 605],
                [805, 648],
                [745, 658],
                [700, 640],
              ]),
            ),
          ],
        )
        ..draw(
          'Gövdeye yuvarlak zırh pulları çiz.',
          'Draw round armour plates on the body.',
          [
            for (final c in [
              [350, 560, 24],
              [445, 525, 26],
              [545, 530, 26],
              [625, 578, 22],
              [300, 622, 18],
              [400, 612, 20],
              [500, 605, 20],
              [595, 632, 18],
            ])
              line(
                circle(c[0].toDouble(), c[1].toDouble(), c[2].toDouble()),
                width: 6,
              ),
          ],
        )
        ..draw(
          'Kenarına sivri dikenler çiz.',
          'Draw sharp spikes along its edge.',
          spikes(470, 630, 240, 175, [198, 225, 252, 279, 306, 330]),
        )
        ..draw(
          'Bir kuyruk çiz, ucuna da kocaman bir topuz ekle.',
          'Draw a tail and put a big club at the end.',
          [
            line(
              pts([
                xy(on(470, 630, 240, 175, 190)),
                [144, 612],
              ]),
            ),
            line(
              pts([
                [240, 650],
                [144, 655],
              ]),
            ),
            line(ellipse(96, 634, 52, 42, start: 0)),
          ],
        )
        ..draw(
          'Altına dört kısa bacak çiz.',
          'Draw four short legs underneath.',
          [
            for (final x in [310.0, 395.0, 545.0, 630.0])
              line(legUnder(dome, x, 772, 32)),
          ],
        )
        ..draw(
          'Bir göz ve küçük bir gülümseme çiz.',
          'Draw an eye and a little smile.',
          [...eye(772, 600, 10, dx: 2), smile(790, 622, 18, 9)],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Zırhına desenler çiz.',
          'Your turn! Draw patterns on its armour.',
        );
    },
  ),

  // --- 8: plesiosaurus --------------------------------------------------------
  LessonDraft(
    name: 'plesiosaurus_01',
    difficulty: 3,
    titleTr: 'Pleziyozor',
    titleEn: 'Plesiosaurus',
    skills: ['oval', 'curve', 'line'],
    preset: AnimPreset.swim,
    scene: 'ocean',
    regions: [
      box('tail', 100, 520, 252, 640, RegionMotion.swing, [252, 570]),
      box('fin_front', 480, 640, 630, 790, RegionMotion.swing, [515, 655]),
      box('fin_back', 250, 630, 380, 790, RegionMotion.swing, [325, 655]),
    ],
    steps: (s) {
      final body = ellipse(420, 570, 175, 100);
      Pt bottom(double x) => Pt(x, edgeY(body, x) - 3);
      s
        ..draw(
          'Kâğıdın ortasına hafifçe yatay bir çizgi çiz.',
          'Lightly draw a line across the middle of the paper.',
          [
            guide(
              pts([
                [150, 570],
                [850, 570],
              ]),
            ),
          ],
        )
        ..draw(
          'Çizginin üstüne bir oval çiz: pleziyozorun gövdesi.',
          'Draw an oval on the line: the plesiosaurus\'s body.',
          [line(body)],
        )
        ..draw(
          'Önden yukarı kıvrılan iki çizgi çiz: uzun boyun.',
          'Draw two lines curving up from the front: the long neck.',
          [
            line(
              curve([
                [555, edgeY(body, 555, top: true)],
                [640, 420],
                [690, 322],
              ]),
            ),
            line(
              curve([
                [590, edgeY(body, 590, top: true)],
                [690, 450],
                [745, 336],
              ]),
            ),
          ],
        )
        ..draw(
          'Boynun ucuna küçük bir kafa çiz.',
          'Draw a small head at the end of the neck.',
          [line(ellipse(735, 300, 62, 40))],
        )
        ..draw(
          'Altına iki büyük yüzgeç çiz.',
          'Draw two big flippers underneath.',
          [
            line(
              curve([
                xy(bottom(545)),
                [600, 700],
                [612, 765],
                [562, 755],
                xy(bottom(488)),
              ]),
            ),
            line(
              curve([
                xy(bottom(362)),
                [338, 728],
                [282, 770],
                [262, 735],
                xy(bottom(296)),
              ]),
            ),
          ],
        )
        ..draw(
          'Arkasına kısa, sivri bir kuyruk çiz.',
          'Draw a short, pointy tail at the back.',
          [
            line(
              curve([
                xy(on(420, 570, 175, 100, 197)),
                [180, 558],
                [118, 575],
                [180, 595],
                xy(on(420, 570, 175, 100, 163)),
              ]),
            ),
          ],
        )
        ..draw(
          'Bir göz ve küçük bir gülümseme çiz.',
          'Draw an eye and a little smile.',
          [...eye(755, 292, 10, dx: 2), smile(770, 310, 20, 9)],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Pleziyozoruna benekler ve çizgiler çiz.',
          'Your turn! Give your plesiosaurus spots and stripes.',
        );
    },
  ),

  // --- 9: T-Rex ---------------------------------------------------------------
  LessonDraft(
    name: 'trex_01',
    difficulty: 4,
    titleTr: 'T-Rex',
    titleEn: 'T-Rex',
    skills: ['oval', 'curve', 'zigzag'],
    preset: AnimPreset.walk,
    regions: [
      box('leg_back', 360, 610, 480, 800, RegionMotion.swing, [420, 640]),
      box('leg_front', 480, 580, 600, 800, RegionMotion.swing, [530, 600]),
      box('tail', 60, 520, 320, 720, RegionMotion.swing, [320, 590]),
    ],
    steps: (s) {
      const cx = 470.0, cy = 530.0, rx = 165.0, ry = 105.0, tilt = -25.0;
      final body = tilted(cx, cy, rx, ry, tilt);
      Pt b(double t) => tiltedAt(cx, cy, rx, ry, tilt, t);
      s
        ..draw(_groundTr, _groundEn, [ground(800)])
        ..draw(
          'Yana yatık büyük bir oval çiz: gövde.',
          'Draw a big tilted oval: the body.',
          [line(body)],
        )
        ..draw(
          'Sağ üste kocaman bir kafa çiz.',
          'Draw a huge head at the top right.',
          [
            line(
              curve([
                [590, 300],
                [640, 248],
                [780, 240],
                [860, 280],
                [862, 340],
                [790, 370],
                [650, 385],
                [598, 355],
              ], closed: true),
            ),
          ],
        )
        ..draw(
          'Kafayı gövdeye iki çizgiyle bağla: kalın bir boyun.',
          'Join the head to the body with two lines: a thick neck.',
          [
            line(
              pts([
                xy(b(300)),
                [615, 366],
              ]),
            ),
            line(
              pts([
                xy(b(10)),
                [705, 379],
              ]),
            ),
          ],
        )
        ..draw(
          'Arkasına uzun, kalın bir kuyruk çiz.',
          'Draw a long, thick tail at the back.',
          [
            line(
              curve([
                xy(b(200)),
                [210, 612],
                [88, 702],
                [232, 668],
                xy(b(158)),
              ]),
            ),
          ],
        )
        ..draw(
          'Gövdenin altına iki güçlü bacak çiz.',
          'Draw two strong legs under the body.',
          [
            for (final x in [420.0, 530.0])
              line(legUnder(body, x, 792, 44)),
          ],
        )
        ..draw(
          'Gövdenin önüne minik bir kol çiz.',
          'Draw a tiny arm at the front of the body.',
          [
            line(
              curve([
                xy(b(22)),
                [672, 522],
                [688, 552],
                [662, 558],
                xy(b(44)),
              ]),
              width: 7,
            ),
          ],
        )
        ..draw(
          'Kafaya bir göz, bir burun deliği ve dişli bir gülümseme çiz.',
          'Give the head an eye, a nostril and a toothy smile.',
          [
            ...eye(705, 292, 15, dx: 3),
            line(circle(838, 286, 5), width: 6),
            line(
              curve([
                [858, 335],
                [790, 352],
                [720, 342],
              ]),
              width: 6,
            ),
            line(
              pts([
                [836, 342],
                [828, 360],
                [815, 347],
                [805, 365],
                [792, 351],
              ]),
              width: 5,
            ),
          ],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! T-Rex\'ine benekler ya da çizgiler çiz.',
          'Your turn! Give your T-Rex spots or stripes.',
        );
    },
  ),

  // --- 10: spinosaurus --------------------------------------------------------
  LessonDraft(
    name: 'spinosaurus_01',
    difficulty: 5,
    titleTr: 'Spinozor',
    titleEn: 'Spinosaurus',
    skills: ['oval', 'arc', 'line'],
    preset: AnimPreset.walk,
    regions: [
      box('leg_back', 340, 600, 460, 800, RegionMotion.swing, [400, 625]),
      box('leg_front', 460, 590, 580, 800, RegionMotion.swing, [520, 615]),
      box('tail', 50, 520, 300, 700, RegionMotion.swing, [300, 595]),
    ],
    steps: (s) {
      const cx = 460.0, cy = 560.0, rx = 175.0, ry = 95.0, tilt = -12.0;
      final body = tilted(cx, cy, rx, ry, tilt);
      Pt b(double t) => tiltedAt(cx, cy, rx, ry, tilt, t);
      final s0 = b(218);
      final s1 = b(318);
      final sail = curve([
        xy(s0),
        [s0.x + 25, s0.y - 120],
        [(s0.x + s1.x) / 2, 300],
        [s1.x - 25, s1.y - 120],
        xy(s1),
      ]);
      s
        ..draw(_groundTr, _groundEn, [ground(800)])
        ..draw(
          'Uzun bir oval çiz: spinozorun gövdesi.',
          'Draw a long oval: the spinosaurus\'s body.',
          [line(body)],
        )
        ..draw(
          'Sırtına kocaman bir yelken çiz: yarım daire gibi.',
          'Draw a huge sail on its back, like half a circle.',
          [line(sail)],
        )
        ..draw(
          'Yelkenin içine yukarı uzanan çizgiler çiz.',
          'Draw lines going up inside the sail.',
          [
            for (final f in [0.2, 0.35, 0.5, 0.65, 0.8])
              () {
                final x = s0.x + (s1.x - s0.x) * f;
                return line(
                  pts([
                    [x, edgeY(body, x, top: true)],
                    [x, edgeY(sail, x, top: true) + 18],
                  ]),
                  width: 6,
                );
              }(),
          ],
        )
        ..draw(
          'Öne doğru uzun, ince bir kafa çiz: timsahınki gibi.',
          'Draw a long, thin head at the front, like a crocodile\'s.',
          [
            line(
              curve([
                xy(b(322)),
                [640, 430],
                [705, 405],
                [860, 420],
                [874, 452],
                [760, 470],
                [690, 492],
                xy(b(14)),
              ]),
            ),
          ],
        )
        ..draw(
          'Arkasına uzun bir kuyruk çiz.',
          'Draw a long tail at the back.',
          [
            line(
              curve([
                xy(b(196)),
                [190, 590],
                [68, 642],
                [190, 642],
                xy(b(164)),
              ]),
            ),
          ],
        )
        ..draw(
          'Gövdenin altına iki güçlü bacak çiz.',
          'Draw two strong legs under the body.',
          [
            for (final x in [400.0, 520.0])
              line(legUnder(body, x, 792, 40)),
          ],
        )
        ..draw(
          'Gövdenin önüne minik bir kol çiz.',
          'Draw a tiny arm at the front of the body.',
          [
            line(
              curve([
                xy(b(24)),
                [672, 588],
                [686, 615],
                [660, 622],
                xy(b(42)),
              ]),
              width: 7,
            ),
          ],
        )
        ..draw(
          'Bir göz, bir burun deliği ve uzun bir ağız çiz.',
          'Draw an eye, a nostril and a long mouth.',
          [
            ...eye(700, 440, 12, dx: 3),
            line(circle(842, 430, 4), width: 6),
            line(
              curve([
                [868, 452],
                [780, 458],
                [722, 456],
              ]),
              width: 6,
            ),
          ],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Yelkenini renkli desenlerle süsle.',
          'Your turn! Decorate the sail with colourful patterns.',
        );
    },
  ),
];

void main(List<String> args) => writeDrafts(
  args,
  pathId: 'dinosaurs',
  scene: 'valley',
  drafts: drafts,
  title: const {'tr': 'Dinozorlar', 'en': 'Dinosaurs'},
  order: 5,
);
