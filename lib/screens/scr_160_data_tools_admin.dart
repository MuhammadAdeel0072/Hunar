// GENERATED from the approved prototype: SCR-160 Data Tools (Admin)
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr160DataToolsAdmin extends StatelessWidget {
  const Scr160DataToolsAdmin({super.key});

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
                        text: 'Data tools'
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
                child: Rw(
                  [
                    T(
                      'Last backup',
                      14,
                      400,
                      0xFF1F2937
                    ),
                    T(
                      'Today 03:00, OK',
                      14,
                      700,
                      0xFF0A5C35
                  )],
                  gap: 10,
                  ax: 'center',
                  mx: 'between'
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
                    T(
                      'Last restore test',
                      14,
                      400,
                      0xFF1F2937
                    ),
                    T(
                      '01 Dec 2026',
                      14,
                      700,
                      0xFF1F2937
                  )],
                  gap: 10,
                  ax: 'center',
                  mx: 'between'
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
                              text: 'Data requests'
                      )])],
                      14,
                      400,
                      0xFF1F2937
                    ),
                    T(
                      '2 export requests • 1 deletion request',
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
                bg: 0xFFFFF3D6,
                r: [
                  12
                ],
                bd: [
                  1,
                  0xFFE5E7EB
                ],
                child: T(
                  'Deletion keeps dispute records with an anonymised identity.',
                  14,
                  400,
                  0xFF8A5200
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
                      'Review deletion request',
                      15,
                      600,
                      0xFFFFFFFF
                  )],
                  gap: 0,
                  ax: 'center',
                  mx: 'center'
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
