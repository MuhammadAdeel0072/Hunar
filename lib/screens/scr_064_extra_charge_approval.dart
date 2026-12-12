// GENERATED from the approved prototype: SCR-064 Extra Charge Approval
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr064ExtraChargeApproval extends StatelessWidget {
  const Scr064ExtraChargeApproval({super.key});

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
                              text: 'Extra charge'
                      )])],
                      14,
                      400,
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
        )),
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
                    Cl(
                      [
                        Bx(
                          w: 46,
                          h: 46,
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
                                  text: 'Ali Raza'
                          )])],
                          14,
                          400,
                          0xFF1F2937
                        ),
                        T(
                          'asks for an extra charge',
                          12,
                          400,
                          0xFF6B7280
                )]))],
                gap: 12,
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
            12,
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
              T(
                'Reason',
                12,
                400,
                0xFF6B7280
              ),
              Bx(
                mar: [
                  4,
                  0,
                  0,
                  0
                ],
                child: T(
                  'Motor capacitor needed replacement.',
                  14.5,
                  400,
                  0xFF1F2937
        ))])),
        Bx(
          pad: [
            14,
            14,
            14,
            14
          ],
          mar: [
            12,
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
                  T(
                    'Booked price',
                    14,
                    400,
                    0xFF6B7280
                  ),
                  T(
                    'Rs. 450',
                    14,
                    700,
                    0xFF1F2937
                )],
                gap: 10,
                ax: 'center',
                mx: 'between'
              ),
              Bx(
                mar: [
                  8,
                  0,
                  0,
                  0
                ],
                child: Rw(
                  [
                    T(
                      'Extra charge',
                      14,
                      400,
                      0xFF6B7280
                    ),
                    T(
                      '+ Rs. 350',
                      14,
                      700,
                      0xFFB26A00
                  )],
                  gap: 10,
                  ax: 'center',
                  mx: 'between'
              )),
              Bx(
                pad: [
                  10,
                  0,
                  0,
                  0
                ],
                mar: [
                  10,
                  0,
                  0,
                  0
                ],
                bdT: [
                  1,
                  0xFFE5E7EB
                ],
                child: Rw(
                  [
                    T(
                      'New total',
                      14,
                      700,
                      0xFF1F2937
                    ),
                    T(
                      'Rs. 800',
                      24,
                      700,
                      0xFF0E7C46
                  )],
                  gap: 10,
                  ax: 'center',
                  mx: 'between'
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
                'If you reject, the original price of Rs. 450 stays.',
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
          bdT: [
            1,
            0xFFE5E7EB
          ],
          child: Cl(
            [
              Bx(
                h: 52,
                bg: 0xFF0E7C46,
                r: [
                  12
                ],
                child: Rw(
                  [
                    T(
                      'Approve',
                      15,
                      600,
                      0xFFFFFFFF
                  )],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
              )),
              Bx(
                h: 46,
                mar: [
                  10,
                  0,
                  0,
                  0
                ],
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
                    T(
                      'Reject',
                      15,
                      600,
                      0xFF0E7C46
                  )],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
    ))]))]);
  }
}
