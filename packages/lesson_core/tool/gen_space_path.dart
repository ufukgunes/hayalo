// Generates first drafts of the space path lessons (SPEC Faz 7, a monthly
// pack) from simple geometric parts (tool/src/draft_kit.dart,
// tool/src/figure_kit.dart). The drafts are meant to be opened and refined
// in Studio; once a lesson has been edited there, do not regenerate it.
//
// Existing lesson folders are left alone unless `--force` is given.
//
// Run from the repo root with Flutter's Dart:
//   dart run packages/lesson_core/tool/gen_space_path.dart [--force]
import 'dart:math' as math;

import 'package:lesson_core/lesson_core.dart';

import 'src/draft_kit.dart';
import 'src/figure_kit.dart';

/// The part of a tilted ring a child can see: all of it but the stretch
/// that passes behind the planet (inside its disc, on the far side).
List<Pt> visibleRing(
  double cx,
  double cy,
  double rx,
  double ry,
  double tilt,
  Pt planet,
  double radius,
) {
  bool hidden(int t) {
    final p = tiltedAt(cx, cy, rx, ry, tilt, t.toDouble());
    final inside =
        math.pow(p.x - planet.x, 2) + math.pow(p.y - planet.y, 2) <
        radius * radius;
    return inside && math.sin(rad(t.toDouble())) < 0;
  }

  // Start right after the hidden stretch and go round to where it begins.
  var start = 0;
  while (!hidden(start)) {
    start++;
  }
  while (hidden(start)) {
    start++;
  }
  final out = <Pt>[];
  for (var t = start; !hidden(t); t += 2) {
    out.add(tiltedAt(cx, cy, rx, ry, tilt, t.toDouble()));
  }
  return out;
}

const _twoEyesTr = 'Ortasına iki göz ve bir gülümseme çiz.';
const _twoEyesEn = 'Draw two eyes and a smile in the middle.';

