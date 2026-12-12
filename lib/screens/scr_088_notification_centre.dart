// GENERATED from the approved prototype: SCR-088 Notification Centre
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr088NotificationCentre extends StatelessWidget {
  const Scr088NotificationCentre({super.key});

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
              Rw(
                [
                  T(
                    'Notifications',
                    20,
                    700,
                    0xFF1F2937
                  ),
                  T(
                    'Mark all read',
                    12,
                    600,
                    0xFF0E7C46
                )],
                gap: 10,
                ax: 'center',
                mx: 'between'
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
                      'All',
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
                      'Offers',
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
                      'Bookings',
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
                      'Chat',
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
                bg: 0xFFE8F5EE,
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
                                    text: 'New offer: Rs. 400'
                            )])],
                            14,
                            400,
                            0xFF1F2937
                          ),
                          T(
                            'Ali Raza replied to Fan repair • 2 min',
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
                bg: 0xFFE8F5EE,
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
                              'B',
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
                                    text: 'Worker is on the way'
                            )])],
                            14,
                            400,
                            0xFF1F2937
                          ),
                          T(
                            'Track Ali live • 10 min',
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
                              'C',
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
                                    text: 'New message'
                            )])],
                            14,
                            400,
                            0xFF1F2937
                          ),
                          T(
                            'Bilal: I can come at 6 pm • 1 hr',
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
                              'R',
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
                                    text: 'Reminder'
                            )])],
                            14,
                            400,
                            0xFF1F2937
                          ),
                          T(
                            'Visit tomorrow at 10:00 am • 24 hr',
                            12,
                            400,
                            0xFF6B7280
                  )]))],
                  gap: 10,
                  ax: 'center'
            ))],
            gap: 12
        )),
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
                      'Home',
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
                      'Search',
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
