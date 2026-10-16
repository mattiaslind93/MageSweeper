# Målade UI-föremål och jämnt belyst mark — 2026-09-24

Referens för UI: `06-sparsam-skogsmagi.png` och `design-language-v2.md`.
Genererat med Image Gen och integrerat som separata spelresurser.
Originalkoncepten och tidigare markbild finns kvar.

## UI-spriteark

Resultat: `assets/sprites/ui/forest-tools-keyed-v1.png`.
Tre separata bilder skärs ur arket och magentabakgrunden avkodas till alpha
innan mipmaps skapas. Ingen text eller räknare är inbakad i bilderna.

Prompt:

> Use case: stylized-concept. Make ONE landscape game HUD sprite atlas deriving the hand-painted objects from the provided approved MageSweeper UI concept. EXACTLY THREE isolated objects in separate equally wide columns with generous empty padding between and around every object. Left: the illustrated little corked glass potion bottle, straight front view, amber cork, delicate ivory glass rim/highlights, faint desaturated teal glass body, completely EMPTY inside, no purple liquid yet because game fills it dynamically, no tag. Center: the same carved oval weathered slate-grey rune stone shown bottom right of reference, three-quarter view, engraved mint luminous curled wisp symbol, small warm shadowed base, restrained brushy mint glow, no surrounding chalk circle. Right: a folded tiny hand-painted cream parchment woodland map with a few irregular brown trail dashes and one star, slightly asymmetric, no lettering. Absolutely NO text, numbers, UI layouts, scenery, extra objects, checkerboard, or repeated items. Three separate complete sprites only. Painterly matte gouache, chunky clear readable silhouettes at small mobile-game icon size. Match the reference's magical illustrated autumn game style, not glossy 3D nor flat vector. CRITICAL background solid perfectly uniform pure MAGENTA #FF00FF throughout all blank areas and between objects. NO magenta inside the glass bottle: its enclosed interior should be very dark desaturated teal, we will draw purple liquid over that interior inside game. Don't tint objects magenta. Keep all 3 sprites fully contained. 1536x1024 landscape canvas, each of the three objects centered within its third.

## Jämnt belyst jord

Referens: `assets/sprites/storybook/earth-v1.png`.
Resultat: `assets/sprites/storybook/earth-even-v2.png`.
Det rörliga kronskugglagret ligger på ett separat markplan med alpha-blandning.

Prompt:

> Precise lighting edit for a game ground texture. Preserve this tileable square overhead painterly gouache soil texture, its warm muted umber/ochre palette, brushstroke scale and very sparse tiny pressed leaf fragments. Remove all baked pools of sunlight, broad bright patches and large cast shadow shapes. Make the entire texture evenly lit in calm diffuse neutral light with very low contrast broad color variation; local painterly small strokes remain readable. It is the unlit ALBEDO layer only: moving dappled canopy sunlight and shadows will be separate game effects. No new objects, stones, plants, roots, text, borders, perspective or vignette. Edges must repeat seamlessly. Slightly lighter muted sandy-brown earth overall, not saturated orange and not grey. Flat even lighting across whole image, not flat vector style. Preserve illustrated material character.

Typsnitt: IM Fell English, Google Fonts; SIL Open Font License finns i
`assets/fonts/OFL-IMFellEnglish.txt` och följer med exporten.
