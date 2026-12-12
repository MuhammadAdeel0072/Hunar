// GENERATED from the approved prototype: SCR-008 Worker Base Point
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr008WorkerBasePoint extends StatelessWidget {
  const Scr008WorkerBasePoint({super.key});

  @override
  Widget build(BuildContext context) {
    return
    Screen(
      topBg: 0xFFFFFFFF,
      children: [
        Bx(
          pad: [
            16,
            16,
            0,
            16
          ],
          child: Rw(
            [
              Nf(
                Sv(
                  r'''<svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="#0A5C35" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M15 5l-7 7 7 7"/></svg>''',
                  w: 26,
                  h: 26
              )),
              Fx(
                100,
                Cl(
                  [
                    T(
                      'Register as Worker',
                      20,
                      700,
                      0xFF0A5C35
                    ),
                    T(
                      'Step 3 of 5 • Location',
                      12,
                      400,
                      0xFF6B7280
            )]))],
            gap: 10,
            ax: 'center'
        )),
        Bx(
          pad: [
            12,
            16,
            0,
            16
          ],
          child: Rw(
            [
              Fx(
                100,
                Bx(
                  h: 5,
                  bg: 0xFF0E7C46,
                  r: [
                    3
              ])),
              Fx(
                100,
                Bx(
                  h: 5,
                  bg: 0xFF0E7C46,
                  r: [
                    3
              ])),
              Fx(
                100,
                Bx(
                  h: 5,
                  bg: 0xFF0E7C46,
                  r: [
                    3
              ])),
              Fx(
                100,
                Bx(
                  h: 5,
                  bg: 0xFFE5E7EB,
                  r: [
                    3
              ])),
              Fx(
                100,
                Bx(
                  h: 5,
                  bg: 0xFFE5E7EB,
                  r: [
                    3
            ]))],
            gap: 6,
            ax: 'center'
        )),
        Bx(
          pad: [
            16,
            16,
            0,
            16
          ],
          child: Cl(
            [
              T(
                'Where do you work from?',
                19,
                700,
                0xFF1F2937
              ),
              Bx(
                mar: [
                  2,
                  0,
                  0,
                  0
                ],
                child: T(
                  'Customers within your radius can send you requests',
                  13,
                  400,
                  0xFF6B7280
        ))])),
        Bx(
          mar: [
            12,
            0,
            0,
            0
          ],
          child: Cl(
            [
              Bx(
                h: 230,
                mar: [
                  0,
                  16,
                  0,
                  16
                ],
                r: [
                  16
                ],
                bd: [
                  1,
                  0xFFE5E7EB
                ],
                clip: true,
                child: Cl(
                  [
                    Sv(
                      r'''<svg width="100%" height="100%" viewBox="0 0 358 230" preserveAspectRatio="xMidYMid slice" style="position:absolute;inset:0"><rect width="358" height="230" fill="#F2F0E9"/><rect x="20" y="20" width="90" height="70" rx="6" fill="#E4E1D6"/><rect x="130" y="20" width="80" height="70" rx="6" fill="#E4E1D6"/><rect x="240" y="20" width="98" height="70" rx="6" fill="#E4E1D6"/><rect x="20" y="130" width="90" height="80" rx="6" fill="#CDE7C9"/><rect x="240" y="130" width="98" height="80" rx="6" fill="#E4E1D6"/><rect x="0" y="104" width="358" height="12" fill="#fff"/><rect x="0" y="222" width="358" height="12" fill="#fff"/><rect x="116" y="0" width="12" height="230" fill="#fff"/><rect x="222" y="0" width="12" height="230" fill="#fff"/><rect x="0" y="108" width="358" height="8" fill="#FDE5A0" opacity=".0"/><circle cx="170" cy="112" r="40" fill="#0E7C46" fill-opacity=".14"/><ellipse cx="170" cy="122" rx="8" ry="3" fill="#000" fill-opacity=".25"/><path d="M170 122C156 104 150 96 150 86a20 20 0 0 1 40 0c0 10-6 18-20 36z" fill="#0E7C46" stroke="#fff" stroke-width="2"/><circle cx="170" cy="86" r="7" fill="#fff"/></svg>'''
        )]))])),
        Bx(
          mar: [
            14,
            20,
            0,
            20
          ],
          child: Cl(
            [
              Rw(
                [
                  T(
                    'Service radius',
                    14,
                    700,
                    0xFF1F2937
                  ),
                  T(
                    '10 km',
                    18,
                    700,
                    0xFF0E7C46
                )],
                gap: 10,
                ax: 'center',
                mx: 'between'
              ),
              Bx(
                h: 6,
                mar: [
                  16,
                  0,
                  8,
                  0
                ],
                bg: 0xFFE5E7EB,
                r: [
                  3
                ],
                child: St(
                  [
                    Cl(
                      [
                        Bx(
                          wf: 0.2,
                          h: 6,
                          bg: 0xFF0E7C46,
                          r: [
                            3
                    ])]),
                    Ps(
                      Bx(
                        w: 22,
                        h: 22,
                        mar: [
                          0,
                          0,
                          0,
                          -11
                        ],
                        bg: 0xFF0E7C46,
                        r: [
                          999
                        ],
                        bd: [
                          3,
                          0xFFFFFFFF
                      ]),
                      t: -8,
                      w: 22,
                      h: 22
              )])),
              Rw(
                [
                  T(
                    '1 km',
                    12,
                    400,
                    0xFF6B7280
                  ),
                  T(
                    '50 km',
                    12,
                    400,
                    0xFF6B7280
                )],
                gap: 10,
                ax: 'center',
                mx: 'between'
        )])),
        Bx(
          mar: [
            12,
            16,
            0,
            16
          ],
          child: Rw(
            [
              Nf(
                Sv(
                  r'''<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6z"/><path d="M8.5 12l2.5 2.5 4.5-5"/></svg>''',
                  w: 16,
                  h: 16
              )),
              T(
                'Customers see only your area, never your exact address.',
                12,
                400,
                0xFF6B7280,
                h: 1.4
            )],
            gap: 8,
            ax: 'center'
        )),
        const Spacer(
        ),
        Bx(
          pad: [
            12,
            16,
            18,
            16
          ],
          bg: 0xFFFFFFFF,
          bdT: [
            1,
            0xFFE5E7EB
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
                      'Continue',
                      15,
                      600,
                      0xFFFFFFFF
                    ),
                    Nf(
                      Sv(
                        r'''<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 12h14M13 6l6 6-6 6"/></svg>''',
                        w: 20,
                        h: 20
                  ))],
                  gap: 10,
                  ax: 'center',
                  mx: 'center'
    ))]))]);
  }
}
