# KOG V1.0.4 – Event Visual & UI Polish

Built on KOG V1.0.3 Hotfix 02, preserving its separate standard capture-token and bounty-audit logic.

## Visual updates
- Preparation purchase cards: fixed zones for 43px chess illustration, unit label and compact token icon/price; clipped within the 151px button.
- Volcano tiles: integrated cracked-magma stone texture asset from the approved artwork rather than flat orange squares.
- Meteor target: purple magical targeting seal and falling meteor art. Impact: animated fall, shockwave, flame/debris, fading crater; heavy meteor impact SFX.
- Special events: cinematic illustrated modal with a short Vietnamese narrative and a distinct rule summary for flood, volcano, bounty and meteor.

## Tests to run in Godot 4.7.2
1. Preparation menu at 1220x820: icons and token costs within borders, purchase/cancel navigation.
2. Familiarization, choose each of four events: illustrated dialog opens and closes; no leftover title overlap.
3. Volcano: magma texture readable below chess pieces, gameplay damage unchanged.
4. Meteor: wait for purple 3x3 warning, let 2 turns per team pass, observe falling impact and hear the explosion; verify units removed and turn scheduling continues.
5. Basic campaign: captures still award 5/15/25/45 token normally; bounty pays separately after battle.
6. Windows/Android/Web export after Godot editor import. The runtime was not available in the packaging environment.
