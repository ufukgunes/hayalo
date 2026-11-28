// Generates first drafts of the sea path lessons (SPEC Faz 6) from simple
// geometric parts (tool/src/draft_kit.dart). The drafts are meant to be
// opened and refined in Studio; once a lesson has been edited there, do not
// regenerate it.
//
// Existing lesson folders are left alone unless `--force` is given.
//
// Run from the repo root with Flutter's Dart:
//   dart run packages/lesson_core/tool/gen_sea_path.dart [--force]
import 'dart:math' as math;

import 'package:lesson_core/lesson_core.dart';

import 'src/draft_kit.dart';

// --- the lessons ------------------------------------------------------------

final List<LessonDraft> drafts = [
  LessonDraft(
    name: 'starfish_01',
    difficulty: 1,
    titleTr: 'Denizyıldızı',
    titleEn: 'Starfish',
    skills: ['star', 'symmetry', 'pattern'],
    preset: AnimPreset.wiggle,
    steps: (s) {
      final star = curve([
        for (var k = 0; k < 10; k++)
          [
            500 + (k.isEven ? 290 : 135) * math.cos(rad(-90 + k * 36.0)),
            520 + (k.isEven ? 290 : 135) * math.sin(rad(-90 + k * 36.0)),
          ],
      ], closed: true);
      s
        ..draw(
          'Hafifçe büyük bir daire çiz. Denizyıldızı bu dairenin içine sığacak.',
          'Lightly draw a big circle. Your starfish will fit inside it.',
          [guide(circle(500, 520, 290, start: 270))],
        )
        ..draw(
          'Daireye değen beş kollu tombul bir yıldız çiz. Kolların uçları yuvarlak olsun.',
          'Draw a chubby star with five arms that touch the circle. Make the tips round.',
          [line(star)],
        )
        ..draw(
          'Ortaya iki göz çiz: iki küçük daire, içlerine birer nokta.',
          'Draw two eyes in the middle: two small circles with a dot in each.',
          [
            line(circle(460, 480, 24), width: 6),
            line(circle(540, 480, 24), width: 6),
            line(circle(463, 484, 7), width: 6),
            line(circle(543, 484, 7), width: 6),
          ],
        )
        ..draw(
          'Gözlerin altına gülümseyen bir ağız çiz.',
          'Draw a smiling mouth under the eyes.',
          [line(arc(500, 530, 45, 30, 20, 160), width: 6)],
        )
        ..erase()
        ..draw(
          'Her kolun üstüne küçük bir daire çiz.',
          'Draw a little circle on each arm.',
          [
            for (var k = 0; k < 5; k++)
              line(
                circle(
                  500 + 200 * math.cos(rad(-90 + k * 72.0)),
                  520 + 200 * math.sin(rad(-90 + k * 72.0)),
                  16,
                ),
                width: 6,
              ),
          ],
        )
        ..free(
          'Şimdi sıra sende! Denizyıldızını noktalar ve çizgilerle süsle.',
          'Your turn! Decorate your starfish with dots and lines.',
        );
    },
  ),
  LessonDraft(
    name: 'shell_01',
    difficulty: 1,
    titleTr: 'Deniz Kabuğu',
    titleEn: 'Seashell',
    skills: ['lines', 'arc', 'pattern'],
    preset: AnimPreset.wiggle,
    steps: (s) {
      // Five bumps along the top arc, from 195 to 345 degrees.
      const a0 = 195.0;
      const a1 = 345.0;
      final top = <Pt>[];
      for (var i = 0; i <= 50; i++) {
        final a = a0 + (a1 - a0) * i / 50;
        final r = 290 + 28 * math.sin(math.pi * ((i % 10) / 10)).abs();
        top.add(Pt(500 + r * math.cos(rad(a)), 600 + r * math.sin(rad(a))));
      }
      final left = top.first;
      final right = top.last;
      s
        ..draw(
          'Kâğıdın ortasından yukarıdan aşağıya hafif bir çizgi çiz.',
          'Lightly draw a line down the middle of the paper.',
          [
            guide(
              pts([
                [500, 250],
                [500, 800],
              ]),
            ),
          ],
        )
        ..draw(
          'Aşağıda birleşen iki eğik çizgi çiz, bir V harfi gibi.',
          'Draw two slanted lines that meet at the bottom, like a letter V.',
          [
            line([left, const Pt(500, 760), right]),
          ],
        )
        ..draw(
          "V'nin iki ucunu tepeden dalgalı bir kubbeyle birleştir.",
          'Join the two tips of the V with a wavy dome over the top.',
          [line(top)],
        )
        ..draw(
          'Alttaki noktadan dalgaların arasına doğru çizgiler çiz.',
          'Draw lines from the bottom point up to where the waves meet.',
          [
            for (var i = 1; i < 5; i++)
              line([
                const Pt(500, 745),
                Pt(
                  500 + 270 * math.cos(rad(a0 + (a1 - a0) * i / 5)),
                  600 + 270 * math.sin(rad(a0 + (a1 - a0) * i / 5)),
                ),
              ], width: 6),
          ],
        )
        ..draw(
          'En alta kabuğun küçük kulaklarını çiz.',
          'Draw the little ears of the shell at the very bottom.',
          [
            line(
              pts([
                [445, 735],
                [420, 810],
                [580, 810],
                [555, 735],
              ]),
            ),
          ],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Kabuğunu çizgiler ve noktalarla süsle.',
          'Your turn! Decorate your shell with stripes and dots.',
        );
    },
  ),
  LessonDraft(
    name: 'jellyfish_01',
    difficulty: 2,
    titleTr: 'Denizanası',
    titleEn: 'Jellyfish',
    skills: ['arc', 'wavy_line'],
    preset: AnimPreset.fly,
    regions: [
      region(
        'tentacles',
        [
          [250, 445],
          [750, 445],
          [750, 800],
          [250, 800],
        ],
        RegionMotion.swing,
        [500, 445],
      ),
    ],
    steps: (s) {
      // Bottom edge: four little scallops hanging down.
      final bottom = <Pt>[];
      for (var i = 0; i <= 40; i++) {
        final t = i / 40;
        bottom.add(
          Pt(270 + 460 * t, 420 + 32 * math.sin(math.pi * 4 * t).abs()),
        );
      }
      s
        ..draw(
          'Kâğıdın ortasına hafifçe yatay bir çizgi çiz.',
          'Lightly draw a line across the middle of the paper.',
          [
            guide(
              pts([
                [240, 420],
                [760, 420],
              ]),
            ),
          ],
        )
        ..draw(
          'Çizginin üstüne büyük bir kubbe çiz, şemsiye gibi.',
          'Draw a big dome on the line, like an umbrella.',
          [line(arc(500, 420, 230, 210, 180, 360))],
        )
        ..draw(
          'Kubbenin altını dört küçük dalgayla kapat.',
          'Close the bottom of the dome with four little waves.',
          [line(bottom)],
        )
        ..draw(
          'Aşağıya doğru dört uzun, kıvrık dokunaç çiz.',
          'Draw four long, wiggly tentacles hanging down.',
          [
            for (final x in [330.0, 440.0, 560.0, 670.0])
              line(
                wavyLine(Pt(x, 452), Pt(x + (x < 500 ? -20 : 20), 770), 18, 3),
                width: 7,
              ),
          ],
        )
        ..draw(
          'Kubbeye iki göz ve gülümseyen bir ağız çiz.',
          'Draw two eyes and a smiling mouth on the dome.',
          [
            line(ellipse(445, 330, 14, 20), width: 6),
            line(ellipse(555, 330, 14, 20), width: 6),
            line(arc(500, 365, 40, 25, 20, 160), width: 6),
          ],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Denizanasını benekler ve kabarcıklarla süsle.',
          'Your turn! Decorate your jellyfish with spots and bubbles.',
        );
    },
  ),
  LessonDraft(
    name: 'pufferfish_01',
    difficulty: 2,
    titleTr: 'Balon Balığı',
    titleEn: 'Pufferfish',
    skills: ['circle', 'triangle', 'pattern'],
    preset: AnimPreset.swim,
    regions: [
      region(
        'tail',
        [
          [665, 400],
          [790, 400],
          [790, 600],
          [665, 600],
        ],
        RegionMotion.flap,
        [668, 500],
      ),
    ],
    steps: (s) {
      List<Pt> spike(double a) => [
        Pt(470 + 200 * math.cos(rad(a - 7)), 500 + 200 * math.sin(rad(a - 7))),
        Pt(470 + 250 * math.cos(rad(a)), 500 + 250 * math.sin(rad(a))),
        Pt(470 + 200 * math.cos(rad(a + 7)), 500 + 200 * math.sin(rad(a + 7))),
      ];
      s
        ..draw(
          'Kâğıdın ortasına hafifçe yatay bir çizgi çiz.',
          'Lightly draw a line across the middle of the paper.',
          [
            guide(
              pts([
                [240, 500],
                [790, 500],
              ]),
            ),
          ],
        )
        ..draw(
          'Çizginin üstüne kocaman, yuvarlak bir daire çiz. Balığın şişmiş gövdesi bu.',
          "Draw a big round circle on the line. That's the fish's puffed-up body.",
          [line(circle(470, 500, 200, start: 0))],
        )
        ..draw(
          'Sağ tarafa küçük bir kuyruk ekle.',
          'Add a small tail on the right.',
          [
            line(
              pts([
                [668, 500],
                [770, 420],
                [748, 500],
                [770, 580],
                [668, 500],
              ]),
            ),
          ],
        )
        ..draw(
          'Dairenin çevresine küçük sivri dikenler çiz.',
          'Draw small pointy spikes around the circle.',
          [
            for (final a in [200.0, 240, 280, 320, 40, 80, 120, 160])
              line(spike(a.toDouble()), width: 6),
          ],
        )
        ..draw(
          'Büyük bir göz ve yuvarlak küçük bir ağız çiz.',
          'Draw a big eye and a small round mouth.',
          [
            line(circle(390, 450, 36), width: 6),
            line(circle(398, 455, 12), width: 6),
            line(circle(300, 520, 16), width: 6),
          ],
        )
        ..draw(
          'Gövdenin ortasına küçük bir yüzgeç çiz.',
          'Draw a little fin in the middle of the body.',
          [
            line(
              curve([
                [465, 525],
                [535, 500],
                [550, 540],
                [535, 580],
                [465, 555],
              ]),
              width: 6,
            ),
          ],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Balon balığını benekler ve çizgilerle süsle.',
          'Your turn! Decorate your pufferfish with spots and stripes.',
        );
    },
  ),
  LessonDraft(
    name: 'crab_01',
    difficulty: 2,
    titleTr: 'Yengeç',
    titleEn: 'Crab',
    skills: ['oval', 'lines', 'symmetry'],
    preset: AnimPreset.walk,
    regions: [
      region(
        'legs_left',
        [
          [180, 590],
          [430, 590],
          [430, 820],
          [180, 820],
        ],
        RegionMotion.swing,
        [390, 620],
      ),
      region(
        'legs_right',
        [
          [570, 590],
          [820, 590],
          [820, 820],
          [570, 820],
        ],
        RegionMotion.swing,
        [610, 620],
      ),
    ],
    steps: (s) {
      // Pincer: a round claw with its mouth open upward.
      List<Pt> claw(double cx, double cy) => [
        Pt(cx, cy),
        ...arc(cx, cy, 62, 62, 300, 600),
        Pt(cx, cy),
      ];
      final legs = [
        pts([
          [320, 600],
          [230, 625],
          [200, 695],
        ]),
        pts([
          [350, 640],
          [270, 685],
          [255, 755],
        ]),
        pts([
          [400, 672],
          [345, 725],
          [340, 795],
        ]),
      ];
      s
        ..draw(
          'Kâğıdın ortasına hafifçe yatay bir çizgi çiz.',
          'Lightly draw a line across the middle of the paper.',
          [
            guide(
              pts([
                [260, 560],
                [740, 560],
              ]),
            ),
          ],
        )
        ..draw(
          'Çizginin üstüne yayvan bir oval çiz. Yengecin gövdesi bu.',
          "Draw a wide oval on the line. That's the crab's body.",
          [line(ellipse(500, 560, 210, 130))],
        )
        ..draw(
          'Üste iki kısa sap çiz, uçlarına birer göz koy.',
          'Draw two short stalks on top with an eye at each end.',
          [
            line(
              pts([
                [455, 435],
                [440, 355],
              ]),
              width: 7,
            ),
            line(
              pts([
                [545, 435],
                [560, 355],
              ]),
              width: 7,
            ),
            line(circle(440, 328, 28), width: 6),
            line(circle(560, 328, 28), width: 6),
            line(circle(443, 332, 8), width: 6),
            line(circle(563, 332, 8), width: 6),
          ],
        )
        ..draw(
          'İki yana kollar ve büyük, ağzı açık kıskaçlar çiz.',
          'Draw arms on both sides with big open claws.',
          [
            line(
              pts([
                [300, 520],
                [235, 445],
              ]),
            ),
            line(
              pts([
                [700, 520],
                [765, 445],
              ]),
            ),
            line(claw(210, 390)),
            line(mirrorX(claw(210, 390))),
          ],
        )
        ..draw(
          'Her iki yana üçer bacak çiz.',
          'Draw three legs on each side.',
          [
            for (final l in legs) line(l, width: 7),
            for (final l in legs) line(mirrorX(l), width: 7),
          ],
        )
        ..draw(
          'Gövdeye gülümseyen bir ağız çiz.',
          'Draw a smiling mouth on the body.',
          [line(arc(500, 575, 50, 32, 20, 160), width: 6)],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Yengecin kabuğunu noktalarla süsle.',
          "Your turn! Decorate the crab's shell with dots.",
        );
    },
  ),
  LessonDraft(
    name: 'octopus_01',
    difficulty: 3,
    titleTr: 'Ahtapot',
    titleEn: 'Octopus',
    skills: ['oval', 'wavy_line', 'curl'],
    preset: AnimPreset.wiggle,
    regions: [
      region(
        'arms',
        [
          [290, 505],
          [710, 505],
          [730, 820],
          [270, 820],
        ],
        RegionMotion.swing,
        [500, 505],
      ),
    ],
    steps: (s) {
      const left = 335.0;
      const right = 665.0;
      const w = (right - left) / 5;
      List<Pt> arm(int i) {
        final x0 = left + i * w;
        final len = [230.0, 270, 300, 270, 230][i].toDouble();
        final sway = (i.isEven ? 1 : -1) * 22.0;
        double off(double t) => sway * t * math.sin(math.pi * t * 1.5);
        final down = [
          for (var k = 0; k <= 10; k++)
            Pt(x0 + w * 0.2 * k / 10 + off(k / 10), 500 + len * k / 10),
        ];
        final up = [
          for (var k = 10; k >= 0; k--)
            Pt(x0 + w - w * 0.2 * k / 10 + off(k / 10), 500 + len * k / 10),
        ];
        // Round tip: from the left edge (180°) under the tip (90°) to the
        // right edge (0°).
        final tip = arc(
          x0 + w / 2 + off(1),
          500 + len.toDouble(),
          w * 0.3,
          w * 0.3,
          180,
          0,
        );
        return [...down, ...tip, ...up];
      }

      s
        ..draw(
          'Kâğıdın ortasına hafifçe yatay bir çizgi çiz.',
          'Lightly draw a line across the middle of the paper.',
          [
            guide(
              pts([
                [300, 500],
                [700, 500],
              ]),
            ),
          ],
        )
        ..draw(
          'Çizginin üstüne büyük, yuvarlak bir kafa çiz.',
          'Draw a big round head on the line.',
          [line(arc(500, 400, 190, 200, 150, 390))],
        )
        ..draw(
          'Kafanın altına beş kıvrık kol çiz, yan yana.',
          'Draw five wiggly arms side by side under the head.',
          [for (var i = 0; i < 5; i++) line(arm(i), width: 7)],
        )
        ..draw(
          'İki büyük göz çiz, içlerine birer nokta koy.',
          'Draw two big eyes with a dot inside each.',
          [
            line(ellipse(440, 380, 28, 38), width: 6),
            line(ellipse(560, 380, 28, 38), width: 6),
            line(circle(445, 390, 11), width: 6),
            line(circle(565, 390, 11), width: 6),
          ],
        )
        ..draw(
          'Gözlerin altına gülümseyen bir ağız çiz.',
          'Draw a smiling mouth under the eyes.',
          [line(arc(500, 440, 40, 25, 20, 160), width: 6)],
        )
        ..erase()
        ..draw(
          'Kolların üstüne küçük vantuzlar çiz: minik daireler.',
          'Draw little suckers on the arms: tiny circles.',
          [
            for (var i = 0; i < 5; i++)
              for (final t in [0.45, 0.75])
                line(
                  circle(
                    left + i * w + w / 2,
                    500 + [230.0, 270, 300, 270, 230][i] * t,
                    9,
                  ),
                  width: 5,
                ),
          ],
        )
        ..free(
          'Şimdi sıra sende! Ahtapotunu benekler ve desenlerle süsle.',
          'Your turn! Decorate your octopus with spots and patterns.',
        );
    },
  ),
  LessonDraft(
    name: 'turtle_01',
    difficulty: 3,
    titleTr: 'Deniz Kaplumbağası',
    titleEn: 'Sea Turtle',
    skills: ['oval', 'hexagon', 'symmetry'],
    preset: AnimPreset.swim,
    regions: [
      region(
        'flipper_top',
        [
          [290, 210],
          [490, 210],
          [490, 372],
          [290, 372],
        ],
        RegionMotion.flap,
        [440, 365],
      ),
      region(
        'flipper_bottom',
        [
          [290, 628],
          [490, 628],
          [490, 790],
          [290, 790],
        ],
        RegionMotion.flap,
        [440, 635],
      ),
    ],
    steps: (s) {
      final flipper = curve([
        [395, 368],
        [340, 305],
        [315, 235],
        [385, 270],
        [470, 350],
      ]);
      final backFlipper = curve([
        [640, 372],
        [690, 315],
        [735, 315],
        [705, 380],
        [690, 395],
      ]);
      final hex = [
        for (var k = 0; k <= 6; k++)
          Pt(
            520 + 72 * math.cos(rad(k * 60.0)),
            500 + 72 * math.sin(rad(k * 60.0)),
          ),
      ];
      s
        ..draw(
          'Kâğıdın ortasına hafifçe yatay bir çizgi çiz.',
          'Lightly draw a line across the middle of the paper.',
          [
            guide(
              pts([
                [180, 500],
                [810, 500],
              ]),
            ),
          ],
        )
        ..draw(
          'Çizginin üstüne büyük bir oval çiz. Bu kaplumbağanın kabuğu.',
          "Draw a big oval on the line. That's the turtle's shell.",
          [line(ellipse(520, 500, 220, 160))],
        )
        ..draw(
          'Sol tarafa kabuğa değen yuvarlak bir kafa çiz.',
          'Draw a round head on the left, touching the shell.',
          [line(arc(255, 490, 65, 55, 30, 330))],
        )
        ..draw(
          'Dört yüzgeç çiz: önde iki büyük, arkada iki küçük.',
          'Draw four flippers: two big ones at the front, two small ones at the back.',
          [
            line(flipper),
            line(mirrorY(flipper)),
            line(backFlipper),
            line(mirrorY(backFlipper)),
          ],
        )
        ..draw(
          'Arkaya minik, sivri bir kuyruk ekle.',
          'Add a tiny pointy tail at the back.',
          [
            line(
              pts([
                [738, 488],
                [790, 500],
                [738, 514],
              ]),
              width: 7,
            ),
          ],
        )
        ..erase()
        ..draw(
          'Kabuğun ortasına altıgen çiz, köşelerinden kenara çizgiler uzat.',
          'Draw a hexagon in the middle of the shell and lines from its corners to the edge.',
          [
            line(hex, width: 6),
            for (var k = 0; k < 6; k++)
              line([
                hex[k],
                Pt(
                  520 + 210 * math.cos(rad(k * 60.0)),
                  500 + 152 * math.sin(rad(k * 60.0)),
                ),
              ], width: 6),
          ],
        )
        ..draw(
          'Kafaya bir göz ve küçük bir gülümseme çiz.',
          'Draw an eye and a little smile on the head.',
          [
            line(circle(238, 470, 11), width: 6),
            line(arc(225, 500, 25, 15, 20, 140), width: 6),
          ],
        )
        ..free(
          'Şimdi sıra sende! Kabuğun her parçasını farklı bir desenle süsle.',
          'Your turn! Give each part of the shell its own pattern.',
        );
    },
  ),
  LessonDraft(
    name: 'whale_01',
    difficulty: 3,
    titleTr: 'Balina',
    titleEn: 'Whale',
    skills: ['curve', 'arc', 'lines'],
    preset: AnimPreset.swim,
    regions: [
      region(
        'tail',
        [
          [760, 370],
          [910, 370],
          [910, 590],
          [760, 590],
        ],
        RegionMotion.flap,
        [765, 500],
      ),
    ],
    steps: (s) {
      s
        ..draw(
          'Kâğıdın ortasına hafifçe yatay bir çizgi çiz.',
          'Lightly draw a line across the middle of the paper.',
          [
            guide(
              pts([
                [160, 500],
                [900, 500],
              ]),
            ),
          ],
        )
        ..draw(
          'Önü yuvarlak, arkası incelen kocaman bir gövde çiz.',
          'Draw a huge body that is round at the front and thin at the back.',
          [
            line(
              curve([
                [765, 520],
                [690, 585],
                [550, 640],
                [380, 650],
                [245, 610],
                [180, 520],
                [215, 410],
                [340, 335],
                [510, 325],
                [650, 375],
                [765, 480],
              ]),
            ),
          ],
        )
        ..draw(
          'Arkaya iki ucu olan büyük bir kuyruk çiz.',
          'Draw a big tail with two tips at the back.',
          [
            line(
              curve([
                [765, 480],
                [830, 425],
                [890, 400],
                [862, 480],
                [895, 560],
                [830, 555],
                [765, 520],
              ]),
            ),
          ],
        )
        ..draw(
          'Bir göz ve uzun, gülümseyen bir ağız çiz.',
          'Draw an eye and a long smiling mouth.',
          [
            line(circle(300, 470, 13), width: 6),
            line(
              curve([
                [195, 545],
                [300, 565],
                [410, 555],
              ]),
              width: 6,
            ),
          ],
        )
        ..draw(
          'Karnına iki uzun çizgi çiz.',
          'Draw two long lines on its belly.',
          [
            line(
              curve([
                [290, 590],
                [430, 612],
                [560, 605],
              ]),
              width: 5,
            ),
            line(
              curve([
                [320, 615],
                [440, 632],
                [540, 625],
              ]),
              width: 5,
            ),
          ],
        )
        ..draw(
          'Başının üstünden fışkıran bir su çeşmesi çiz.',
          'Draw a fountain of water spraying from the top of its head.',
          [
            line(
              curve([
                [380, 332],
                [370, 260],
                [330, 205],
                [295, 215],
              ]),
              width: 6,
            ),
            line(
              curve([
                [380, 332],
                [380, 250],
                [380, 195],
              ]),
              width: 6,
            ),
            line(
              curve([
                [380, 332],
                [392, 260],
                [432, 205],
                [466, 215],
              ]),
              width: 6,
            ),
          ],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Balinanın etrafına kabarcıklar ve dalgalar çiz.',
          'Your turn! Draw bubbles and waves around your whale.',
        );
    },
  ),
  LessonDraft(
    name: 'boat_01',
    difficulty: 3,
    titleTr: 'Yelkenli',
    titleEn: 'Sailboat',
    skills: ['triangle', 'trapezoid', 'wavy_line'],
    preset: AnimPreset.wiggle,
    amplitude: 0.06,
    steps: (s) {
      s
        ..draw(
          'Kâğıdın ortasının biraz altına hafifçe yatay bir çizgi çiz.',
          'Lightly draw a line across the paper, a little below the middle.',
          [
            guide(
              pts([
                [220, 600],
                [780, 600],
              ]),
            ),
          ],
        )
        ..draw(
          'Çizginin altına teknenin gövdesini çiz: üstü geniş, altı dar.',
          'Draw the boat under the line: wide at the top, narrow at the bottom.',
          [
            line(
              pts([
                [250, 600],
                [750, 600],
                [670, 700],
                [330, 700],
                [250, 600],
              ]),
            ),
          ],
        )
        ..draw(
          'Teknenin ortasından yukarı uzun, dik bir direk çiz.',
          'Draw a tall straight mast up from the middle of the boat.',
          [
            line(
              pts([
                [500, 600],
                [500, 230],
              ]),
            ),
          ],
        )
        ..draw(
          'Direğin iki yanına iki üçgen yelken çiz.',
          'Draw two triangle sails, one on each side of the mast.',
          [
            line(
              pts([
                [512, 255],
                [700, 570],
                [512, 570],
                [512, 255],
              ]),
            ),
            line(
              pts([
                [488, 300],
                [330, 570],
                [488, 570],
                [488, 300],
              ]),
            ),
          ],
        )
        ..draw(
          'Direğin tepesine küçük bir bayrak çiz.',
          'Draw a little flag at the top of the mast.',
          [
            line(
              pts([
                [500, 230],
                [565, 250],
                [500, 272],
              ]),
              width: 6,
            ),
          ],
        )
        ..erase()
        ..draw(
          'Teknenin gövdesine üç yuvarlak pencere çiz.',
          'Draw three round windows on the boat.',
          [
            for (final x in [400.0, 500, 600])
              line(circle(x.toDouble(), 650, 17), width: 6),
          ],
        )
        ..draw('Teknenin altına dalgalar çiz.', 'Draw waves under the boat.', [
          line(wave(180, 820, 745, 18, 5), width: 7),
        ])
        ..free(
          'Şimdi sıra sende! Yelkenleri ve bayrağı kendi desenlerinle süsle.',
          'Your turn! Decorate the sails and the flag with your own patterns.',
        );
    },
  ),
  LessonDraft(
    name: 'seal_01',
    difficulty: 4,
    titleTr: 'Fok',
    titleEn: 'Seal',
    skills: ['circle', 'curve', 'oval'],
    preset: AnimPreset.hop,
    regions: [
      region(
        'tail',
        [
          [690, 470],
          [830, 470],
          [830, 690],
          [690, 690],
        ],
        RegionMotion.flap,
        [690, 580],
      ),
    ],
    steps: (s) {
      s
        ..draw(
          'Hafifçe yatık, uzun bir oval çiz. Fokun gövdesi buraya sığacak.',
          "Lightly draw a long oval lying down. The seal's body will fit inside.",
          [guide(ellipse(500, 560, 270, 115))],
        )
        ..draw(
          'Ovalin sol üstüne yuvarlak bir kafa çiz.',
          'Draw a round head at the top left of the oval.',
          [line(circle(300, 380, 90, start: 40))],
        )
        ..draw(
          'Kafadan sağa doğru uzanan sırtını ve tombul karnını çiz.',
          'Draw its back stretching to the right, then its round belly.',
          [
            line(
              curve([
                [372, 435],
                [480, 470],
                [600, 510],
                [690, 550],
              ]),
            ),
            line(
              curve([
                [690, 610],
                [600, 650],
                [460, 665],
                [330, 640],
                [255, 570],
                [232, 488],
                [240, 440],
              ]),
            ),
          ],
        )
        ..draw(
          'Arkaya iki ucu olan bir kuyruk yüzgeci çiz.',
          'Draw a tail flipper with two tips at the back.',
          [
            line(
              curve([
                [690, 550],
                [770, 490],
                [800, 505],
                [760, 580],
                [805, 650],
                [770, 665],
                [690, 610],
              ]),
            ),
          ],
        )
        ..draw(
          'Karnının altına küçük bir ön yüzgeç çiz.',
          'Draw a small front flipper under its belly.',
          [
            line(
              curve([
                [400, 650],
                [380, 720],
                [430, 732],
                [470, 662],
              ]),
              width: 7,
            ),
          ],
        )
        ..draw(
          'Yüzünü çiz: iki göz, küçük bir burun ve bıyıklar.',
          'Draw its face: two eyes, a little nose and whiskers.',
          [
            line(circle(275, 355, 11), width: 6),
            line(circle(330, 355, 11), width: 6),
            line(ellipse(305, 392, 15, 10), width: 6),
            line(
              pts([
                [285, 400],
                [225, 390],
              ]),
              width: 4,
            ),
            line(
              pts([
                [285, 410],
                [225, 420],
              ]),
              width: 4,
            ),
            line(
              pts([
                [325, 400],
                [372, 392],
              ]),
              width: 4,
            ),
            line(
              pts([
                [325, 410],
                [372, 418],
              ]),
              width: 4,
            ),
          ],
        )
        ..draw(
          'Burnunun üstünde dengede duran bir top çiz.',
          'Draw a ball balancing on its nose.',
          [
            line(circle(305, 225, 62, start: 90), width: 7),
            line(
              curve([
                [288, 166],
                [272, 225],
                [288, 284],
              ]),
              width: 6,
            ),
            line(
              curve([
                [322, 166],
                [338, 225],
                [322, 284],
              ]),
              width: 6,
            ),
          ],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Topu renkli çizgilerle, foku beneklerle süsle.',
          'Your turn! Give the ball colorful stripes and the seal some spots.',
        );
    },
  ),
  LessonDraft(
    name: 'dolphin_01',
    difficulty: 4,
    titleTr: 'Yunus',
    titleEn: 'Dolphin',
    skills: ['curve', 'triangle', 'lines'],
    preset: AnimPreset.swim,
    regions: [
      region(
        'tail',
        [
          [755, 370],
          [900, 370],
          [900, 580],
          [755, 580],
        ],
        RegionMotion.flap,
        [760, 485],
      ),
    ],
    steps: (s) {
      s
        ..draw(
          'Hafifçe kavisli, uzun bir çizgi çiz: tepesi yukarıda bir köprü gibi.',
          'Lightly draw a long curved line, like a bridge.',
          [
            guide(
              curve([
                [150, 485],
                [450, 385],
                [800, 485],
              ]),
            ),
          ],
        )
        ..draw(
          'Çizginin çevresine uzun, kavisli bir gövde çiz. Önde ince bir burun olsun.',
          'Draw a long curved body around the line, with a thin snout at the front.',
          [
            line(
              curve([
                [760, 470],
                [650, 400],
                [520, 362],
                [400, 362],
                [300, 390],
                [230, 430],
                [190, 455],
                [140, 475],
                [128, 488],
                [160, 502],
                [230, 508],
                [330, 540],
                [480, 560],
                [620, 530],
                [760, 500],
              ]),
            ),
          ],
        )
        ..draw(
          'Sırtına geriye yatık bir yüzgeç çiz.',
          'Draw a fin on its back that leans backwards.',
          [
            line(
              curve([
                [470, 364],
                [500, 295],
                [535, 255],
                [560, 305],
                [592, 378],
              ]),
            ),
          ],
        )
        ..draw(
          'Arkaya iki ucu olan bir kuyruk çiz.',
          'Draw a tail with two tips at the back.',
          [
            line(
              curve([
                [760, 470],
                [820, 420],
                [880, 395],
                [850, 470],
                [885, 560],
                [820, 545],
                [760, 500],
              ]),
            ),
          ],
        )
        ..draw(
          'Karnının altına küçük bir yüzgeç çiz.',
          'Draw a small fin under its belly.',
          [
            line(
              curve([
                [380, 545],
                [360, 620],
                [402, 640],
                [442, 556],
              ]),
              width: 7,
            ),
          ],
        )
        ..draw(
          'Bir göz ve burnunun altına gülümseyen bir ağız çiz.',
          'Draw an eye and a smiling mouth under the snout.',
          [
            line(circle(262, 440, 12), width: 6),
            line(
              curve([
                [148, 490],
                [200, 500],
                [250, 488],
              ]),
              width: 5,
            ),
          ],
        )
        ..erase()
        ..draw(
          'Karnını ayıran uzun, yumuşak bir çizgi çiz.',
          'Draw a long soft line that marks its belly.',
          [
            line(
              curve([
                [225, 478],
                [350, 502],
                [500, 522],
                [630, 508],
              ]),
              width: 5,
            ),
          ],
        )
        ..free(
          'Şimdi sıra sende! Yunusun etrafına zıpladığı dalgaları çiz.',
          'Your turn! Draw the waves your dolphin jumps over.',
        );
    },
  ),
  LessonDraft(
    name: 'seahorse_01',
    difficulty: 4,
    titleTr: 'Denizatı',
    titleEn: 'Seahorse',
    skills: ['s_curve', 'spiral', 'pattern'],
    preset: AnimPreset.fly,
    regions: [
      region(
        'fin',
        [
          [605, 430],
          [710, 430],
          [710, 580],
          [605, 580],
        ],
        RegionMotion.flap,
        [610, 510],
      ),
      region(
        'tail',
        [
          [390, 700],
          [570, 700],
          [570, 880],
          [390, 880],
        ],
        RegionMotion.swing,
        [530, 700],
      ),
    ],
    steps: (s) {
      s
        ..draw(
          'Yukarıdan aşağıya hafifçe kıvrık bir S çizgisi çiz.',
          'Lightly draw a curvy S line from top to bottom.',
          [
            guide(
              curve([
                [480, 200],
                [400, 400],
                [520, 650],
                [470, 830],
              ]),
            ),
          ],
        )
        ..draw(
          'S çizgisinin çevresine kafayı, uzun burnu ve tombul karnı çiz.',
          'Around the S, draw the head, the long snout and the round belly.',
          [
            line(
              curve([
                [520, 170],
                [450, 175],
                [400, 215],
                [330, 235],
                [255, 245],
                [255, 290],
                [340, 290],
                [415, 300],
                [430, 350],
                [400, 430],
                [395, 520],
                [430, 610],
                [530, 700],
                [600, 620],
                [615, 520],
                [595, 430],
                [585, 330],
                [590, 260],
                [565, 195],
              ], closed: true),
            ),
          ],
        )
        ..draw(
          'Aşağıya, içe doğru kıvrılan bir kuyruk çiz.',
          'Draw a tail at the bottom that curls inwards.',
          [
            line(
              curve([
                [530, 700],
                [540, 780],
                [500, 840],
                [440, 850],
                [410, 810],
                [440, 780],
                [470, 800],
              ]),
              width: 10,
            ),
          ],
        )
        ..draw(
          'Kafaya yuvarlak bir göz çiz.',
          'Draw a round eye on the head.',
          [
            line(circle(470, 235, 18), width: 6),
            line(circle(473, 238, 6), width: 6),
          ],
        )
        ..erase()
        ..draw(
          'Sırtına küçük, sivri dikenler çiz.',
          'Draw small pointy spikes along its back.',
          [
            line(
              pts([
                [588, 250],
                [625, 275],
                [587, 300],
                [625, 330],
                [590, 355],
                [630, 385],
                [596, 410],
              ]),
              width: 6,
            ),
          ],
        )
        ..draw(
          'Sırtının ortasına yelpaze gibi bir yüzgeç çiz.',
          'Draw a fin like a little fan in the middle of its back.',
          [
            line(
              curve([
                [608, 470],
                [680, 450],
                [692, 505],
                [675, 552],
                [615, 560],
              ]),
              width: 7,
            ),
          ],
        )
        ..draw(
          'Karnına kısa çizgiler çiz.',
          'Draw short lines across its belly.',
          [
            line(
              pts([
                [402, 440],
                [460, 450],
              ]),
              width: 5,
            ),
            line(
              pts([
                [398, 500],
                [456, 505],
              ]),
              width: 5,
            ),
            line(
              pts([
                [407, 560],
                [466, 560],
              ]),
              width: 5,
            ),
            line(
              pts([
                [428, 610],
                [482, 600],
              ]),
              width: 5,
            ),
          ],
        )
        ..free(
          'Şimdi sıra sende! Denizatının yanına deniz yosunları çiz.',
          'Your turn! Draw some seaweed next to your seahorse.',
        );
    },
  ),
  LessonDraft(
    name: 'ray_01',
    difficulty: 5,
    titleTr: 'Vatoz',
    titleEn: 'Manta Ray',
    skills: ['symmetry', 'curve', 'pattern'],
    preset: AnimPreset.fly,
    regions: [
      region(
        'wing_left',
        [
          [140, 370],
          [385, 370],
          [385, 630],
          [140, 630],
        ],
        RegionMotion.flap,
        [385, 480],
      ),
      region(
        'wing_right',
        [
          [615, 370],
          [860, 370],
          [860, 630],
          [615, 630],
        ],
        RegionMotion.flap,
        [615, 480],
      ),
    ],
    steps: (s) {
      const half = [
        [500, 372],
        [466, 332],
        [440, 318],
        [430, 352],
        [400, 386],
        [280, 410],
        [150, 452],
        [250, 522],
        [380, 600],
        [470, 660],
        [500, 672],
      ];
      final outline = [
        ...half,
        for (final p in half.reversed.skip(1)) [1000 - p[0], p[1]],
      ];
      final wingCurve = curve([
        [420, 412],
        [378, 472],
        [418, 562],
      ]);
      s
        ..draw(
          'Hafifçe bir artı çiz: uzun yatay bir çizgi ve ortasından dikey bir çizgi.',
          'Lightly draw a plus: a long line across and a line down the middle.',
          [
            guide(
              pts([
                [140, 452],
                [860, 452],
              ]),
            ),
            guide(
              pts([
                [500, 300],
                [500, 700],
              ]),
            ),
          ],
        )
        ..draw(
          'Yatay çizginin uçlarına değen iki geniş kanatla vatozun gövdesini çiz. Önde iki küçük boynuz olsun.',
          'Draw the ray with two wide wings that reach the ends of the line, and two little horns at the front.',
          [line(curve(outline, closed: true))],
        )
        ..draw(
          'Arkaya ince, uzun bir kuyruk çiz.',
          'Draw a long thin tail at the back.',
          [
            line(
              curve([
                [500, 672],
                [505, 760],
                [490, 850],
                [468, 920],
              ]),
              width: 6,
            ),
          ],
        )
        ..draw(
          'İki göz ve küçük bir gülümseme çiz.',
          'Draw two eyes and a little smile.',
          [
            line(circle(458, 400, 11), width: 6),
            line(circle(542, 400, 11), width: 6),
            line(arc(500, 425, 30, 16, 20, 160), width: 5),
          ],
        )
        ..erase()
        ..draw(
          'Her kanada kavisli bir çizgi çiz.',
          'Draw a curved line on each wing.',
          [line(wingCurve, width: 6), line(mirrorX(wingCurve), width: 6)],
        )
        ..draw('Kanatlara benekler çiz.', 'Draw spots on the wings.', [
          for (final p in [
            [300, 470],
            [330, 530],
            [700, 470],
            [670, 530],
          ])
            line(circle(p[0].toDouble(), p[1].toDouble(), 17), width: 6),
        ])
        ..free(
          'Şimdi sıra sende! Vatozunu kendi desenlerinle süsle.',
          'Your turn! Decorate your ray with your own patterns.',
        );
    },
  ),
  LessonDraft(
    name: 'shark_01',
    difficulty: 5,
    titleTr: 'Köpekbalığı',
    titleEn: 'Shark',
    skills: ['curve', 'triangle', 'zigzag'],
    preset: AnimPreset.swim,
    regions: [
      region(
        'tail',
        [
          [765, 280],
          [910, 280],
          [910, 640],
          [765, 640],
        ],
        RegionMotion.flap,
        [770, 478],
      ),
    ],
    steps: (s) {
      s
        ..draw(
          'Kâğıdın ortasına hafifçe yatay bir çizgi çiz.',
          'Lightly draw a line across the middle of the paper.',
          [
            guide(
              pts([
                [130, 480],
                [900, 480],
              ]),
            ),
          ],
        )
        ..draw(
          'Önü sivri, arkası incelen uzun bir gövde çiz.',
          'Draw a long body with a pointed nose that gets thin at the back.',
          [
            line(
              curve([
                [770, 460],
                [680, 400],
                [560, 360],
                [420, 350],
                [300, 370],
                [210, 410],
                [150, 458],
                [128, 490],
                [160, 520],
                [260, 545],
                [420, 575],
                [580, 560],
                [700, 520],
                [770, 495],
              ]),
            ),
          ],
        )
        ..draw(
          'Sırtına büyük, üçgen bir yüzgeç çiz.',
          'Draw a big triangle fin on its back.',
          [
            line(
              curve([
                [430, 352],
                [475, 285],
                [520, 220],
                [532, 290],
                [562, 362],
              ]),
            ),
          ],
        )
        ..draw(
          'Arkaya ay şeklinde büyük bir kuyruk çiz: üst ucu daha uzun.',
          'Draw a big moon-shaped tail at the back, with a longer top tip.',
          [
            line(
              curve([
                [770, 460],
                [830, 380],
                [890, 300],
                [880, 400],
                [858, 470],
                [880, 560],
                [900, 620],
                [830, 560],
                [770, 495],
              ]),
            ),
          ],
        )
        ..draw(
          'Karnının altına bir yüzgeç çiz.',
          'Draw a fin under its belly.',
          [
            line(
              curve([
                [360, 560],
                [330, 650],
                [362, 662],
                [442, 572],
              ]),
              width: 7,
            ),
          ],
        )
        ..draw(
          'Bir göz ve yanına üç solungaç çizgisi çiz.',
          'Draw an eye and three gill lines next to it.',
          [
            line(circle(222, 450, 12), width: 6),
            for (final x in [300.0, 330, 360])
              line(
                curve([
                  [x, 420],
                  [x - 10, 470],
                  [x, 515],
                ]),
                width: 5,
              ),
          ],
        )
        ..draw(
          'Gülümseyen bir ağız ve küçük zikzak dişler çiz.',
          'Draw a smiling mouth with little zigzag teeth.',
          [
            line(
              curve([
                [160, 510],
                [210, 526],
                [262, 520],
              ]),
              width: 5,
            ),
            line(
              pts([
                [175, 514],
                [185, 530],
                [196, 518],
                [206, 533],
                [217, 521],
                [228, 534],
                [240, 522],
              ]),
              width: 4,
            ),
          ],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Köpekbalığının etrafına balıklar ve kabarcıklar çiz.',
          'Your turn! Draw some fish and bubbles around your shark.',
        );
    },
  ),
];

// --- output -----------------------------------------------------------------

void main(List<String> args) => writeDrafts(
  args,
  pathId: 'sea',
  scene: 'ocean',
  drafts: drafts,
  title: const {'tr': 'Deniz', 'en': 'Sea'},
  order: 1,
  keep: const ['sea.fish_01'], // Written by hand (Faz 0).
);
