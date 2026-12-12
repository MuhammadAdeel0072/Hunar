// GENERATED from the approved prototype: SCR-165 Terms and Conditions
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr165TermsAndConditions extends StatelessWidget {
  const Scr165TermsAndConditions({super.key});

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
            16,
            16
          ],
          child: Cl(
            [
              T(
                'Terms and Conditions',
                20,
                700,
                0xFF1F2937
              ),
              T(
                'Version 1.2 • 05 Dec 2026',
                12,
                400,
                0xFF6B7280
              ),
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
                              text: '1. Using the app'
                      )])],
                      14,
                      400,
                      0xFF1F2937
                    ),
                    Bx(
                      mar: [
                        4,
                        0,
                        0,
                        0
                      ],
                      child: T(
                        'Workers are independent providers. Hunar Near Me connects customers and workers.',
                        13,
                        400,
                        0xFF1F2937
              ))])),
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
                              text: '2. Prices and payment'
                      )])],
                      14,
                      400,
                      0xFF1F2937
                    ),
                    Bx(
                      mar: [
                        4,
                        0,
                        0,
                        0
                      ],
                      child: T(
                        'Payment is made directly between customer and worker in this release.',
                        13,
                        400,
                        0xFF1F2937
              ))])),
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
                              text: '3. Accounts'
                      )])],
                      14,
                      400,
                      0xFF1F2937
                    ),
                    Bx(
                      mar: [
                        4,
                        0,
                        0,
                        0
                      ],
                      child: T(
                        'One account per mobile number and role. Keep your OTP private.',
                        13,
                        400,
                        0xFF1F2937
            ))]))],
            gap: 12
        )),
        const Spacer(
        ),
        Bx(
          pad: [
            16,
            16,
            16,
            16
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
                      'Accept',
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
