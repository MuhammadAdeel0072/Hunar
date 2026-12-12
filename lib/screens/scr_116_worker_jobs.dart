// GENERATED from the approved prototype: SCR-116 Worker Jobs
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr116WorkerJobs extends StatelessWidget {
  const Scr116WorkerJobs({super.key});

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
                'My jobs',
                20,
                700,
                0xFF1F2937
              ),
              Rw(
                [
                  Bx(
                    pad: [
                      6,
                      12,
                      6,
                      12
                    ],
                    bg: 0xFF0E7C46,
                    r: [
                      12
                    ],
                    bd: [
                      1,
                      0xFFE5E7EB
                    ],
                    child: T(
                      'Active',
                      14,
                      400,
                      0xFFFFFFFF
                  )),
                  Bx(
                    pad: [
                      6,
                      12,
                      6,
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
                    child: T(
                      'Upcoming',
                      14,
                      400,
                      0xFF1F2937
                  )),
                  Bx(
                    pad: [
                      6,
                      12,
                      6,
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
                    child: T(
                      'History',
                      14,
                      400,
                      0xFF1F2937
                ))],
                gap: 10,
                ax: 'center'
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
                    Rw(
                      [
                        T(
                          'Fan repair',
                          14,
                          700,
                          0xFF1F2937
                        ),
                        T(
                          'Rs. 450',
                          14,
                          700,
                          0xFF0E7C46
                      )],
                      gap: 10,
                      ax: 'center',
                      mx: 'between'
                    ),
                    T(
                      'Sana Malik • Johar Town • Today, 5 pm',
                      12,
                      400,
                      0xFF6B7280
                    ),
                    Bx(
                      mar: [
                        6,
                        0,
                        0,
                        0
                      ],
                      child: T(
                        'Confirmed',
                        12,
                        600,
                        0xFF0A5C35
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
                    Rw(
                      [
                        T(
                          'Switch repair',
                          14,
                          700,
                          0xFF1F2937
                        ),
                        T(
                          'Rs. 300',
                          14,
                          700,
                          0xFF0E7C46
                      )],
                      gap: 10,
                      ax: 'center',
                      mx: 'between'
                    ),
                    T(
                      'Hassan Ali • Model Town • Tomorrow, 10 am',
                      12,
                      400,
                      0xFF6B7280
                    ),
                    Bx(
                      mar: [
                        6,
                        0,
                        0,
                        0
                      ],
                      child: T(
                        'Scheduled',
                        12,
                        600,
                        0xFF8A5200
            ))]))],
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
                      'Requests',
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
                      'Jobs',
                      12,
                      700,
                      0xFF0E7C46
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
                      'Chats',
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
                      'Profile',
                      12,
                      400,
                      0xFF6B7280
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
