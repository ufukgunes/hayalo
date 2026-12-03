// Generates first drafts of the fairy tales path lessons (SPEC Faz 7, a
// monthly pack) from simple geometric parts (tool/src/draft_kit.dart,
// tool/src/figure_kit.dart). The drafts are meant to be opened and refined
// in Studio; once a lesson has been edited there, do not regenerate it.
//
// Existing lesson folders are left alone unless `--force` is given.
//
// Run from the repo root with Flutter's Dart:
//   dart run packages/lesson_core/tool/gen_fairy_path.dart [--force]
import 'dart:math' as math;

import 'package:lesson_core/lesson_core.dart';

import 'src/draft_kit.dart';
import 'src/figure_kit.dart';

/// An arch (a door, a window): up one side, round over the top, down the
/// other side.
List<Pt> archShape(double cx, double top, double half, double bottom) => [
  ...straight(
    pts([
      [cx - half, bottom],
      [cx - half, top + half],
    ]),
  ),
  ...arc(cx, top + half, half, half, 180, 360).skip(1),
  ...straight(
    pts([
      [cx + half, top + half],
      [cx + half, bottom],
    ]),
  ).skip(1),
];

final List<LessonDraft> drafts = [
  // --- 1: magic wand ----------------------------------------------------------
  LessonDraft(
    name: 'wand_01',
    difficulty: 1,
    titleTr: 'Sihirli Değnek',
    titleEn: 'Magic Wand',
    skills: ['star', 'line', 'pattern'],
    preset: AnimPreset.wiggle,
    steps: (s) {
      // The stick starts where the star's lower edges cross x = 478 / 522.
      s
        ..draw(middleTr, middleEn, [middle(y0: 130, y1: 830)])
        ..draw(
          'Üst tarafa beş köşeli bir yıldız çiz.',
          'Draw a five-pointed star near the top.',
          [line(straight(starCorners(500, 320, 170, 75)))],
        )
        ..draw(
          'Yıldızın altından aşağı uzanan bir çubuk çiz: iki çizgiyle.',
          'Draw a stick going down from the star, with two lines.',
          [
            line([
              ...straight(
                pts([
                  [478, 409],
                  [478, 800],
                ]),
              ),
              ...arc(500, 800, 22, 22, 180, 0).skip(1),
              ...straight(
                pts([
                  [522, 800],
                  [522, 409],
                ]),
              ).skip(1),
            ]),
          ],
        )
        ..draw(
          'Çubuğa eğik çizgiler çiz: şeritli olsun.',
          'Draw slanted lines on the stick to give it stripes.',
          [
            for (final y in [500.0, 580.0, 660.0, 740.0])
              line(
                pts([
                  [480, y],
                  [520, y - 26],
                ]),
                width: 6,
              ),
          ],
        )
        ..draw(
          'Yıldızın etrafına küçük parıltılar çiz.',
          'Draw little sparkles around the star.',
          [
            ...sparkle(290, 220, 26),
            ...sparkle(712, 240, 26),
            ...sparkle(320, 470, 20),
            ...sparkle(690, 480, 20),
          ],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Değneğine bir yüz ya da bir kurdele çiz.',
          'Your turn! Give your wand a face or a ribbon.',
        );
    },
  ),

  // --- 2: crown ---------------------------------------------------------------
  LessonDraft(
    name: 'crown_01',
    difficulty: 1,
    titleTr: 'Taç',
    titleEn: 'Crown',
    skills: ['triangle', 'square', 'zigzag'],
    preset: AnimPreset.wiggle,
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
          'Çizginin altına uzun bir dikdörtgen çiz: tacın bandı.',
          'Draw a long rectangle under the line: the band of the crown.',
          [line(rect(250, 560, 750, 690))],
        )
        ..draw(
          'Bandın üstüne üç sivri uç çiz.',
          'Draw three pointy tips on top of the band.',
          [
            line(
              straight(
                pts([
                  [250, 560],
                  [250, 390],
                  [375, 445],
                  [500, 345],
                  [625, 445],
                  [750, 390],
                  [750, 560],
                ]),
              ),
            ),
          ],
        )
        ..draw(
          'Her ucun tepesine küçük bir top çiz.',
          'Draw a little ball on top of each tip.',
          [
            // Low enough to overlap the tips, so they stay attached.
            line(circle(250, 376, 26, start: 90)),
            line(circle(500, 331, 26, start: 90)),
            line(circle(750, 376, 26, start: 90)),
          ],
        )
        ..draw(
          'Bandın üstüne mücevherler çiz: iki daire ve bir baklava dilimi.',
          'Draw jewels on the band: two circles and a diamond.',
          [
            line(circle(375, 625, 26), width: 7),
            line(
              straight(
                pts([
                  [500, 585],
                  [536, 625],
                  [500, 665],
                  [464, 625],
                  [500, 585],
                ]),
                step: 20,
              ),
              width: 7,
            ),
            line(circle(625, 625, 26), width: 7),
          ],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Tacını desenlerle süsle.',
          'Your turn! Decorate your crown with patterns.',
        );
    },
  ),

  // --- 3: friendly ghost ------------------------------------------------------
  LessonDraft(
    name: 'ghost_01',
    difficulty: 1,
    titleTr: 'Sevimli Hayalet',
    titleEn: 'Friendly Ghost',
    skills: ['arc', 'wavy_line', 'oval'],
    preset: AnimPreset.fly,
    amplitude: 0.06,
    steps: (s) {
      final arm = curve([
        [332, 545],
        [272, 565],
        [262, 605],
        [300, 615],
        [331, 600],
      ]);
      s
        ..draw(middleTr, middleEn, [middle(y0: 220, y1: 790)])
        ..draw(
          'Yuvarlak bir kafa çiz, iki yanından aşağı düz çizgiler indir.',
          'Draw a round head with straight lines going down from both sides.',
          [
            line([
              ...straight(
                pts([
                  [330, 700],
                  [330, 470],
                ]),
              ),
              ...arc(500, 470, 170, 170, 180, 360).skip(1),
              ...straight(
                pts([
                  [670, 470],
                  [670, 700],
                ]),
              ).skip(1),
            ]),
          ],
        )
        ..draw(
          'Altını dalgalı bir çizgiyle kapat.',
          'Close the bottom with a wavy line.',
          [line(wave(670, 330, 700, 30, 3))],
        )
        ..draw(
          'İki yana küçük kollar çiz.',
          'Draw little arms on both sides.',
          [line(arm), line(mirrorX(arm))],
        )
        ..draw(
          'İki oval göz ve yuvarlak bir ağız çiz.',
          'Draw two oval eyes and a round mouth.',
          [
            line(ellipse(455, 450, 22, 32), width: 7),
            line(ellipse(545, 450, 22, 32), width: 7),
            line(circle(500, 528, 22), width: 7),
          ],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Hayaletine bir şapka ya da papyon çiz.',
          'Your turn! Give your ghost a hat or a bow tie.',
        );
    },
  ),

  // --- 4: magic potion --------------------------------------------------------
  LessonDraft(
    name: 'potion_01',
    difficulty: 2,
    titleTr: 'İksir Şişesi',
    titleEn: 'Magic Potion',
    skills: ['circle', 'wavy_line', 'square'],
    preset: AnimPreset.wiggle,
    steps: (s) {
      // A round bottle open at the top: from the right of the neck round to
      // its left (-70° to 250°).
      final bottle = arc(500, 610, 180, 180, -70, 250);
      s
        ..draw(groundTr, groundEn, [ground(800)])
        ..draw(
          'Altı yuvarlak bir şişe çiz; üstte dar bir boğaz bırak.',
          'Draw a bottle with a round bottom, leaving a narrow neck at the '
              'top.',
          [
            line([
              ...straight(
                pts([
                  [562, 300],
                  xy(bottle.first),
                ]),
              ),
              ...bottle.skip(1),
              ...straight(
                pts([
                  xy(bottle.last),
                  [438, 300],
                ]),
              ).skip(1),
            ]),
          ],
        )
        ..draw(
          'Boğazın ucuna ince bir dikdörtgen çiz.',
          'Draw a thin rectangle at the top of the neck.',
          [line(rect(420, 268, 580, 302))],
        )
        ..draw(
          'Üstüne bir mantar tıpa çiz.',
          'Draw a cork on top.',
          [line(roundedRect(452, 200, 548, 270, 18))],
        )
        ..draw(
          'Şişenin içine dalgalı bir çizgi çiz: sihirli iksir.',
          'Draw a wavy line inside the bottle: the magic potion.',
          [line(wave(328, 672, 560, 16, 2))],
        )
        ..draw(
          'İksirin içine kabarcıklar çiz.',
          'Draw bubbles in the potion.',
          [
            line(circle(448, 650, 24), width: 6),
            line(circle(545, 690, 16), width: 6),
            line(circle(525, 612, 12), width: 6),
            line(circle(600, 640, 10), width: 6),
          ],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Şişeye bir etiket ve yıldızlar çiz.',
          'Your turn! Draw a label and stars on the bottle.',
        );
    },
  ),

  // --- 5: treasure chest ------------------------------------------------------
  LessonDraft(
    name: 'chest_01',
    difficulty: 2,
    titleTr: 'Hazine Sandığı',
    titleEn: 'Treasure Chest',
    skills: ['square', 'arc', 'line'],
    preset: AnimPreset.wiggle,
    steps: (s) {
      final lid = arc(500, 520, 240, 140, 180, 360);
      s
        ..draw(groundTr, groundEn, [ground(768)])
        ..draw(
          'Büyük bir dikdörtgen çiz: sandığın gövdesi.',
          'Draw a big rectangle: the body of the chest.',
          [line(rect(260, 520, 740, 765))],
        )
        ..draw(
          'Üstüne kubbe gibi bir kapak çiz.',
          'Draw a lid like a dome on top.',
          [line(lid)],
        )
        ..draw(
          'Sandığa iki şerit çiz: her biri iki çizgi.',
          'Draw two straps on the chest, each with two lines.',
          [
            for (final x in [330.0, 365.0, 635.0, 670.0])
              line(
                straight(
                  pts([
                    [x, edgeY(lid, x, top: true) + 3],
                    [x, 765],
                  ]),
                ),
                width: 7,
              ),
          ],
        )
        ..draw(
          'Ortaya bir kilit çiz: küçük bir kare ve anahtar deliği.',
          'Draw a lock in the middle: a small square and a keyhole.',
          [
            line(rect(462, 488, 538, 578), width: 7),
            line(circle(500, 520, 10), width: 6),
            line(
              pts([
                [500, 530],
                [500, 556],
              ]),
              width: 6,
            ),
          ],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Sandığın etrafına altınlar ve mücevherler çiz.',
          'Your turn! Draw gold coins and jewels around the chest.',
        );
    },
  ),

  // --- 6: flying carpet -------------------------------------------------------
  LessonDraft(
    name: 'carpet_01',
    difficulty: 2,
    titleTr: 'Uçan Halı',
    titleEn: 'Flying Carpet',
    skills: ['wavy_line', 'line', 'pattern'],
    preset: AnimPreset.swim,
    amplitude: 0.06,
    steps: (s) {
      const tl = Pt(200, 470);
      const tr = Pt(800, 410);
      const bl = Pt(220, 610);
      const br = Pt(820, 550);
      List<Stroke> tassels(Pt a, Pt b, double dx) => [
        for (final t in [0.15, 0.5, 0.85])
          line(
            pts([
              [a.x + (b.x - a.x) * t, a.y + (b.y - a.y) * t],
              [a.x + (b.x - a.x) * t + dx, a.y + (b.y - a.y) * t + 6],
            ]),
            width: 6,
          ),
      ];
      s
        ..draw(
          'Kâğıdın ortasına hafifçe eğik bir çizgi çiz.',
          'Lightly draw a slanted line across the middle of the paper.',
          [
            guide(
              pts([
                [190, 540],
                [830, 480],
              ]),
            ),
          ],
        )
        ..draw(
          'Dalgalı uzun bir çizgi çiz: halının üst kenarı.',
          'Draw a long wavy line: the top edge of the carpet.',
          [line(wavyLine(tl, tr, 22, 2))],
        )
        ..draw(
          'Altına ona benzeyen ikinci bir dalgalı çizgi çiz.',
          'Draw a second wavy line just like it below.',
          [line(wavyLine(bl, br, 22, 2))],
        )
        ..draw(
          'İki ucu kısa çizgilerle birleştir.',
          'Join the two ends with short lines.',
          [
            line(straight([tl, bl])),
            line(straight([tr, br])),
          ],
        )
        ..draw(
          'Kısa kenarlara püsküller çiz.',
          'Draw tassels on the short sides.',
          [...tassels(tl, bl, -42), ...tassels(tr, br, 42)],
        )
        ..draw(
          'Ortasına bir baklava dilimi çiz.',
          'Draw a diamond in the middle.',
          [
            line(
              straight(
                pts([
                  [510, 472],
                  [570, 510],
                  [510, 548],
                  [450, 510],
                  [510, 472],
                ]),
                step: 20,
              ),
              width: 7,
            ),
          ],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Halının üstüne bir yolcu çiz: belki sensin!',
          'Your turn! Draw someone riding the carpet: maybe you!',
        );
    },
  ),

  // --- 7: magic lamp ----------------------------------------------------------
  LessonDraft(
    name: 'lamp_01',
    difficulty: 3,
    titleTr: 'Sihirli Lamba',
    titleEn: 'Magic Lamp',
    skills: ['oval', 'curve', 'circle'],
    preset: AnimPreset.wiggle,
    steps: (s) {
      final body = ellipse(470, 600, 190, 85);
      // The body's edge at height y, on the right or the left.
      Pt side(double y, {bool left = false}) {
        final dy = (y - 600) / 85;
        final dx = 190 * math.sqrt(1 - dy * dy);
        return Pt(left ? 470 - dx : 470 + dx, y);
      }

      s
        ..draw(groundTr, groundEn, [ground(738)])
        ..draw(
          'Yassı bir oval çiz: lambanın gövdesi.',
          'Draw a flat oval: the body of the lamp.',
          [line(body)],
        )
        ..draw(
          'Sağa doğru uzanıp yukarı kıvrılan bir ağız çiz.',
          'Draw a spout that reaches out to the right and curls up.',
          [
            line(
              curve([
                xy(side(552)),
                [715, 530],
                [795, 468],
                [818, 478],
                [750, 575],
                xy(side(628)),
              ]),
            ),
          ],
        )
        ..draw(
          'Sola halka gibi bir kulp çiz.',
          'Draw a handle like a ring on the left.',
          [
            line(
              curve([
                xy(side(565, left: true)),
                [200, 540],
                [175, 610],
                [230, 660],
                xy(side(640, left: true)),
              ]),
            ),
            line(
              curve([
                xy(side(585, left: true)),
                [228, 572],
                [214, 612],
                [248, 638],
                xy(side(622, left: true)),
              ]),
              width: 6,
            ),
          ],
        )
        ..draw(
          'Üstüne küçük bir kapak, tepesine de bir top çiz.',
          'Draw a little lid on top with a ball on it.',
          [
            line(arc(470, 522, 70, 52, 180, 360)),
            line(circle(470, 452, 18, start: 90)),
          ],
        )
        ..draw(
          'Altına kısa bir ayak çiz.',
          'Draw a short foot underneath.',
          [
            line(
              straight(
                pts([
                  [420, edgeY(body, 420) - 3],
                  [400, 735],
                  [540, 735],
                  [520, edgeY(body, 520) - 3],
                ]),
                step: 25,
              ),
            ),
          ],
        )
        ..draw(
          'Ağzından yükselen kıvrımlı bir duman çiz.',
          'Draw curly smoke rising from the spout.',
          [
            line(
              curve([
                [808, 452],
                [778, 380],
                [830, 318],
                [790, 250],
                [842, 190],
              ]),
              width: 7,
            ),
          ],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Lambanı desenlerle süsle.',
          'Your turn! Decorate your lamp with patterns.',
        );
    },
  ),

  // --- 8: castle --------------------------------------------------------------
  LessonDraft(
    name: 'castle_01',
    difficulty: 3,
    titleTr: 'Şato',
    titleEn: 'Castle',
    skills: ['square', 'triangle', 'zigzag'],
    preset: AnimPreset.wiggle,
    steps: (s) {
      final tower = straight(
        pts([
          [200, 790],
          [200, 330],
          [220, 330],
          [220, 295],
          [250, 295],
          [250, 330],
          [270, 330],
          [270, 295],
          [300, 295],
          [300, 330],
          [320, 330],
          [320, 790],
          [200, 790],
        ]),
        step: 30,
      );
      List<Pt> window(double cx) => [
        ...archShape(cx, 400, 16, 450),
        Pt(cx - 16, 450),
      ];
      s
        ..draw(groundTr, groundEn, [ground(790)])
        ..draw(
          'Ortaya büyük bir kare çiz: şatonun duvarı.',
          'Draw a big square in the middle: the castle wall.',
          [line(rect(320, 470, 680, 790))],
        )
        ..draw(
          'İki yanına, tepesi dişli birer uzun kule çiz.',
          'Draw a tall tower with a bumpy top on each side.',
          [line(tower), line(mirrorX(tower))],
        )
        ..draw(
          'Duvarın üstüne üçgen çatılı bir kule daha çiz.',
          'Draw one more tower with a triangle roof on top of the wall.',
          [
            line(
              straight(
                pts([
                  [430, 470],
                  [430, 300],
                  [570, 300],
                  [570, 470],
                ]),
              ),
            ),
            line(
              straight(
                pts([
                  [410, 300],
                  [500, 170],
                  [590, 300],
                  [410, 300],
                ]),
              ),
            ),
          ],
        )
        ..draw(
          'Çatının tepesine bir bayrak ekle.',
          'Add a flag on top of the roof.',
          [
            line(
              pts([
                [500, 172],
                [500, 108],
              ]),
              width: 7,
            ),
            line(
              straight(
                pts([
                  [500, 108],
                  [572, 126],
                  [500, 146],
                ]),
                step: 20,
              ),
              width: 7,
            ),
          ],
        )
        ..draw(
          'Kemerli bir kapı ve küçük pencereler çiz.',
          'Draw an arched door and little windows.',
          [
            line(archShape(500, 680, 46, 790)),
            line(window(260), width: 6),
            line(window(740), width: 6),
            line(circle(500, 385, 24), width: 6),
          ],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Şatonun etrafına bulutlar ve kuşlar çiz.',
          'Your turn! Draw clouds and birds around the castle.',
        );
    },
  ),

  // --- 9: unicorn -------------------------------------------------------------
  LessonDraft(
    name: 'unicorn_01',
    difficulty: 4,
    titleTr: 'Tek Boynuzlu At',
    titleEn: 'Unicorn',
    skills: ['oval', 'curve', 'wavy_line'],
    preset: AnimPreset.walk,
    regions: [
      box('legs_front', 455, 630, 610, 815, RegionMotion.swing, [530, 650]),
      box('legs_back', 280, 630, 430, 815, RegionMotion.swing, [355, 650]),
      box('tail', 140, 500, 266, 730, RegionMotion.swing, [266, 555]),
    ],
    steps: (s) {
      final body = ellipse(440, 560, 185, 105);
      s
        ..draw(groundTr, groundEn, [ground(800)])
        ..draw(
          'Yatay bir oval çiz: tek boynuzlu atın gövdesi.',
          'Draw a flat oval: the unicorn\'s body.',
          [line(body)],
        )
        ..draw(
          'Gövdeden yukarı uzanan iki çizgi çiz: boyun.',
          'Draw two lines going up from the body: the neck.',
          [
            line(
              straight(
                pts([
                  [520, edgeY(body, 520, top: true)],
                  [590, 288],
                ]),
              ),
            ),
            line(
              straight(
                pts([
                  [600, edgeY(body, 600, top: true)],
                  [668, 334],
                ]),
              ),
            ),
          ],
        )
        ..draw(
          'Boynun ucuna uzunca bir at kafası çiz.',
          'Draw a long horse head at the top of the neck.',
          [
            line(
              curve([
                [580, 305],
                [600, 250],
                [660, 222],
                [720, 240],
                [790, 290],
                [800, 330],
                [760, 350],
                [700, 340],
                [665, 335],
              ], closed: true),
            ),
          ],
        )
        ..draw(
          'Alnına sivri bir boynuz, yanına küçük bir kulak çiz.',
          'Draw a pointy horn on its forehead and a little ear beside it.',
          [
            line(
              straight(
                pts([
                  [628, 236],
                  [664, 105],
                  [668, 224],
                ]),
                step: 25,
              ),
            ),
            line(
              straight(
                pts([
                  [598, 254],
                  [584, 196],
                  [622, 238],
                ]),
                step: 25,
              ),
            ),
          ],
        )
        ..draw(
          'Boynuza çizgiler, kafaya göz, burun deliği ve gülümseme çiz.',
          'Draw lines on the horn, and an eye, a nostril and a smile on the '
              'head.',
          [
            for (final y in [200.0, 170.0, 140.0])
              line(
                pts([
                  [638 + (236 - y) * 0.15, y],
                  [664, y - 8],
                ]),
                width: 5,
              ),
            ...eye(708, 272, 11, dx: 2),
            line(circle(780, 312, 5), width: 6),
            smile(762, 326, 20, 8),
          ],
        )
        ..draw(
          'Boynunun arkasına dalgalı bir yele çiz.',
          'Draw a wavy mane along the back of its neck.',
          [
            // Bumps out behind the neck, back in near it, down to the body.
            line(
              curve([
                [598, 250],
                [548, 262],
                [566, 300],
                [522, 322],
                [540, 362],
                [498, 384],
                [515, 424],
                [482, edgeY(body, 482, top: true) + 2],
              ]),
            ),
          ],
        )
        ..draw(
          'Gövdenin altına dört ince bacak çiz.',
          'Draw four thin legs under the body.',
          [
            for (final x in [322.0, 388.0, 498.0, 562.0]) ...[
              line(pillarUnder(body, x, 800, 21)),
              line(
                pts([
                  [x - 21, 780],
                  [x + 21, 780],
                ]),
                width: 6,
              ),
            ],
          ],
        )
        ..draw(
          'Arkasına dalgalı, uzun bir kuyruk çiz.',
          'Draw a long, wavy tail at the back.',
          [
            line(
              curve([
                [270, 520],
                [205, 538],
                [162, 615],
                [178, 712],
                [214, 652],
                [240, 602],
                [265, 590],
              ]),
            ),
          ],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Yelesini ve kuyruğunu gökkuşağı renklerine boya.',
          'Your turn! Colour its mane and tail like a rainbow.',
        );
    },
  ),

  // --- 10: dragon -------------------------------------------------------------
  LessonDraft(
    name: 'dragon_01',
    difficulty: 5,
    titleTr: 'Ejderha',
    titleEn: 'Dragon',
    skills: ['oval', 'triangle', 'curve'],
    preset: AnimPreset.fly,
    regions: [
      box('wing', 200, 180, 540, 470, RegionMotion.flap, [500, 470]),
      box('tail', 60, 560, 300, 780, RegionMotion.swing, [300, 610]),
    ],
    steps: (s) {
      const cx = 470.0, cy = 570.0, rx = 175.0, ry = 100.0, tilt = -15.0;
      final body = tilted(cx, cy, rx, ry, tilt);
      Pt b(double t) => tiltedAt(cx, cy, rx, ry, tilt, t);
      s
        ..draw(groundTr, groundEn, [ground(800)])
        ..draw(
          'Yana yatık büyük bir oval çiz: ejderhanın gövdesi.',
          'Draw a big tilted oval: the dragon\'s body.',
          [line(body)],
        )
        ..draw(
          'Sağ üste bir kafa çiz ve iki çizgiyle gövdeye bağla.',
          'Draw a head at the top right and join it to the body with two '
              'lines.',
          [
            line(
              curve([
                [600, 300],
                [650, 252],
                [740, 250],
                [800, 290],
                [806, 335],
                [750, 356],
                [660, 356],
                [610, 340],
              ], closed: true),
            ),
            line(
              pts([
                xy(b(300)),
                [618, 344],
              ]),
            ),
            line(
              pts([
                xy(b(8)),
                [690, 357],
              ]),
            ),
          ],
        )
        ..draw(
          'Kafaya iki küçük boynuz çiz.',
          'Draw two little horns on its head.',
          [
            line(
              straight(
                pts([
                  [632, 268],
                  [612, 200],
                  [662, 254],
                ]),
                step: 25,
              ),
            ),
            line(
              straight(
                pts([
                  [686, 250],
                  [680, 186],
                  [716, 250],
                ]),
                step: 25,
              ),
            ),
          ],
        )
        ..draw(
          'Sırtına sivri uçlu, kocaman bir kanat çiz.',
          'Draw a huge wing with pointy tips on its back.',
          [
            // A bat wing: a straight front edge up to the top tip, then
            // curved scallops between the tips back down to the body.
            line([
              ...straight(
                pts([
                  xy(b(300)),
                  [470, 300],
                  [330, 195],
                ]),
                step: 30,
              ),
              ...curve([
                [330, 195],
                [352, 300],
                [245, 295],
              ]).skip(1),
              ...curve([
                [245, 295],
                [312, 378],
                [215, 420],
              ]).skip(1),
              ...straight([const Pt(215, 420), b(230)], step: 30).skip(1),
            ]),
          ],
        )
        ..draw(
          'Arkasına ucu ok gibi bir kuyruk çiz.',
          'Draw a tail with an arrow tip at the back.',
          [
            line(
              curve([
                xy(b(197)),
                [220, 640],
                [130, 712],
                [250, 678],
                xy(b(160)),
              ]),
            ),
            line(
              straight(
                pts([
                  [140, 674],
                  [58, 732],
                  [152, 752],
                  [140, 674],
                ]),
                step: 25,
              ),
            ),
          ],
        )
        ..draw(
          'Gövdenin altına iki güçlü bacak çiz.',
          'Draw two strong legs under the body.',
          [
            for (final x in [410.0, 540.0])
              line(legUnder(body, x, 795, 40)),
          ],
        )
        ..draw(
          'Bir göz, bir burun deliği ve bir gülümseme çiz.',
          'Draw an eye, a nostril and a smile.',
          [
            ...eye(700, 296, 13, dx: 3),
            line(circle(784, 306, 5), width: 6),
            smile(752, 326, 28, 12),
          ],
        )
        ..erase()
        ..free(
          'Şimdi sıra sende! Ejderhanın ağzından çıkan alevler çiz.',
          'Your turn! Draw flames coming out of the dragon\'s mouth.',
        );
    },
  ),
];

void main(List<String> args) => writeDrafts(
  args,
  pathId: 'fairy',
  scene: 'fairyland',
  drafts: drafts,
  title: const {'tr': 'Masallar', 'en': 'Fairy Tales'},
  order: 7,
  // A month after space.
  from: '2027-02-15',
);
