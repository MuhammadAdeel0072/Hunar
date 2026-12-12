// GENERATED from the approved prototype: SCR-068 Job Receipt
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr068JobReceipt extends StatelessWidget {
  const Scr068JobReceipt({super.key});

  @override
  Widget build(BuildContext context) {
    return
    Screen(
      topBg: 0xFF0E7C46,
      children: [
        Bx(
          pad: [
            16,
            16,
            16,
            16
          ],
          bg: 0xFF0E7C46,
          r: [
            0,
            0,
            22,
            22
          ],
          child: Cl(
            [
              Rw(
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
                        T(
                          'Receipt',
                          18,
                          700,
                          0xFFFFFFFF
                        ),
                        T(
                          'No. HNM-2026-004211',
                          12,
                          400,
                          0xFFCFE8D9
                )]))],
                gap: 10,
                ax: 'center'
        )])),
        Bx(
          pad: [
            18,
            16,
            18,
            16
          ],
          mar: [
            16,
            16,
            16,
            16
          ],
          bg: 0xFFFFFFFF,
          r: [
            18
          ],
          bd: [
            1,
            0xFFE5E7EB
          ],
          child: Cl(
            [
              Cl(
                [
                  Ctr(
                    Bx(
                      w: 52,
                      h: 52,
                      bg: 0xFFE8F5EE,
                      r: [
                        999
                      ],
                      child: Rw(
                        [
                          Nf(
                            Sv(
                              r'''<svg width="28" height="28" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 12l5 5 9-10"/></svg>''',
                              w: 28,
                              h: 28
                        ))],
                        gap: 0,
                        ax: 'center',
                        mx: 'center'
                  ))),
                  Bx(
                    mar: [
                      8,
                      0,
                      0,
                      0
                    ],
                    child: T(
                      'Job completed',
                      16,
                      700,
                      0xFF1F2937,
                      ta: 'center'
                  )),
                  T(
                    '08 Dec 2026, 6:10 pm (PKT)',
                    12,
                    400,
                    0xFF6B7280,
                    ta: 'center'
              )]),
              Bx(
                mar: [
                  14,
                  0,
                  0,
                  0
                ],
                child: Cl(
                  [
                    Bx(
                      pad: [
                        9,
                        0,
                        9,
                        0
                      ],
                      bdB: [
                        1,
                        0xFFE5E7EB
                      ],
                      child: Rw(
                        [
                          T(
                            'Service',
                            13,
                            400,
                            0xFF6B7280
                          ),
                          T(
                            'Fan repair',
                            14,
                            500,
                            0xFF1F2937
                        )],
                        gap: 10,
                        ax: 'center',
                        mx: 'between'
                    )),
                    Bx(
                      pad: [
                        9,
                        0,
                        9,
                        0
                      ],
                      bdB: [
                        1,
                        0xFFE5E7EB
                      ],
                      child: Rw(
                        [
                          T(
                            'Worker',
                            13,
                            400,
                            0xFF6B7280
                          ),
                          T(
                            'Ali Raza',
                            14,
                            500,
                            0xFF1F2937
                        )],
                        gap: 10,
                        ax: 'center',
                        mx: 'between'
                    )),
                    Bx(
                      pad: [
                        9,
                        0,
                        9,
                        0
                      ],
                      bdB: [
                        1,
                        0xFFE5E7EB
                      ],
                      child: Rw(
                        [
                          T(
                            'Customer',
                            13,
                            400,
                            0xFF6B7280
                          ),
                          T(
                            'Sana Malik',
                            14,
                            500,
                            0xFF1F2937
                        )],
                        gap: 10,
                        ax: 'center',
                        mx: 'between'
                    )),
                    Bx(
                      pad: [
                        9,
                        0,
                        9,
                        0
                      ],
                      bdB: [
                        1,
                        0xFFE5E7EB
                      ],
                      child: Rw(
                        [
                          T(
                            'Location',
                            13,
                            400,
                            0xFF6B7280
                          ),
                          T(
                            'Johar Town, Lahore',
                            14,
                            500,
                            0xFF1F2937
                        )],
                        gap: 10,
                        ax: 'center',
                        mx: 'between'
                    )),
                    Bx(
                      pad: [
                        9,
                        0,
                        9,
                        0
                      ],
                      bdB: [
                        1,
                        0xFFE5E7EB
                      ],
                      child: Rw(
                        [
                          T(
                            'Payment',
                            13,
                            400,
                            0xFF6B7280
                          ),
                          T(
                            'Paid directly (cash)',
                            14,
                            500,
                            0xFF1F2937
                        )],
                        gap: 10,
                        ax: 'center',
                        mx: 'between'
              ))])),
              Bx(
                mar: [
                  14,
                  0,
                  0,
                  0
                ],
                child: Rw(
                  [
                    T(
                      'Total agreed',
                      15,
                      700,
                      0xFF1F2937
                    ),
                    T(
                      'Rs. 450',
                      24,
                      700,
                      0xFF0E7C46
                  )],
                  gap: 10,
                  ax: 'center',
                  mx: 'between'
        ))])),
        Bx(
          pad: [
            0,
            24,
            0,
            24
          ],
          child: T(
            'This receipt is a record of the agreed price. Hunar Near Me does not hold payments.',
            12,
            400,
            0xFF6B7280,
            ta: 'center'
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
          bdT: [
            1,
            0xFFE5E7EB
          ],
          child: Rw(
            [
              Bx(
                h: 50,
                bg: 0xFFFFFFFF,
                r: [
                  12
                ],
                bd: [
                  1.5,
                  0xFF0E7C46
                ],
                child: Rw(
                  [
                    Nf(
                      Sv(
                        r'''<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 4v11M7 11l5 5 5-5M5 20h14"/></svg>''',
                        w: 18,
                        h: 18
                    )),
                    T(
                      'Download',
                      15,
                      600,
                      0xFF0E7C46
                  )],
                  gap: 8,
                  ax: 'center',
                  mx: 'center'
              )),
              Bx(
                h: 50,
                bg: 0xFF0E7C46,
                r: [
                  12
                ],
                child: Rw(
                  [
                    Nf(
                      Sv(
                        r'''<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="18" cy="5" r="2.5"/><circle cx="6" cy="12" r="2.5"/><circle cx="18" cy="19" r="2.5"/><path d="M8.2 10.8l7.6-4.6M8.2 13.2l7.6 4.6"/></svg>''',
                        w: 18,
                        h: 18
                    )),
                    T(
                      'Share PDF',
                      15,
                      600,
                      0xFFFFFFFF
                  )],
                  gap: 8,
                  ax: 'center',
                  mx: 'center'
            ))],
            gap: 10,
            ax: 'center'
    ))]);
  }
}
