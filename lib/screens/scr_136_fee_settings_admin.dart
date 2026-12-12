// GENERATED from the approved prototype: SCR-136 Fee Settings (Admin)
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr136FeeSettingsAdmin extends StatelessWidget {
  const Scr136FeeSettingsAdmin({super.key});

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
                        text: 'Fee and merchant'
                )])],
                14,
                400,
                0xFFFFFFFF
              ),
              T(
                'SuperAdmin only',
                12,
                400,
                0xFFFFFFFF
        )])),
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
                    T(
                      'Registration fee',
                      12,
                      400,
                      0xFF6B7280
                    ),
                    T(
                      'Rs. 500',
                      20,
                      700,
                      0xFF0E7C46
                    ),
                    T(
                      'Set Rs. 0 for pilot',
                      12,
                      400,
                      0xFF6B7280
              )])),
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
                              text: 'EasyPaisa'
                      )])],
                      14,
                      400,
                      0xFF1F2937
                    ),
                    T(
                      '0300-0000000 • Hunar Near Me',
                      12,
                      400,
                      0xFF6B7280
              )])),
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
                              text: 'JazzCash'
                      )])],
                      14,
                      400,
                      0xFF1F2937
                    ),
                    T(
                      '0301-0000000 • Hunar Near Me',
                      12,
                      400,
                      0xFF6B7280
              )])),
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
                                    text: 'Zero-fee period'
                            )])],
                            14,
                            400,
                            0xFF1F2937
                          ),
                          T(
                            'Pilot until 31 Jan 2027',
                            12,
                            400,
                            0xFF6B7280
                    )])),
                    Nf(
                      Sw(
                        false
                  ))],
                  gap: 10,
                  ax: 'center'
              )),
              T(
                'Fee changes apply to new submissions only.',
                12,
                400,
                0xFF6B7280
            )],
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
                      'Save (needs TOTP)',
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
