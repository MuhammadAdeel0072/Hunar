// GENERATED from the approved prototype: SCR-156 System Settings (Admin)
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr156SystemSettingsAdmin extends StatelessWidget {
  const Scr156SystemSettingsAdmin({super.key});

  @override
  Widget build(BuildContext context) {
    return
    Screen(
      topBg: 0xFF0A5C35,
      children: [
        Bx(
          pad: [
            16,
            16,
            14,
            16
          ],
          bg: 0xFF0A5C35,
          child: Cl(
            [
              T(
                'System settings',
                21,
                700,
                0xFFFFFFFF
              ),
              Bx(
                mar: [
                  10,
                  0,
                  0,
                  0
                ],
                child: Rw(
                  [
                    Bx(
                      pad: [
                        5,
                        10,
                        5,
                        10
                      ],
                      bg: 0x24FFFFFF,
                      r: [
                        14
                      ],
                      child: Rw(
                        [
                          Nf(
                            Sv(
                              r'''<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6z"/><path d="M8.5 12l2.5 2.5 4.5-5"/></svg>''',
                              w: 14,
                              h: 14
                          )),
                          T(
                            'SuperAdmin',
                            12,
                            400,
                            0xFFFFFFFF
                        )],
                        gap: 6,
                        ax: 'center'
                    )),
                    Bx(
                      pad: [
                        5,
                        10,
                        5,
                        10
                      ],
                      bg: 0x24FFFFFF,
                      r: [
                        14
                      ],
                      child: Rw(
                        [
                          Nf(
                            Sv(
                              r'''<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/></svg>''',
                              w: 14,
                              h: 14
                          )),
                          T(
                            '29:10',
                            12,
                            400,
                            0xFFFFFFFF
                        )],
                        gap: 6,
                        ax: 'center'
                  ))],
                  gap: 8,
                  ax: 'center'
        ))])),
        Bx(
          pad: [
            2,
            14,
            2,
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
              Bx(
                pad: [
                  14,
                  0,
                  14,
                  0
                ],
                bdB: [
                  1,
                  0xFFF0F1F3
                ],
                child: Rw(
                  [
                    T(
                      'Default service radius',
                      14.5,
                      400,
                      0xFF1F2937
                    ),
                    T(
                      '10 km',
                      14,
                      700,
                      0xFF0E7C46
                  )],
                  gap: 10,
                  ax: 'center',
                  mx: 'between'
              )),
              Bx(
                pad: [
                  14,
                  0,
                  14,
                  0
                ],
                bdB: [
                  1,
                  0xFFF0F1F3
                ],
                child: Rw(
                  [
                    T(
                      'Request expiry',
                      14.5,
                      400,
                      0xFF1F2937
                    ),
                    T(
                      '15 min',
                      14,
                      700,
                      0xFF0E7C46
                  )],
                  gap: 10,
                  ax: 'center',
                  mx: 'between'
              )),
              Bx(
                pad: [
                  14,
                  0,
                  14,
                  0
                ],
                bdB: [
                  1,
                  0xFFF0F1F3
                ],
                child: Rw(
                  [
                    T(
                      'Counter-offer rounds',
                      14.5,
                      400,
                      0xFF1F2937
                    ),
                    T(
                      '3 per side',
                      14,
                      700,
                      0xFF0E7C46
                  )],
                  gap: 10,
                  ax: 'center',
                  mx: 'between'
              )),
              Bx(
                pad: [
                  14,
                  0,
                  14,
                  0
                ],
                bdB: [
                  1,
                  0xFFF0F1F3
                ],
                child: Rw(
                  [
                    T(
                      'Image upload limit',
                      14.5,
                      400,
                      0xFF1F2937
                    ),
                    T(
                      '10 MB',
                      14,
                      700,
                      0xFF0E7C46
                  )],
                  gap: 10,
                  ax: 'center',
                  mx: 'between'
              )),
              Bx(
                pad: [
                  14,
                  0,
                  14,
                  0
                ],
                bdB: [
                  1,
                  0xFFF0F1F3
                ],
                child: Rw(
                  [
                    T(
                      'OTP attempts per hour',
                      14.5,
                      400,
                      0xFF1F2937
                    ),
                    T(
                      '5',
                      14,
                      700,
                      0xFF0E7C46
                  )],
                  gap: 10,
                  ax: 'center',
                  mx: 'between'
        ))])),
        Bx(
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
          bg: 0xFFFFFFFF,
          r: [
            16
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
                              text: 'Maintenance mode'
                      )])],
                      14,
                      400,
                      0xFF1F2937
                    ),
                    T(
                      'Shows a maintenance screen to users',
                      12,
                      400,
                      0xFF6B7280
              )])),
              Nf(
                Bx(
                  w: 44,
                  h: 26,
                  bg: 0xFFD1D5DB,
                  r: [
                    13
                  ],
                  child: St(
                    [
                      Ps(
                        Bx(
                          w: 20,
                          h: 20,
                          bg: 0xFFFFFFFF,
                          r: [
                            999
                        ]),
                        l: 3,
                        t: 3,
                        w: 20,
                        h: 20
            )])))],
            gap: 10,
            ax: 'center'
        )),
        Bx(
          pad: [
            12,
            20,
            12,
            20
          ],
          child: T(
            'Changes are logged and apply within 60 seconds.',
            12,
            400,
            0xFF6B7280
        )),
        const Spacer(
        ),
        Bx(
          mar: [
            0,
            16,
            12,
            16
          ],
          child: Cl(
            [
              Bx(
                h: 50,
                bg: 0xFF0E7C46,
                r: [
                  12
                ],
                child: Rw(
                  [
                    T(
                      'Save changes',
                      15,
                      600,
                      0xFFFFFFFF
                  )],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
        ))])),
        const Spacer(
        ),
        Bx(
          h: 68,
          bg: 0xFFFFFFFF,
          bdT: [
            1,
            0xFFE5E7EB
          ],
          child: Rw(
            [
              Fx(
                100,
                Cl(
                  [
                    Sv(
                      r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M3 11l9-8 9 8M5 10v10h14V10"/></svg>''',
                      w: 22,
                      h: 22
                    ),
                    T(
                      'Dashboard',
                      11,
                      500,
                      0xFF6B7280
                  )],
                  gap: 3,
                  ax: 'center',
                  mx: 'center'
              )),
              Fx(
                100,
                Cl(
                  [
                    Sv(
                      r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="8" r="4"/><path d="M4 21c0-4 3.5-7 8-7s8 3 8 7"/></svg>''',
                      w: 22,
                      h: 22
                    ),
                    T(
                      'Approvals',
                      11,
                      500,
                      0xFF6B7280
                  )],
                  gap: 3,
                  ax: 'center',
                  mx: 'center'
              )),
              Fx(
                100,
                Cl(
                  [
                    Sv(
                      r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="5" width="18" height="16" rx="2"/><path d="M3 10h18M8 3v4M16 3v4"/></svg>''',
                      w: 22,
                      h: 22
                    ),
                    T(
                      'Payments',
                      11,
                      500,
                      0xFF6B7280
                  )],
                  gap: 3,
                  ax: 'center',
                  mx: 'center'
              )),
              Fx(
                100,
                Cl(
                  [
                    Sv(
                      r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M12 11v5M12 8h.01"/></svg>''',
                      w: 22,
                      h: 22
                    ),
                    T(
                      'Support',
                      11,
                      500,
                      0xFF6B7280
                  )],
                  gap: 3,
                  ax: 'center',
                  mx: 'center'
              )),
              Fx(
                100,
                Cl(
                  [
                    Sv(
                      r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M9 5l7 7-7 7"/></svg>''',
                      w: 22,
                      h: 22
                    ),
                    T(
                      'More',
                      11,
                      600,
                      0xFF0E7C46
                  )],
                  gap: 3,
                  ax: 'center',
                  mx: 'center'
            ))],
            gap: 0,
            ax: 'stretch'
    ))]);
  }
}
