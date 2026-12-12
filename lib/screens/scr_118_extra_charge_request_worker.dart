// GENERATED from the approved prototype: SCR-118 Extra Charge Request (Worker)
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr118ExtraChargeRequestWorker extends StatelessWidget {
  const Scr118ExtraChargeRequestWorker({super.key});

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
                          'Extra charge',
                          18,
                          700,
                          0xFFFFFFFF
                        ),
                        T(
                          'Fan repair • No. 2231',
                          12,
                          400,
                          0xFFCFE8D9
                )]))],
                gap: 10,
                ax: 'center'
        )])),
        Bx(
          pad: [
            14,
            14,
            14,
            14
          ],
          mar: [
            14,
            16,
            0,
            16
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
              Rw(
                [
                  Nf(
                    Bx(
                      w: 44,
                      h: 44,
                      bg: 0xFFE8F5EE,
                      r: [
                        999
                      ],
                      child: Rw(
                        [
                          T(
                            'S',
                            14,
                            700,
                            0xFF0A5C35
                        )],
                        gap: 0,
                        ax: 'center',
                        mx: 'center'
                  ))),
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
                                  text: 'Sana Malik'
                          )])],
                          14,
                          400,
                          0xFF1F2937
                        ),
                        T(
                          'Booked price Rs. 450',
                          12,
                          400,
                          0xFF6B7280
                )]))],
                gap: 12,
                ax: 'center'
        )])),
        Bx(
          mar: [
            18,
            16,
            12,
            16
          ],
          child: T(
            'Extra amount',
            13.5,
            700,
            0xFF1F2937,
            ta: 'center'
        )),
        Rw(
          [
            Bx(
              w: 48,
              h: 48,
              r: [
                999
              ],
              bd: [
                1.5,
                0xFF0E7C46
              ],
              child: Rw(
                [
                  Nf(
                    Sv(
                      r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 12h14"/></svg>''',
                      w: 22,
                      h: 22
                ))],
                gap: 0,
                ax: 'center',
                mx: 'center'
            )),
            Cl(
              [
                T(
                  'Rs. 350',
                  38,
                  700,
                  0xFF0E7C46,
                  h: 1,
                  ta: 'center'
                ),
                T(
                  'PKR',
                  12,
                  400,
                  0xFF6B7280,
                  ta: 'center'
            )]),
            Bx(
              w: 48,
              h: 48,
              r: [
                999
              ],
              bd: [
                1.5,
                0xFF0E7C46
              ],
              child: Rw(
                [
                  Nf(
                    Sv(
                      r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 5v14M5 12h14"/></svg>''',
                      w: 22,
                      h: 22
                ))],
                gap: 0,
                ax: 'center',
                mx: 'center'
          ))],
          gap: 22,
          ax: 'center',
          mx: 'center'
        ),
        Bx(
          pad: [
            16,
            16,
            0,
            16
          ],
          child: Wp(
            [
              Bx(
                pad: [
                  9,
                  14,
                  9,
                  14
                ],
                bg: 0xFF0E7C46,
                r: [
                  18
                ],
                child: T(
                  'Extra parts',
                  13,
                  600,
                  0xFFFFFFFF
              )),
              Bx(
                pad: [
                  9,
                  14,
                  9,
                  14
                ],
                bg: 0xFFFFFFFF,
                r: [
                  18
                ],
                bd: [
                  1,
                  0xFFD1D5DB
                ],
                child: T(
                  'More work',
                  13,
                  600,
                  0xFF374151
              )),
              Bx(
                pad: [
                  9,
                  14,
                  9,
                  14
                ],
                bg: 0xFFFFFFFF,
                r: [
                  18
                ],
                bd: [
                  1,
                  0xFFD1D5DB
                ],
                child: T(
                  'Other',
                  13,
                  600,
                  0xFF374151
            ))],
            gap: 8,
            rgap: 8
        )),
        Bx(
          h: 84,
          pad: [
            12,
            14,
            12,
            14
          ],
          mar: [
            12,
            16,
            0,
            16
          ],
          r: [
            14
          ],
          bd: [
            1.5,
            0xFFD1D5DB
          ],
          child: T(
            'Motor capacitor needed replacement.',
            14,
            400,
            0xFF1F2937
        )),
        Bx(
          pad: [
            10,
            12,
            10,
            12
          ],
          mar: [
            12,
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
                  r'''<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#B26A00" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M12 11v5M12 8h.01"/></svg>''',
                  w: 18,
                  h: 18
              )),
              T(
                'The customer must approve before the price changes. New total: Rs. 800.',
                12.5,
                400,
                0xFF7A5200,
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
                      'Send to customer',
                      15,
                      600,
                      0xFFFFFFFF
                  )],
                  gap: 10,
                  ax: 'center',
                  mx: 'center'
    ))]))]);
  }
}
