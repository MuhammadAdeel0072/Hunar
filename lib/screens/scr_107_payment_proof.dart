// GENERATED from the approved prototype: SCR-107 Payment Proof
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr107PaymentProof extends StatelessWidget {
  const Scr107PaymentProof({super.key});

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
                          'Payment proof',
                          18,
                          700,
                          0xFFFFFFFF
                        ),
                        T(
                          'Tell us how you paid',
                          12,
                          400,
                          0xFFCFE8D9
                )]))],
                gap: 10,
                ax: 'center'
        )])),
        Bx(
          mar: [
            14,
            16,
            6,
            16
          ],
          child: T(
            'Payment method',
            12,
            600,
            0xFF374151
        )),
        Bx(
          pad: [
            0,
            16,
            0,
            16
          ],
          child: Rw(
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
                  'EasyPaisa',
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
                  'JazzCash',
                  13,
                  600,
                  0xFF374151
            ))],
            gap: 8,
            ax: 'center'
        )),
        Bx(
          mar: [
            12,
            16,
            0,
            16
          ],
          child: Cl(
            [
              Bx(
                mar: [
                  0,
                  0,
                  6,
                  0
                ],
                child: T(
                  'Transaction reference',
                  12,
                  600,
                  0xFF374151
              )),
              Bx(
                h: 52,
                pad: [
                  0,
                  14,
                  0,
                  14
                ],
                bg: 0xFFFFFFFF,
                r: [
                  14
                ],
                bd: [
                  1,
                  0xFFE5E7EB
                ],
                child: Rw(
                  [
                    Nf(
                      Sv(
                        r'''<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="6" width="18" height="13" rx="2"/><path d="M3 10h18M7 15h4"/></svg>''',
                        w: 20,
                        h: 20
                    )),
                    T(
                      '12345678901',
                      14,
                      400,
                      0xFF111827
                  )],
                  gap: 10,
                  ax: 'center'
        ))])),
        Bx(
          mar: [
            12,
            16,
            0,
            16
          ],
          child: Cl(
            [
              Bx(
                mar: [
                  0,
                  0,
                  6,
                  0
                ],
                child: T(
                  'Amount (PKR)',
                  12,
                  600,
                  0xFF374151
              )),
              Bx(
                h: 52,
                pad: [
                  0,
                  14,
                  0,
                  14
                ],
                bg: 0xFFF9FAFB,
                r: [
                  14
                ],
                bd: [
                  1,
                  0xFFE5E7EB
                ],
                child: Rw(
                  [
                    T(
                      'Rs. 500',
                      14,
                      400,
                      0xFF9CA3AF
                  )],
                  gap: 10,
                  ax: 'center'
        ))])),
        Bx(
          mar: [
            12,
            16,
            0,
            16
          ],
          child: Cl(
            [
              Bx(
                mar: [
                  0,
                  0,
                  6,
                  0
                ],
                child: T(
                  'Payment date',
                  12,
                  600,
                  0xFF374151
              )),
              Bx(
                h: 52,
                pad: [
                  0,
                  14,
                  0,
                  14
                ],
                bg: 0xFFFFFFFF,
                r: [
                  14
                ],
                bd: [
                  1,
                  0xFFE5E7EB
                ],
                child: Rw(
                  [
                    Nf(
                      Sv(
                        r'''<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="5" width="18" height="16" rx="2"/><path d="M3 10h18M8 3v4M16 3v4"/></svg>''',
                        w: 20,
                        h: 20
                    )),
                    T(
                      '08 Dec 2026',
                      14,
                      400,
                      0xFF111827
                  )],
                  gap: 10,
                  ax: 'center'
        ))])),
        Bx(
          mar: [
            12,
            16,
            0,
            16
          ],
          child: Cl(
            [
              Bx(
                mar: [
                  0,
                  0,
                  6,
                  0
                ],
                child: T(
                  'Screenshot (optional)',
                  12,
                  600,
                  0xFF374151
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
                  14
                ],
                bd: [
                  1,
                  0xFFE5E7EB
                ],
                child: Rw(
                  [
                    Bx(
                      w: 52,
                      h: 64,
                      grad: [
                        135,
                        0xFFDDE5E0,
                        0xFFC9D6CE
                      ],
                      r: [
                        8
                    ]),
                    Fx(
                      100,
                      Cl(
                        [
                          Rt(
                            [
                              TextSpan(
                                style: ts(
                                  13.5,
                                  700,
                                  null
                                ),
                                children: [
                                  TextSpan(
                                    text: 'receipt.jpg'
                            )])],
                            14,
                            400,
                            0xFF1F2937
                          ),
                          T(
                            'Stored privately',
                            12,
                            400,
                            0xFF6B7280
                    )])),
                    Nf(
                      Sv(
                        r'''<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#D93025" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M4 7h16M9 7V4h6v3M6 7l1 13h10l1-13"/></svg>''',
                        w: 20,
                        h: 20
                  ))],
                  gap: 12,
                  ax: 'center'
        ))])),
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
                  r'''<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M12 11v5M12 8h.01"/></svg>''',
                  w: 16,
                  h: 16
              )),
              T(
                'We check every payment against the merchant statement. A screenshot alone is not proof.',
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
                      'Submit',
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
