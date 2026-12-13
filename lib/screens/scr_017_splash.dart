// GENERATED from the approved prototype: SCR-017 Splash
// Static UI (no logic). Wire it to Firebase screen by screen; see docs/SCREEN_MAP.md.
import 'package:flutter/material.dart';
import '../core/app_config.dart';
import '../core/ui/ui_kit.dart';

class Scr017Splash extends StatelessWidget {
  const Scr017Splash({super.key});

  @override
  Widget build(BuildContext context) {
    return Screen(topBg: 0xFF0E8A4E, children: [
      Fx(
          100,
          Bx(
              grad: [180, 0xFF0E8A4E, 0xFF0A5C35],
              child: Cl([
                Image.asset(AppConfig.logoAsset,
                    width: 120,
                    height: 120,
                    semanticLabel: 'Hunar Near Me logo'),
                Bx(
                    mar: [18, 0, 0, 0],
                    child: T('Hunar Near Me', 30, 700, 0xFFFFFFFF)),
                T('Skilled help near you', 22, 400, 0xFFFFFFFF),
                Bx(
                    mar: [4, 0, 0, 0],
                    child: T('Find trusted skilled professionals near you', 13,
                        400, 0xFFCFE8D9))
              ], gap: 6, ax: 'center', mx: 'center'))),
      Bx(
          pad: [0, 0, 26, 0],
          bg: 0xFF0A5C35,
          child: Cl([
            Bx(
                pad: [0, 0, 12, 0],
                child: Rw([
                  Bx(w: 8, h: 8, bg: 0xFFFFFFFF, r: [999]),
                  Bx(w: 8, h: 8, bg: 0x80FFFFFF, r: [999]),
                  Bx(w: 8, h: 8, bg: 0x40FFFFFF, r: [999])
                ], gap: 6, ax: 'center', mx: 'center')),
            T('Checking for updates • ${AppConfig.versionLabel}', 12, 400,
                0xFFCFE8D9,
                ta: 'center')
          ]))
    ]);
  }
}
