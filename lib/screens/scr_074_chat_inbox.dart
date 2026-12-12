// GENERATED from the approved prototype: SCR-074 Chat Inbox
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/ui/ui_kit.dart';

class Scr074ChatInbox extends StatelessWidget {
  const Scr074ChatInbox({super.key});

  @override
  Widget build(BuildContext context) {
    return
    Screen(
      topBg: 0xFFFFFFFF,
      children: [
        Bx(
          pad: [
            18,
            16,
            0,
            16
          ],
          child: Rw(
            [
              T(
                'Chats',
                24,
                700,
                0xFF1F2937
              ),
              Nf(
                Sv(
                  r'''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#374151" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="11" cy="11" r="7"/><path d="M20 20l-4-4"/></svg>''',
                  w: 24,
                  h: 24
            ))],
            gap: 10,
            ax: 'center',
            mx: 'between'
        )),
        Bx(
          pad: [
            12,
            16,
            12,
            16
          ],
          child: Rw(
            [
              Bx(
                pad: [
                  8,
                  14,
                  8,
                  14
                ],
                bg: 0xFFE8F5EE,
                r: [
                  18
                ],
                bd: [
                  1.5,
                  0xFF0E7C46
                ],
                child: T(
                  'All',
                  13,
                  600,
                  0xFF0A5C35
              )),
              Bx(
                pad: [
                  8,
                  14,
                  8,
                  14
                ],
                bg: 0xFFFFFFFF,
                r: [
                  18
                ],
                bd: [
                  1,
                  0xFFE5E7EB
                ],
                child: T(
                  'Unread 2',
                  13,
                  600,
                  0xFF374151
              )),
              Bx(
                pad: [
                  8,
                  14,
                  8,
                  14
                ],
                bg: 0xFFFFFFFF,
                r: [
                  18
                ],
                bd: [
                  1,
                  0xFFE5E7EB
                ],
                child: T(
                  'Pinned',
                  13,
                  600,
                  0xFF374151
              )),
              Bx(
                pad: [
                  8,
                  14,
                  8,
                  14
                ],
                bg: 0xFFFFFFFF,
                r: [
                  18
                ],
                bd: [
                  1,
                  0xFFE5E7EB
                ],
                child: T(
                  'Archived',
                  13,
                  600,
                  0xFF374151
            ))],
            gap: 8,
            ax: 'center'
        )),
        Bx(
          pad: [
            12,
            16,
            12,
            16
          ],
          bdB: [
            1,
            0xFFF0F1F3
          ],
          child: Rw(
            [
              Nf(
                St(
                  [
                    Cl(
                      [
                        Bx(
                          w: 50,
                          h: 50,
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
                    ))]),
                    Ps(
                      Bx(
                        w: 12,
                        h: 12,
                        bg: 0xFF1FA45F,
                        r: [
                          999
                        ],
                        bd: [
                          2,
                          0xFFFFFFFF
                      ]),
                      r: 0,
                      b: 0,
                      w: 12,
                      h: 12
              )])),
              Fx(
                100,
                Cl(
                  [
                    Rw(
                      [
                        T(
                          'Ali Raza',
                          15,
                          700,
                          0xFF1F2937
                        ),
                        T(
                          '10:42',
                          11.5,
                          400,
                          0xFF0E7C46
                      )],
                      gap: 10,
                      ax: 'center',
                      mx: 'between'
                    ),
                    Bx(
                      mar: [
                        2,
                        0,
                        0,
                        0
                      ],
                      child: Rw(
                        [
                          T(
                            'Photo of the fan attached',
                            13,
                            400,
                            0xFF6B7280,
                            ml: 1
                          ),
                          Bx(
                            h: 20,
                            pad: [
                              0,
                              5,
                              0,
                              5
                            ],
                            bg: 0xFF0E7C46,
                            r: [
                              10
                            ],
                            child: Rw(
                              [
                                T(
                                  '2',
                                  11,
                                  700,
                                  0xFFFFFFFF
                              )],
                              gap: 0,
                              ax: 'center',
                              mx: 'center'
                        ))],
                        gap: 10,
                        ax: 'center',
                        mx: 'between'
            ))]))],
            gap: 12,
            ax: 'center'
        )),
        Bx(
          pad: [
            12,
            16,
            12,
            16
          ],
          bdB: [
            1,
            0xFFF0F1F3
          ],
          child: Rw(
            [
              Nf(
                Cl(
                  [
                    Bx(
                      w: 50,
                      h: 50,
                      bg: 0xFFE8F5EE,
                      r: [
                        999
                      ],
                      child: Rw(
                        [
                          T(
                            'B',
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
                    Rw(
                      [
                        T(
                          'Bilal Ahmed',
                          15,
                          700,
                          0xFF1F2937
                        ),
                        T(
                          '09:15',
                          11.5,
                          400,
                          0xFF6B7280
                      )],
                      gap: 10,
                      ax: 'center',
                      mx: 'between'
                    ),
                    Bx(
                      mar: [
                        2,
                        0,
                        0,
                        0
                      ],
                      child: Rw(
                        [
                          T(
                            'I can come at 6 pm',
                            13,
                            400,
                            0xFF6B7280,
                            ml: 1
                          ),
                          Nf(
                            Sv(
                              r'''<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#9CA3AF" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M9 3h6l-1 6 3 3v2H7v-2l3-3zM12 14v7"/></svg>''',
                              w: 14,
                              h: 14
                        ))],
                        gap: 10,
                        ax: 'center',
                        mx: 'between'
            ))]))],
            gap: 12,
            ax: 'center'
        )),
        Bx(
          pad: [
            12,
            16,
            12,
            16
          ],
          bdB: [
            1,
            0xFFF0F1F3
          ],
          child: Rw(
            [
              Nf(
                Cl(
                  [
                    Bx(
                      w: 50,
                      h: 50,
                      bg: 0xFFE8F5EE,
                      r: [
                        999
                      ],
                      child: Rw(
                        [
                          T(
                            'K',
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
                    Rw(
                      [
                        T(
                          'Kamran Shah',
                          15,
                          700,
                          0xFF1F2937
                        ),
                        T(
                          'Yesterday',
                          11.5,
                          400,
                          0xFF6B7280
                      )],
                      gap: 10,
                      ax: 'center',
                      mx: 'between'
                    ),
                    Bx(
                      mar: [
                        2,
                        0,
                        0,
                        0
                      ],
                      child: Rw(
                        [
                          T(
                            'Voice note 0:24',
                            13,
                            400,
                            0xFF6B7280,
                            ml: 1
                        )],
                        gap: 10,
                        ax: 'center',
                        mx: 'between'
            ))]))],
            gap: 12,
            ax: 'center'
        )),
        Bx(
          pad: [
            12,
            16,
            12,
            16
          ],
          bdB: [
            1,
            0xFFF0F1F3
          ],
          child: Rw(
            [
              Nf(
                Cl(
                  [
                    Bx(
                      w: 50,
                      h: 50,
                      bg: 0xFFE8F5EE,
                      r: [
                        999
                      ],
                      child: Rw(
                        [
                          T(
                            'U',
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
                    Rw(
                      [
                        T(
                          'Usman Tariq',
                          15,
                          700,
                          0xFF1F2937
                        ),
                        T(
                          '06 Dec',
                          11.5,
                          400,
                          0xFF6B7280
                      )],
                      gap: 10,
                      ax: 'center',
                      mx: 'between'
                    ),
                    Bx(
                      mar: [
                        2,
                        0,
                        0,
                        0
                      ],
                      child: Rw(
                        [
                          T(
                            'Thanks, see you tomorrow',
                            13,
                            400,
                            0xFF6B7280,
                            ml: 1
                        )],
                        gap: 10,
                        ax: 'center',
                        mx: 'between'
            ))]))],
            gap: 12,
            ax: 'center'
        )),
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
                      'Home',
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
                      r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="11" cy="11" r="7"/><path d="M20 20l-4-4"/></svg>''',
                      w: 22,
                      h: 22
                    ),
                    T(
                      'Search',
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
                      r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#6B7280" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M3 13l3-8h12l3 8v6H3zM3 13h5l1 3h6l1-3h5"/></svg>''',
                      w: 22,
                      h: 22
                    ),
                    T(
                      'Requests',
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
                      r'''<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#0E7C46" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="8" r="4"/><path d="M4 21c0-4 3.5-7 8-7s8 3 8 7"/></svg>''',
                      w: 22,
                      h: 22
                    ),
                    T(
                      'Chats',
                      11,
                      600,
                      0xFF0E7C46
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
                      'Profile',
                      11,
                      500,
                      0xFF6B7280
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
