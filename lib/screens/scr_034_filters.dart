// GENERATED from the approved prototype: SCR-034 Filters
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr034Filters extends StatelessWidget {
  const Scr034Filters({super.key});

  @override
  Widget build(BuildContext context) {
    return
    Screen(
      topBg: 0xFFF4F7F5,
      children: [
        Fx(
          100,
          Bx(
            pad: [
              16,
              16,
              16,
              16
            ],
            bg: 0xFFF4F7F5,
            child: T(
              'Search results',
              14,
              400,
              0xFF6B7280
        ))),
        Bx(
          pad: [
            16,
            16,
            28,
            16
          ],
          r: [
            20,
            20,
            0,
            0
          ],
          bdT: [
            1,
            0xFFE5E7EB
          ],
          child: Cl(
            [
              T(
                'Filters',
                20,
                700,
                0xFF1F2937
              ),
              T(
                'Minimum rating',
                12,
                400,
                0xFF6B7280
              ),
              Rw(
                [
                  Bx(
                    pad: [
                      6,
                      12,
                      6,
                      12
                    ],
                    bg: 0xFFFFFFFF,
                    r: [
                      12
                    ],
                    bd: [
                      1,
                      0xFFE5E7EB
                    ],
                    child: T(
                      'Any',
                      14,
                      400,
                      0xFF1F2937
                  )),
                  Bx(
                    pad: [
                      6,
                      12,
                      6,
                      12
                    ],
                    bg: 0xFF0E7C46,
                    r: [
                      12
                    ],
                    bd: [
                      1,
                      0xFFE5E7EB
                    ],
                    child: T(
                      '4+',
                      14,
                      400,
                      0xFFFFFFFF
                  )),
                  Bx(
                    pad: [
                      6,
                      12,
                      6,
                      12
                    ],
                    bg: 0xFFFFFFFF,
                    r: [
                      12
                    ],
                    bd: [
                      1,
                      0xFFE5E7EB
                    ],
                    child: T(
                      '4.5+',
                      14,
                      400,
                      0xFF1F2937
                ))],
                gap: 10,
                ax: 'center'
              ),
              T(
                'Price range',
                12,
                400,
                0xFF6B7280
              ),
              Bx(
                h: 52,
                pad: [
                  0,
                  14,
                  0,
                  14
                ],
                r: [
                  12
                ],
                bd: [
                  1,
                  0xFFE5E7EB
                ],
                child: Rw(
                  [
                    T(
                      'Rs. 300 to Rs. 1,000',
                      14,
                      400,
                      0xFF6B7280
                  )],
                  gap: 0,
                  ax: 'center'
              )),
              T(
                'Radius',
                12,
                400,
                0xFF6B7280
              ),
              Rw(
                [
                  Bx(
                    pad: [
                      6,
                      12,
                      6,
                      12
                    ],
                    bg: 0xFFFFFFFF,
                    r: [
                      12
                    ],
                    bd: [
                      1,
                      0xFFE5E7EB
                    ],
                    child: T(
                      '5 km',
                      14,
                      400,
                      0xFF1F2937
                  )),
                  Bx(
                    pad: [
                      6,
                      12,
                      6,
                      12
                    ],
                    bg: 0xFF0E7C46,
                    r: [
                      12
                    ],
                    bd: [
                      1,
                      0xFFE5E7EB
                    ],
                    child: T(
                      '10 km',
                      14,
                      400,
                      0xFFFFFFFF
                  )),
                  Bx(
                    pad: [
                      6,
                      12,
                      6,
                      12
                    ],
                    bg: 0xFFFFFFFF,
                    r: [
                      12
                    ],
                    bd: [
                      1,
                      0xFFE5E7EB
                    ],
                    child: T(
                      '25 km',
                      14,
                      400,
                      0xFF1F2937
                ))],
                gap: 10,
                ax: 'center'
              ),
              Bx(
                pad: [
                  12,
                  12,
                  12,
                  12
                ],
                bg: 0xFFFFFFFF,
                r: [
                  12
                ],
                bd: [
                  1,
                  0xFFE5E7EB
                ],
                child: Rw(
                  [
                    Fx(
                      100,
                      T(
                        'Verified only',
                        14,
                        400,
                        0xFF1F2937
                    )),
                    Nf(
                      Sw(
                        true
                  ))],
                  gap: 10,
                  ax: 'center'
              )),
              Bx(
                pad: [
                  12,
                  12,
                  12,
                  12
                ],
                bg: 0xFFFFFFFF,
                r: [
                  12
                ],
                bd: [
                  1,
                  0xFFE5E7EB
                ],
                child: Rw(
                  [
                    Fx(
                      100,
                      T(
                        'Available now',
                        14,
                        400,
                        0xFF1F2937
                    )),
                    Nf(
                      Sw(
                        true
                  ))],
                  gap: 10,
                  ax: 'center'
              )),
              Bx(
                h: 52,
                bg: 0xFF0E7C46,
                r: [
                  12
                ],
                child: Rw(
                  [
                    T(
                      'Show 12 workers',
                      15,
                      600,
                      0xFFFFFFFF
                  )],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
            ))],
            gap: 12
    ))]);
  }
}
