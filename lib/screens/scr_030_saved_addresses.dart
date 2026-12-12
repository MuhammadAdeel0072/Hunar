// GENERATED from the approved prototype: SCR-030 Saved Addresses
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr030SavedAddresses extends StatelessWidget {
  const Scr030SavedAddresses({super.key});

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
                'Saved addresses',
                20,
                700,
                0xFF1F2937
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
                child: Rw(
                  [
                    Nf(
                      Bx(
                        w: 44,
                        h: 44,
                        bg: 0xFFE8F5EE,
                        r: [
                          12
                        ],
                        child: Rw(
                          [
                            T(
                              'H',
                              14,
                              700,
                              0xFF0E7C46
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
                                    text: 'Home'
                            )])],
                            14,
                            400,
                            0xFF1F2937
                          ),
                          T(
                            'Block R, Johar Town, Lahore',
                            12,
                            400,
                            0xFF6B7280
                    )])),
                    T(
                      'Default',
                      12,
                      400,
                      0xFF0E7C46
                  )],
                  gap: 10,
                  ax: 'center'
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
                  12
                ],
                bd: [
                  1,
                  0xFFE5E7EB
                ],
                child: Rw(
                  [
                    Nf(
                      Bx(
                        w: 44,
                        h: 44,
                        bg: 0xFFE8F5EE,
                        r: [
                          12
                        ],
                        child: Rw(
                          [
                            T(
                              'W',
                              14,
                              700,
                              0xFF0E7C46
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
                                    text: 'Work'
                            )])],
                            14,
                            400,
                            0xFF1F2937
                          ),
                          T(
                            'Gulberg III, Lahore',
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
                    Nf(
                      Bx(
                        w: 44,
                        h: 44,
                        bg: 0xFFE8F5EE,
                        r: [
                          12
                        ],
                        child: Rw(
                          [
                            T(
                              'O',
                              14,
                              700,
                              0xFF0E7C46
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
                                    text: 'Other'
                            )])],
                            14,
                            400,
                            0xFF1F2937
                          ),
                          T(
                            'Bahria Town Phase 4, Rawalpindi',
                            12,
                            400,
                            0xFF6B7280
                  )]))],
                  gap: 10,
                  ax: 'center'
            ))],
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
                      'Add new address',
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
