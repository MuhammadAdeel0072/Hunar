// GENERATED from the approved prototype: SCR-035 Sort Options
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr035SortOptions extends StatelessWidget {
  const Scr035SortOptions({super.key});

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
                'Sort by',
                20,
                700,
                0xFF1F2937
              ),
              Bx(
                pad: [
                  12,
                  12,
                  12,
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
                  'Best match',
                  14,
                  400,
                  0xFFFFFFFF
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
                child: T(
                  'Nearest',
                  14,
                  400,
                  0xFF1F2937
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
                child: T(
                  'Highest rated',
                  14,
                  400,
                  0xFF1F2937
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
                child: T(
                  'Most reviewed',
                  14,
                  400,
                  0xFF1F2937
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
                child: T(
                  'Lowest price',
                  14,
                  400,
                  0xFF1F2937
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
                child: T(
                  'Available now',
                  14,
                  400,
                  0xFF1F2937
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
                      'Apply',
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
