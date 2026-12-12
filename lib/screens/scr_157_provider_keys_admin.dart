// GENERATED from the approved prototype: SCR-157 Provider Keys (Admin)
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr157ProviderKeysAdmin extends StatelessWidget {
  const Scr157ProviderKeysAdmin({super.key});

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
                        text: 'Providers'
                )])],
                14,
                400,
                0xFFFFFFFF
              ),
              T(
                'SuperAdmin only • Secrets masked',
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
                              'S',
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
                                    text: 'SMS provider'
                            )])],
                            14,
                            400,
                            0xFF1F2937
                          ),
                          T(
                            'Key ******4f2a',
                            12,
                            400,
                            0xFF6B7280
                    )])),
                    T(
                      'OK',
                      12,
                      400,
                      0xFF0A5C35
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
                              'F',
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
                                    text: 'Firebase push'
                            )])],
                            14,
                            400,
                            0xFF1F2937
                          ),
                          T(
                            'Service account loaded',
                            12,
                            400,
                            0xFF6B7280
                    )])),
                    T(
                      'OK',
                      12,
                      400,
                      0xFF0A5C35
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
                              'E',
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
                                    text: 'Email (SMTP)'
                            )])],
                            14,
                            400,
                            0xFF1F2937
                          ),
                          T(
                            'Password ********',
                            12,
                            400,
                            0xFF6B7280
                    )])),
                    T(
                      'OK',
                      12,
                      400,
                      0xFF0A5C35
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
                              'T',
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
                                    text: 'TURN server'
                            )])],
                            14,
                            400,
                            0xFF1F2937
                          ),
                          T(
                            'Calls relay',
                            12,
                            400,
                            0xFF6B7280
                    )])),
                    T(
                      'Slow',
                      12,
                      400,
                      0xFF8A5200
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
                              'M',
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
                                    text: 'Map provider'
                            )])],
                            14,
                            400,
                            0xFF1F2937
                          ),
                          T(
                            'Google Maps • budget alert on',
                            12,
                            400,
                            0xFF6B7280
                    )])),
                    T(
                      'OK',
                      12,
                      400,
                      0xFF0A5C35
                  )],
                  gap: 10,
                  ax: 'center'
            ))],
            gap: 12
        )),
        const Spacer(
        ),
        Bx(
          h: 64,
          bdT: [
            1,
            0xFFE5E7EB
          ],
          child: Rw(
            [
              Fx(
                100,
                Rw(
                  [
                    T(
                      'Dashboard',
                      12,
                      400,
                      0xFF6B7280
                  )],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
              )),
              Fx(
                100,
                Rw(
                  [
                    T(
                      'Approvals',
                      12,
                      400,
                      0xFF6B7280
                  )],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
              )),
              Fx(
                100,
                Rw(
                  [
                    T(
                      'Payments',
                      12,
                      400,
                      0xFF6B7280
                  )],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
              )),
              Fx(
                100,
                Rw(
                  [
                    T(
                      'Support',
                      12,
                      400,
                      0xFF6B7280
                  )],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
              )),
              Fx(
                100,
                Rw(
                  [
                    T(
                      'More',
                      12,
                      700,
                      0xFF0E7C46
                  )],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
            ))],
            gap: 0,
            ax: 'stretch'
    ))]);
  }
}
