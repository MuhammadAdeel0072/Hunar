// GENERATED from the approved prototype: SCR-072 Help and Support
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr072HelpAndSupport extends StatelessWidget {
  const Scr072HelpAndSupport({super.key});

  @override
  Widget build(BuildContext context) {
    return
    Screen(
      topBg: 0xFF0E7C46,
      children: [
        Bx(
          pad: [
            14,
            12,
            14,
            12
          ],
          bg: 0xFF0E7C46,
          child: Rw(
            [
              Nf(
                Sv(
                  r'''<svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M15 5l-7 7 7 7"/></svg>''',
                  w: 26,
                  h: 26
              )),
              Fx(
                100,
                Cl(
                  [
                    Rt(
                      [
                        TextSpan(
                          style: ts(
                            17,
                            700,
                            null
                          ),
                          children: [
                            TextSpan(
                              text: 'Help and support'
                      )])],
                      14,
                      400,
                      0xFFFFFFFF
                    ),
                    T(
                      'We are here to help',
                      12,
                      400,
                      0xFFCFE8D9
            )]))],
            gap: 10,
            ax: 'center'
        )),
        Bx(
          h: 46,
          pad: [
            0,
            14,
            0,
            14
          ],
          mar: [
            14,
            16,
            0,
            16
          ],
          bg: 0xFFF3F4F6,
          r: [
            23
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
                'Search help',
                14,
                400,
                0xFF6B7280
            )],
            gap: 8,
            ax: 'center'
        )),
        Bx(
          pad: [
            12,
            12,
            12,
            12
          ],
          mar: [
            12,
            16,
            0,
            16
          ],
          bg: 0xFFE8F5EE,
          r: [
            16
          ],
          child: Cl(
            [
              Rw(
                [
                  Nf(
                    Sv(
                      r'''<svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 4h4l2 5-2.5 1.5a11 11 0 0 0 5 5L15 13l5 2v4a2 2 0 0 1-2 2A16 16 0 0 1 3 6a2 2 0 0 1 2-2z"/></svg>''',
                      w: 26,
                      h: 26
                  )),
                  Fx(
                    100,
                    Cl(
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
                                  text: 'Need a person?'
                          )])],
                          14,
                          400,
                          0xFF1F2937
                        ),
                        T(
                          'Create a ticket. We reply in the app.',
                          12,
                          400,
                          0xFF6B7280
                  )])),
                  T(
                    'Contact',
                    13,
                    600,
                    0xFF0E7C46
                )],
                gap: 12,
                ax: 'center'
        )])),
        Bx(
          pad: [
            8,
            20,
            0,
            20
          ],
          child: Cl(
            [
              Bx(
                pad: [
                  14,
                  4,
                  14,
                  4
                ],
                bdB: [
                  1,
                  0xFFF0F1F3
                ],
                child: Cl(
                  [
                    Rw(
                      [
                        T(
                          'How do offers work?',
                          14.5,
                          700,
                          0xFF1F2937
                        ),
                        Nf(
                          Sv(
                            r'''<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M6 9l6 6 6-6"/></svg>''',
                            w: 18,
                            h: 18
                      ))],
                      gap: 10,
                      ax: 'center',
                      mx: 'between'
                    ),
                    Bx(
                      mar: [
                        6,
                        0,
                        0,
                        0
                      ],
                      child: T(
                        'Workers accept or counter your price. You choose one and the price is locked.',
                        13,
                        400,
                        0xFF6B7280,
                        h: 1.5
              ))])),
              Bx(
                pad: [
                  14,
                  4,
                  14,
                  4
                ],
                bdB: [
                  1,
                  0xFFF0F1F3
                ],
                child: Cl(
                  [
                    Rw(
                      [
                        T(
                          'Is my location private?',
                          14.5,
                          700,
                          0xFF1F2937
                        ),
                        Nf(
                          Sv(
                            r'''<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M9 5l7 7-7 7"/></svg>''',
                            w: 18,
                            h: 18
                      ))],
                      gap: 10,
                      ax: 'center',
                      mx: 'between'
              )])),
              Bx(
                pad: [
                  14,
                  4,
                  14,
                  4
                ],
                bdB: [
                  1,
                  0xFFF0F1F3
                ],
                child: Cl(
                  [
                    Rw(
                      [
                        T(
                          'How do I pay my worker?',
                          14.5,
                          700,
                          0xFF1F2937
                        ),
                        Nf(
                          Sv(
                            r'''<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M9 5l7 7-7 7"/></svg>''',
                            w: 18,
                            h: 18
                      ))],
                      gap: 10,
                      ax: 'center',
                      mx: 'between'
        )]))])),
        Bx(
          pad: [
            10,
            12,
            10,
            12
          ],
          mar: [
            14,
            16,
            0,
            16
          ],
          bg: 0xFFFFF3D6,
          r: [
            12
          ],
          child: Rw(
            [
              Nf(
                Sv(
                  r'''<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#B26A00" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6z"/><path d="M8.5 12l2.5 2.5 4.5-5"/></svg>''',
                  w: 18,
                  h: 18
              )),
              T(
                'Never share your OTP and never pay outside the agreed terms.',
                12.5,
                400,
                0xFF7A5200,
                h: 1.4
            )],
            gap: 8,
            ax: 'center'
    ))]);
  }
}