final List<LessonDraft> drafts = [
  // --- 1: star ----------------------------------------------------------------
  LessonDraft(
    name: 'star_01',
    difficulty: 1,
    titleTr: 'Yıldız',
    titleEn: 'Star',
    skills: ['star', 'symmetry', 'circle'],
    preset: AnimPreset.spin,
    steps: (s) {
      // From the left arm over the top to the right arm, then the legs.
      final c = starCorners(500, 520, 290, 125, first: 198);
      s
        ..draw(plusTr, plusEn, plus(500, 520))
        ..draw(
          'Yıldızın üst ucunu ve iki kolunu çiz.',
          'Draw the top point and the two arms of the star.',
          [line(straight(c.sublist(0, 5)))],
        )
        ..draw(
          'Altına iki bacak çizerek yıldızı tamamla.',
          'Finish the star with two legs at the bottom.',
          [line(straight(c.sublist(4)))],
        )
        ..draw(_twoEyesTr, _twoEyesEn, [
          ...eye(455, 505, 22),
          ...eye(545, 505, 22),
          smile(500, 548, 48, 30),
        ])
        ..draw(
          'Yanaklarına iki küçük daire çiz.',
          'Draw two little circles on its cheeks.',
          [
            line(circle(418, 562, 16), width: 6),
            line(circle(582, 562, 16), width: 6),
          ],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Yıldızının etrafına küçük parıltılar çiz.',
          'Your turn! Draw little sparkles around your star.',
        );
    },
  ),

  // --- 2: moon ----------------------------------------------------------------
  LessonDraft(
    name: 'moon_01',
    difficulty: 1,
    titleTr: 'Ay',
    titleEn: 'Moon',
    skills: ['circle', 'arc', 'curve'],
    preset: AnimPreset.wiggle,
    steps: (s) {
      final outer = arc(500, 500, 270, 270, 62, 298);
      s
        ..draw('Hafifçe büyük bir daire çiz.', 'Lightly draw a big circle.', [
          guide(circle(500, 500, 270)),
        ])
        ..draw(
          'Dairenin sol kenarı boyunca koyu bir yay çiz.',
          'Draw a dark curve along the left side of the circle.',
          [line(outer)],
        )
        ..draw(
          'Ayı, içeri doğru kıvrılan ikinci bir çizgiyle kapat: hilal oldu!',
          'Close the moon with a second line curving inward: a crescent!',
          [
            line(
              curve([
                xy(outer.last),
                [520, 330],
                [468, 500],
                [520, 670],
                xy(outer.first),
              ]),
            ),
          ],
        )
        ..draw(
          'Uykulu bir göz ve bir gülümseme çiz.',
          'Draw a sleepy eye and a smile.',
          [
            line(arc(392, 440, 30, 18, 20, 160), width: 7),
            smile(382, 552, 38, 26),
          ],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Ayın etrafına yıldızlar çiz.',
          'Your turn! Draw stars around the moon.',
        );
    },
  ),

  // --- 3: earth ---------------------------------------------------------------
  LessonDraft(
    name: 'earth_01',
    difficulty: 1,
    titleTr: 'Dünya',
    titleEn: 'Earth',
    skills: ['circle', 'curve'],
    preset: AnimPreset.spin,
    steps: (s) {
      s
        ..draw(plusTr, plusEn, plus(500, 500))
        ..draw(
          'Kocaman bir daire çiz: Dünya.',
          'Draw a huge circle: the Earth.',
          [line(circle(500, 500, 250))],
        )
        ..draw(
          'İçine üç kıvrımlı kara parçası çiz.',
          'Draw three wiggly pieces of land inside.',
          [
            for (final land in [
              [
                [330, 330],
                [402, 298],
                [442, 350],
                [410, 402],
                [350, 410],
                [312, 380],
              ],
              [
                [620, 330],
                [688, 368],
                [708, 448],
                [660, 482],
                [620, 432],
                [600, 380],
              ],
              [
                [400, 640],
                [480, 622],
                [560, 650],
                [598, 698],
                [520, 716],
                [432, 700],
              ],
            ])
              line(curve(land, closed: true), width: 7),
          ],
        )
        ..draw(_twoEyesTr, _twoEyesEn, [
          ...eye(450, 480, 20),
          ...eye(550, 480, 20),
          smile(500, 520, 45, 28),
        ])
        ..erase()
        ..free(
          'Şimdi sıra sende! Dünya\'nın etrafına bulutlar ve küçük bir ay '
              'çiz.',
          'Your turn! Draw clouds and a little moon around the Earth.',
        );
    },
  ),

  // --- 4: alien ---------------------------------------------------------------
  LessonDraft(
    name: 'alien_01',
    difficulty: 2,
    titleTr: 'Uzaylı',
    titleEn: 'Alien',
    skills: ['oval', 'circle', 'curve'],
    preset: AnimPreset.hop,
    steps: (s) {
      final body = curve([
        [500, 300],
        [600, 330],
        [650, 450],
        [675, 610],
        [615, 715],
        [385, 715],
        [325, 610],
        [350, 450],
        [400, 330],
      ], closed: true);
      final arm = curve([
        [331, 560],
        [270, 582],
        [236, 622],
        [252, 652],
        [292, 632],
        [328, 614],
      ]);
      s
        ..draw(groundTr, groundEn, [ground(790)])
        ..draw(
          'Armut gibi büyük bir gövde çiz.',
          'Draw a big body shaped like a pear.',
          [line(body)],
        )
        ..draw(
          'Tepesine ucu yuvarlak iki anten çiz.',
          'Draw two antennae with round tips on top.',
          [
            line(
              pts([
                [455, 312],
                [415, 208],
              ]),
              width: 7,
            ),
            line(circle(410, 192, 18), width: 7),
            line(
              pts([
                [545, 312],
                [585, 208],
              ]),
              width: 7,
            ),
            line(circle(590, 192, 18), width: 7),
          ],
        )
        ..draw(
          'Ortasına kocaman tek bir göz çiz.',
          'Draw one huge eye in the middle.',
          [
            line(circle(500, 450, 62), width: 7),
            line(circle(508, 462, 26), width: 7),
          ],
        )
        ..draw(
          'Altına kocaman bir gülümseme çiz.',
          'Draw a huge smile under it.',
          [line(arc(500, 568, 80, 45, 20, 160), width: 7)],
        )
        ..draw(
          'İki yana kısa kollar çiz.',
          'Draw short arms on both sides.',
          [line(arm), line(mirrorX(arm))],
        )
        ..draw(
          'Altına iki kısa bacak çiz.',
          'Draw two short legs underneath.',
          [
            for (final x in [430.0, 570.0])
              line(legUnder(body, x, 785, 32)),
          ],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Uzaylına benekler ya da desenler çiz.',
          'Your turn! Give your alien spots or patterns.',
        );
    },
  ),

  // --- 5: UFO -----------------------------------------------------------------
  LessonDraft(
    name: 'ufo_01',
    difficulty: 2,
    titleTr: 'Uçan Daire',
    titleEn: 'UFO',
    skills: ['oval', 'arc', 'circle'],
    preset: AnimPreset.fly,
    amplitude: 0.06,
    steps: (s) {
      s
        ..draw(acrossTr, acrossEn, [
          guide(
            pts([
              [150, 560],
              [850, 560],
            ]),
          ),
        ])
        ..draw(
          'Çizginin üstüne yassı, geniş bir oval çiz.',
          'Draw a flat, wide oval on the line.',
          [line(ellipse(500, 560, 300, 80))],
        )
        ..draw(
          'Üstüne yarım daire şeklinde bir kubbe çiz.',
          'Draw a dome like half a circle on top.',
          [line(arc(500, 497, 150, 140, 180, 360))],
        )
        ..draw(
          'Gövdeye sıra sıra yuvarlak ışıklar çiz.',
          'Draw a row of round lights on it.',
          [
            for (final x in [330.0, 415.0, 500.0, 585.0, 670.0])
              line(circle(x, 578, 18), width: 6),
          ],
        )
        ..draw(
          'Kubbenin içine minik bir yüz çiz.',
          'Draw a tiny face inside the dome.',
          [...eye(470, 440, 13), ...eye(530, 440, 13), smile(500, 462, 24, 14)],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Uçan dairenin altına bir ışık huzmesi çiz.',
          'Your turn! Draw a beam of light under your UFO.',
        );
    },
  ),

  // --- 6: comet ---------------------------------------------------------------
  LessonDraft(
    name: 'comet_01',
    difficulty: 2,
    titleTr: 'Kuyruklu Yıldız',
    titleEn: 'Comet',
    skills: ['circle', 'curve', 'wavy_line'],
    preset: AnimPreset.fly,
    steps: (s) {
      s
        ..draw(
          'Hafifçe çapraz bir çizgi çiz: kuyruklu yıldızın yolu.',
          'Lightly draw a slanted line: the comet\'s path.',
          [
            guide(
              pts([
                [180, 740],
                [700, 330],
              ]),
            ),
          ],
        )
        ..draw(
          'Çizginin üst ucuna bir daire çiz.',
          'Draw a circle at the top end of the line.',
          [line(circle(660, 370, 95))],
        )
        ..draw(
          'Arkasına geniş, sivri bir kuyruk çiz.',
          'Draw a wide, pointy tail behind it.',
          [
            line(
              curve([
                xy(on(660, 370, 95, 95, 196)),
                [430, 385],
                [290, 480],
                [150, 730],
                [330, 690],
                [500, 600],
                xy(on(660, 370, 95, 95, 96)),
              ]),
            ),
          ],
        )
        ..draw(
          'Kuyruğun içine iki kıvrımlı çizgi çiz.',
          'Draw two curvy lines inside the tail.',
          [
            line(
              curve([
                [560, 410],
                [420, 470],
                [270, 600],
              ]),
              width: 6,
            ),
            line(
              curve([
                [600, 470],
                [460, 560],
                [300, 660],
              ]),
              width: 6,
            ),
          ],
        )
        ..draw(
          'Daireye iki göz ve bir gülümseme çiz.',
          'Give the circle two eyes and a smile.',
          [...eye(632, 352, 15), ...eye(690, 352, 15), smile(662, 392, 32, 20)],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Etrafına küçük yıldızlar çiz.',
          'Your turn! Draw little stars around it.',
        );
    },
  ),

  // --- 7: ringed planet -------------------------------------------------------
  LessonDraft(
    name: 'saturn_01',
    difficulty: 3,
    titleTr: 'Halkalı Gezegen',
    titleEn: 'Ringed Planet',
    skills: ['circle', 'oval', 'arc'],
    preset: AnimPreset.wiggle,
    steps: (s) {
      const planet = Pt(500, 480);
      s
        ..draw(plusTr, plusEn, plus(500, 500))
        ..draw(
          'Büyük bir daire çiz: gezegen.',
          'Draw a big circle: the planet.',
          [line(circle(planet.x, planet.y, 190))],
        )
        ..draw(
          'Önünden geçen yassı bir halka çiz; gezegenin arkasında kalan '
              'kısmını çizme.',
          'Draw a flat ring going round the front; leave out the part '
              'behind the planet.',
          [line(visibleRing(500, 505, 340, 88, -12, planet, 190))],
        )
        ..draw(
          'Halkanın içine ikinci bir çizgi çiz.',
          'Draw a second line inside the ring.',
          [line(visibleRing(500, 505, 290, 64, -12, planet, 190), width: 6)],
        )
        ..draw(
          'Gezegene iki göz ve bir gülümseme çiz.',
          'Give the planet two eyes and a smile.',
          [...eye(450, 415, 18), ...eye(550, 415, 18), smile(500, 448, 38, 24)],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Gezegenine renkli çizgiler çiz.',
          'Your turn! Draw colourful stripes on your planet.',
        );
    },
  ),

  // --- 8: satellite -----------------------------------------------------------
  LessonDraft(
    name: 'satellite_01',
    difficulty: 3,
    titleTr: 'Uydu',
    titleEn: 'Satellite',
    skills: ['square', 'line', 'symmetry'],
    preset: AnimPreset.spin,
    steps: (s) {
      List<Stroke> grid(double x0, double x1) => [
        for (final x in [x0 + (x1 - x0) / 3, x0 + 2 * (x1 - x0) / 3])
          line(
            pts([
              [x, 440],
              [x, 560],
            ]),
            width: 6,
          ),
        line(
          pts([
            [x0, 500],
            [x1, 500],
          ]),
          width: 6,
        ),
      ];
      s
        ..draw(plusTr, plusEn, plus(500, 500))
        ..draw(
          'Ortaya bir kare çiz: uydunun gövdesi.',
          'Draw a square in the middle: the satellite\'s body.',
          [line(rect(420, 420, 580, 580))],
        )
        ..draw(
          'İki yana birer uzun dikdörtgen çiz: güneş panelleri.',
          'Draw a long rectangle on each side: the solar panels.',
          [line(rect(150, 440, 360, 560)), line(rect(640, 440, 850, 560))],
        )
        ..draw(
          'Panelleri gövdeye ikişer kısa çizgiyle bağla.',
          'Join each panel to the body with two short lines.',
          [
            for (final y in [470.0, 530.0]) ...[
              line(
                pts([
                  [360, y],
                  [420, y],
                ]),
              ),
              line(
                pts([
                  [580, y],
                  [640, y],
                ]),
              ),
            ],
          ],
        )
        ..draw(
          'Panellerin içine çizgiler çizerek küçük kareler yap.',
          'Draw lines inside the panels to make little squares.',
          [...grid(150, 360), ...grid(640, 850)],
        )
        ..draw(
          'Tepesine ucu yuvarlak bir anten çiz.',
          'Draw an antenna with a round tip on top.',
          [
            line(
              pts([
                [500, 420],
                [500, 345],
              ]),
              width: 7,
            ),
            line(circle(500, 328, 18), width: 7),
          ],
        )
        ..draw(
          'Gövdeye iki göz ve bir gülümseme çiz.',
          'Give the body two eyes and a smile.',
          [...eye(470, 485, 14), ...eye(530, 485, 14), smile(500, 520, 30, 18)],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Uydunun etrafına yıldızlar ve gezegenler çiz.',
          'Your turn! Draw stars and planets around the satellite.',
        );
    },
  ),

  // --- 9: moon rover ----------------------------------------------------------
  LessonDraft(
    name: 'rover_01',
    difficulty: 3,
    titleTr: 'Ay Aracı',
    titleEn: 'Moon Rover',
    skills: ['square', 'circle', 'line'],
    preset: AnimPreset.walk,
    steps: (s) {
      const wheels = [365.0, 500.0, 635.0];
      s
        ..draw(groundTr, groundEn, [ground(704)])
        ..draw(
          'Uzun, köşeleri yuvarlak bir dikdörtgen çiz: aracın gövdesi.',
          'Draw a long rectangle with round corners: the rover\'s body.',
          [line(roundedRect(290, 440, 710, 585, 30))],
        )
        ..draw(
          'Altına üç tekerlek çiz.',
          'Draw three wheels underneath.',
          [for (final x in wheels) line(circle(x, 640, 62, start: 270))],
        )
        ..draw(
          'Tekerleklerin ortasına küçük daireler çiz.',
          'Draw little circles in the middle of the wheels.',
          [for (final x in wheels) line(circle(x, 640, 20), width: 6)],
        )
        ..draw(
          'Gövdenin üstüne iki çizgiyle bir boyun çiz.',
          'Draw a neck on top of the body with two lines.',
          [
            for (final x in [472.0, 528.0])
              line(
                pts([
                  [x, 440],
                  [x, 362],
                ]),
              ),
          ],
        )
        ..draw(
          'Boynun üstüne iki büyük gözlü bir kafa çiz.',
          'Draw a head with two big eyes on top of the neck.',
          [
            line(roundedRect(395, 265, 605, 365, 30)),
            ...eye(452, 315, 26, dx: 4),
            ...eye(548, 315, 26, dx: 4),
          ],
        )
        ..draw(
          'Arkasına ucu yuvarlak bir anten çiz.',
          'Draw an antenna with a round tip at the back.',
          [
            line(
              pts([
                [322, 440],
                [300, 338],
              ]),
              width: 7,
            ),
            line(circle(296, 322, 16), width: 7),
          ],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Aracın etrafına kraterler ve kayalar çiz.',
          'Your turn! Draw craters and rocks around the rover.',
        );
    },
  ),

  // --- 10: astronaut ----------------------------------------------------------
  LessonDraft(
    name: 'astronaut_01',
    difficulty: 4,
    titleTr: 'Astronot',
    titleEn: 'Astronaut',
    skills: ['circle', 'square', 'curve'],
    preset: AnimPreset.fly,
    regions: [
      box('arm_left', 200, 440, 376, 640, RegionMotion.swing, [376, 488]),
      box('arm_right', 624, 290, 800, 540, RegionMotion.swing, [624, 488]),
    ],
    steps: (s) {
      final body = roundedRect(375, 425, 625, 680, 40);
      final left = band([
        [382, 490],
        [322, 515],
        [280, 556],
      ], 32);
      final right = band([
        [618, 490],
        [690, 452],
        [738, 384],
      ], 32);
      s
        ..draw(middleTr, middleEn, [middle(y0: 150, y1: 850)])
        ..draw(
          'Üst tarafa kocaman bir daire çiz: kask.',
          'Draw a huge circle near the top: the helmet.',
          [line(circle(500, 300, 135, start: 90))],
        )
        ..draw(
          'Kaskın içine köşeleri yuvarlak bir cam çiz.',
          'Draw a window with round corners inside the helmet.',
          [line(roundedRect(405, 245, 595, 365, 45))],
        )
        ..draw(
          'Kaskın altına köşeleri yuvarlak bir gövde çiz.',
          'Draw a body with round corners under the helmet.',
          [line(body)],
        )
        ..draw(
          'İki yana kalın kollar çiz; biri el sallasın.',
          'Draw two thick arms; one of them waves.',
          [line(left), line(right)],
        )
        ..draw(
          'Kolların ucuna yuvarlak eldivenler çiz.',
          'Draw round gloves at the ends of the arms.',
          [line(circle(268, 574, 36)), line(circle(750, 362, 36))],
        )
        ..draw(
          'Gövdenin altına iki kalın bacak çiz.',
          'Draw two thick legs under the body.',
          [
            for (final x in [445.0, 555.0])
              line(legUnder(body, x, 840, 44)),
          ],
        )
        ..draw(
          'Göğsüne düğmeli küçük bir kutu çiz.',
          'Draw a little box with buttons on its chest.',
          [
            line(rect(450, 480, 550, 550), width: 6),
            for (final x in [475.0, 500.0, 525.0])
              line(circle(x, 515, 8), width: 5),
          ],
        )
        ..draw(
          'Camın içine iki göz ve bir gülümseme çiz.',
          'Draw two eyes and a smile inside the window.',
          [...eye(465, 295, 14), ...eye(535, 295, 14), smile(500, 322, 30, 18)],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Astronotunun yanına bir bayrak ya da bir '
              'yıldız çiz.',
          'Your turn! Draw a flag or a star next to your astronaut.',
        );
    },
  ),
];

void main(List<String> args) => writeDrafts(
  args,
  pathId: 'space',
  scene: 'space',
  drafts: drafts,
  title: const {'tr': 'Uzay', 'en': 'Space'},
  order: 6,
  // A month after the dinosaurs (the launch pack).
  from: '2027-01-15',
);
