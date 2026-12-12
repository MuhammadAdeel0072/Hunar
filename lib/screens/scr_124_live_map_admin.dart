// GENERATED from the approved prototype: SCR-124 Live Map (Admin)
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr124LiveMapAdmin extends StatelessWidget {
  const Scr124LiveMapAdmin({super.key});

  @override
  Widget build(BuildContext context) {
    return
    Screen(
      topBg: 0xFF0A5C35,
      children: [
        Bx(
          pad: [
            20,
            20,
            20,
            20
          ],
          bg: 0xFF0A5C35,
          child: Cl(
            [
              Rt(
                [
                  TextSpan(
                    style: ts(
                      null,
                      700,
                      null
                    ),
                    children: [
                      TextSpan(
                        text: 'Live map'
                )])],
                14,
                400,
                0xFFFFFFFF
              ),
              T(
                'Operations • Session 20:15',
                12,
                400,
                0xFFFFFFFF
        )])),
        Fx(
          100,
          Bx(
            bg: 0xFFDDEFE5,
            child: St(
              [
                Ps(
                  Bx(
                    w: 28,
                    h: 28,
                    bg: 0xFF0E7C46,
                    r: [
                      999
                    ],
                    bd: [
                      3,
                      0xFFFFFFFF
                    ],
                    child: T(
                      '8',
                      12,
                      400,
                      0xFFFFFFFF,
                      h: 1.83,
                      ta: 'center'
                  )),
                  l: 60,
                  t: 120,
                  w: 28,
                  h: 28
                ),
                Ps(
                  Bx(
                    w: 28,
                    h: 28,
                    bg: 0xFF0E7C46,
                    r: [
                      999
                    ],
                    bd: [
                      3,
                      0xFFFFFFFF
                    ],
                    child: T(
                      '5',
                      12,
                      400,
                      0xFFFFFFFF,
                      h: 1.83,
                      ta: 'center'
                  )),
                  l: 200,
                  t: 260,
                  w: 28,
                  h: 28
                ),
                Ps(
                  Bx(
                    w: 20,
                    h: 20,
                    bg: 0xFFB26A00,
                    r: [
                      999
                    ],
                    bd: [
                      3,
                      0xFFFFFFFF
                  ]),
                  l: 260,
                  t: 140,
                  w: 20,
                  h: 20
                ),
                Ps(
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
                        T(
                          'Workers 312',
                          14,
                          400,
                          0xFF1F2937
                        ),
                        T(
                          'Active jobs 14',
                          14,
                          400,
                          0xFF1F2937
                      )],
                      gap: 16,
                      ax: 'center'
                  )),
                  l: 16,
                  t: 16
        )]))),
        Bx(
          pad: [
            12,
            12,
            12,
            12
          ],
          mar: [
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
          child: Cl(
            [
              Rt(
                [
                  TextSpan(
                    style: ts(
                      null,
                      700,
                      null
                    ),
                    children: [
                      TextSpan(
                        text: 'Cluster: Johar Town'
                )])],
                14,
                400,
                0xFF1F2937
              ),
              T(
                '8 workers available, 2 active jobs',
                12,
                400,
                0xFF6B7280
        )])),
        const Spacer(
        ),
        Bx(
          h: 64,
          bdT: [
            1,
            0xFFE5E7EB
          ],
          child: Rw(
            [
              Fx(
                100,
                Rw(
                  [
                    T(
                      'Dashboard',
                      12,
                      400,
                      0xFF6B7280
                  )],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
              )),
              Fx(
                100,
                Rw(
                  [
                    T(
                      'Approvals',
                      12,
                      400,
                      0xFF6B7280
                  )],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
              )),
              Fx(
                100,
                Rw(
                  [
                    T(
                      'Payments',
                      12,
                      400,
                      0xFF6B7280
                  )],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
              )),
              Fx(
                100,
                Rw(
                  [
                    T(
                      'Support',
                      12,
                      400,
                      0xFF6B7280
                  )],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
              )),
              Fx(
                100,
                Rw(
                  [
                    T(
                      'More',
                      12,
                      700,
                      0xFF0E7C46
                  )],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
            ))],
            gap: 0,
            ax: 'stretch'
    ))]);
  }
}
