// GENERATED from the approved prototype: SCR-016 Force Update
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr016ForceUpdate extends StatelessWidget {
  const Scr016ForceUpdate({super.key});

  @override
  Widget build(BuildContext context) {
    return
    Screen(
      topBg: 0xFFE8F5EE,
      children: [
        Ctr(
          Bx(
            w: 104,
            h: 104,
            mar: [
              72,
              0,
              0,
              0
            ],
            bg: 0xFFE8F5EE,
            r: [
              999
            ],
            child: Rw(
              [
                Bx(
                  w: 76,
                  h: 76,
                  bg: 0xFFCFE8D9,
                  r: [
                    999
                  ],
                  child: Rw(
                    [
                      Nf(
                        Sv(
                          r'''<svg width="38" height="38" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 19V6M6 11l6-6 6 6"/></svg>''',
                          w: 38,
                          h: 38
                    ))],
                    gap: 0,
                    ax: 'center',
                    mx: 'center'
              ))],
              gap: 0,
              ax: 'center',
              mx: 'center'
        ))),
        Bx(
          pad: [
            14,
            28,
            0,
            28
          ],
          child: Cl(
            [
              T(
                'Update required',
                24,
                700,
                0xFF0A5C35,
                ta: 'center'
              ),
              Bx(
                mar: [
                  6,
                  0,
                  0,
                  0
                ],
                child: T(
                  'A new version of Hunar Near Me is available. Please update to continue.',
                  14,
                  400,
                  0xFF6B7280,
                  h: 1.4,
                  ta: 'center'
        ))])),
        Bx(
          pad: [
            14,
            14,
            14,
            14
          ],
          mar: [
            20,
            20,
            0,
            20
          ],
          bg: 0xFFFFFFFF,
          r: [
            16
          ],
          bd: [
            1,
            0xFFE5E7EB
          ],
          child: Cl(
            [
              Bx(
                pad: [
                  0,
                  0,
                  8,
                  0
                ],
                bdB: [
                  1,
                  0xFFF0F1F3
                ],
                child: Rw(
                  [
                    T(
                      'Installed',
                      13,
                      400,
                      0xFF6B7280
                    ),
                    T(
                      '1.0.2',
                      13.5,
                      700,
                      0xFF1F2937
                  )],
                  gap: 10,
                  ax: 'center',
                  mx: 'between'
              )),
              Bx(
                pad: [
                  8,
                  0,
                  0,
                  0
                ],
                child: Rw(
                  [
                    T(
                      'Required',
                      13,
                      400,
                      0xFF6B7280
                    ),
                    T(
                      '1.1.0',
                      13.5,
                      700,
                      0xFF0E7C46
                  )],
                  gap: 10,
                  ax: 'center',
                  mx: 'between'
        ))])),
        const Spacer(
        ),
        Bx(
          pad: [
            0,
            20,
            22,
            20
          ],
          child: Cl(
            [
              Bx(
                h: 54,
                bg: 0xFF0E7C46,
                r: [
                  12
                ],
                child: Rw(
                  [
                    T(
                      'Update on Google Play',
                      15,
                      600,
                      0xFFFFFFFF
                  )],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
    ))]))]);
  }
}
