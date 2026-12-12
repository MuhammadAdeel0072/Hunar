// GENERATED from the approved prototype: SCR-086 Chat Search
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr086ChatSearch extends StatelessWidget {
  const Scr086ChatSearch({super.key});

  @override
  Widget build(BuildContext context) {
    return
    Screen(
      topBg: 0xFFFFFFFF,
      children: [
        Bx(
          pad: [
            14,
            12,
            14,
            12
          ],
          bg: 0xFFFFFFFF,
          bdB: [
            1,
            0xFFE5E7EB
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
                Bx(
                  h: 44,
                  pad: [
                    0,
                    14,
                    0,
                    14
                  ],
                  bg: 0xFFF3F4F6,
                  r: [
                    22
                  ],
                  child: Rw(
                    [
                      Nf(
                        Sv(
                          r'''<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="11" cy="11" r="7"/><path d="M20 20l-4-4"/></svg>''',
                          w: 18,
                          h: 18
                      )),
                      T(
                        'fan',
                        15,
                        400,
                        0xFF1F2937
                    )],
                    gap: 8,
                    ax: 'center'
              ))),
              Nf(
                Sv(
                  r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#374151" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M6 15l6-6 6 6"/></svg>''',
                  w: 22,
                  h: 22
              )),
              Nf(
                Sv(
                  r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#374151" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M6 9l6 6 6-6"/></svg>''',
                  w: 22,
                  h: 22
            ))],
            gap: 10,
            ax: 'center'
        )),
        Bx(
          pad: [
            12,
            16,
            4,
            16
          ],
          child: Rt(
            [
              TextSpan(
                style: ts(
                  null,
                  700,
                  0xFF111827
                ),
                children: [
                  TextSpan(
                    text: '3 messages'
              )]),
              TextSpan(
                text: ' found'
            )],
            13,
            400,
            0xFF6B7280
        )),
        Bx(
          pad: [
            12,
            16,
            12,
            16
          ],
          bdB: [
            1,
            0xFFF0F1F3
          ],
          child: Rw(
            [
              Nf(
                Cl(
                  [
                    Bx(
                      w: 40,
                      h: 40,
                      bg: 0xFFE8F5EE,
                      r: [
                        999
                      ],
                      child: Rw(
                        [
                          T(
                            'A',
                            14,
                            700,
                            0xFF0A5C35
                        )],
                        gap: 0,
                        ax: 'center',
                        mx: 'center'
              ))])),
              Fx(
                100,
                Cl(
                  [
                    Rw(
                      [
                        T(
                          'Ali Raza',
                          14,
                          700,
                          0xFF1F2937
                        ),
                        T(
                          '10:42',
                          12,
                          400,
                          0xFF6B7280
                      )],
                      gap: 10,
                      ax: 'center',
                      mx: 'between'
                    ),
                    Bx(
                      mar: [
                        2,
                        0,
                        0,
                        0
                      ],
                      child: Cl(
                        [
                          T(
                            'Photo of the',
                            14,
                            400,
                            0xFF1F2937
                          ),
                          Bx(
                            bg: 0xFFFFF3D6,
                            child: T(
                              'fan',
                              14,
                              700,
                              0xFF1F2937
                          )),
                          T(
                            'attached',
                            14,
                            400,
                            0xFF1F2937
            )]))]))],
            gap: 12,
            ax: 'center'
        )),
        Bx(
          pad: [
            12,
            16,
            12,
            16
          ],
          bdB: [
            1,
            0xFFF0F1F3
          ],
          child: Rw(
            [
              Nf(
                Cl(
                  [
                    Bx(
                      w: 40,
                      h: 40,
                      bg: 0xFFE8F5EE,
                      r: [
                        999
                      ],
                      child: Rw(
                        [
                          T(
                            'Y',
                            14,
                            700,
                            0xFF0A5C35
                        )],
                        gap: 0,
                        ax: 'center',
                        mx: 'center'
              ))])),
              Fx(
                100,
                Cl(
                  [
                    Rw(
                      [
                        T(
                          'You',
                          14,
                          700,
                          0xFF1F2937
                        ),
                        T(
                          '10:40',
                          12,
                          400,
                          0xFF6B7280
                      )],
                      gap: 10,
                      ax: 'center',
                      mx: 'between'
                    ),
                    Bx(
                      mar: [
                        2,
                        0,
                        0,
                        0
                      ],
                      child: Cl(
                        [
                          T(
                            'My',
                            14,
                            400,
                            0xFF1F2937
                          ),
                          Bx(
                            bg: 0xFFFFF3D6,
                            child: T(
                              'fan',
                              14,
                              700,
                              0xFF1F2937
                          )),
                          T(
                            'makes a loud noise',
                            14,
                            400,
                            0xFF1F2937
            )]))]))],
            gap: 12,
            ax: 'center'
        )),
        Bx(
          pad: [
            12,
            16,
            12,
            16
          ],
          bdB: [
            1,
            0xFFF0F1F3
          ],
          child: Rw(
            [
              Nf(
                Cl(
                  [
                    Bx(
                      w: 40,
                      h: 40,
                      bg: 0xFFE8F5EE,
                      r: [
                        999
                      ],
                      child: Rw(
                        [
                          T(
                            'A',
                            14,
                            700,
                            0xFF0A5C35
                        )],
                        gap: 0,
                        ax: 'center',
                        mx: 'center'
              ))])),
              Fx(
                100,
                Cl(
                  [
                    Rw(
                      [
                        T(
                          'Ali Raza',
                          14,
                          700,
                          0xFF1F2937
                        ),
                        T(
                          '10:38',
                          12,
                          400,
                          0xFF6B7280
                      )],
                      gap: 10,
                      ax: 'center',
                      mx: 'between'
                    ),
                    Bx(
                      mar: [
                        2,
                        0,
                        0,
                        0
                      ],
                      child: Cl(
                        [
                          T(
                            'Is the',
                            14,
                            400,
                            0xFF1F2937
                          ),
                          Bx(
                            bg: 0xFFFFF3D6,
                            child: T(
                              'fan',
                              14,
                              700,
                              0xFF1F2937
                          )),
                          T(
                            'new?',
                            14,
                            400,
                            0xFF1F2937
            )]))]))],
            gap: 12,
            ax: 'center'
    ))]);
  }
}
