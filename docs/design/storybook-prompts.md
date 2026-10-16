# Spritegrafik 2026-09-24

Verktyg: inbyggda `image_gen` (ingen CLI eller extern API-nyckel).
Referensbilder öppnades visuellt innan de användes. Källbilderna har kopierats
till `assets/sprites/storybook/`. Nedan är de fyra använda prompterna.

## 1. Första spritearket

Referens: `reference/main-art-reference.png`.

Use case: stylized-concept. Derive ONE production game SPRITE ATLAS from the supplied MageSweeper art-direction reference. This is a new technical asset sheet, not a scene. Actual transparent RGBA background everywhere between isolated sprites, no checkerboard painted in, no background scenery. Landscape canvas 2048x1024, EXACT 4 columns by 2 rows of equal 512x512 cells, invisible grid. Every sprite completely inside its own cell with generous 35 pixel padding. No labels, no letters, no outlines around cells. Row 1 from left to right: (1) one grand ancient grey-brown oak trunk with broad spreading roots, orange leaf clusters and shelf fungus, rooted base fully visible, trunk continues tall into a few cropped branch tips but whole sprite contained; (2) one chunky irregular slate grey woodland boulder with tiny russet leaves and sparse moss, three-quarter view from above; (3) one loose asymmetric airy clump of russet autumn undergrowth and dry flowers, no base disk; (4) one single large orange-brown oak leaf with elegant stem, viewed from directly above. Row 2 left to right: (1) the reference's small orange SQUIRREL WITCH full-body three-quarter facing right, copper huge curved bushy tail to left, orange face, cream muzzle, small black almond eyes, oversized low indigo floppy pointed hat, muted grey olive cape, tiny feet. IMPORTANT empty hands, WITHOUT STAFF because staff is separate next cell. Retain likeness of reference witch. (2) one tall thin crooked wooden MAGIC STAFF with mint glowing faceted gemstone, full isolated staff with transparent space either side; (3) one small bunch of 4 warm pink-purple berries with two desaturated brown-olive leaves; (4) one small hand-painted mint green flame wisp, expressive curled flame, bright warm mint heart, very restrained translucent glow, no face. STYLE across all cells must closely match reference: painterly storybook gouache broad visible brush masses, softly uneven shapes, warm honey highlights, cool charcoal-blue shadows, quiet autumn magic, NOT realistic 3D, NOT shiny icons, NOT vector, NOT pixel art. Consistent light from upper left. Sprite art should occupy about 85% of cell's long dimension. All sprites have clean alpha silhouettes and no baked wide drop shadows. This is a single cohesive atlas for 2D sprites placed into a 3D parallax game.

Resultat: 1774 × 887 RGB, med inbakad schackrutebakgrund och manuellt
specificerade utsnitt eftersom den genererade layouten inte var ett exakt rutnät.
Detta första ark används inte direkt i spelet.

## 2. Enfärgad bakgrund till arket

Redigeringsmål: `assets/sprites/storybook/atlas-v1.png`.

Precise technical background edit of this game sprite atlas. Preserve ALL eight painted sprites, their likeness, positions, sizes, shape, palette and every detail EXACTLY. Replace EVERY grey/white checkerboard background pixel, including the gaps between branches, with a perfectly flat solid chroma MAGENTA #FF00FF background. Entire background must be magenta with NO variation, NO texture, NO shadow, NO checkerboard, NO white, NO grey. This deliberate flat-magenta backdrop will be made transparent by the game's material. Do NOT tint the actual objects magenta. Keep antialiased sprite edges clean with no grey fringe. Same landscape canvas dimensions and composition. No new objects, no labels, do not rearrange sprites.

Resultat: `atlas-keyed-v1.png`. Färgnyckeln avkodas före mipmaps i spelet.

## 3. Målad mark

Ny bild utan bifogad referens.

Use case: stylized-concept. ONE square seamless tiling game ground texture, 1024x1024, viewed exactly directly overhead. Hand-painted storybook gouache forest earth for a magical autumn clearing. Warm muted sandy umber and ochre soil, broad visible brush-shaped strokes with soft warm honey patches and cooler grey-brown shaded patches. Very sparse tiny muted rust leaf fragments pressed into the earth, mostly uninterrupted readable earth, no big leaves. Low contrast, calm matte illustration, simplified masses at 2D mobile game scale. No perspective, no horizon, no trees, no plants, no stones, no characters, no objects, no text, no vignette, no border, no grid, no tiles, no dramatic lighting, no glossy photorealism. Uniform visual density across edges for seamless repeat. This will be underneath hand-painted orange oak leaf sprites in an illustrative storybook game.

Resultat: `earth-v1.png`.

## 4. Komplett ek för utzoomning

Referens: `reference/main-art-reference.png`.

Use case: stylized-concept. ONE single isolated FULL ancient oak TREE game sprite for the reference's magical autumn clearing. Tall portrait canvas. Match exactly the reference's illustrative painterly grey-brown rugged bark, massive broad gnarled spreading roots with warm orange fallen leaves, amber light upper-left and cool slate shadows, shelf fungus growing along right trunk. Show the COMPLETE tree from the lowest root to the highest twig with generous margin all round: huge rooted lower trunk, long heavy old main trunk, crooked thick boughs tapering upwards into an irregular sparse russet orange and tobacco autumn canopy. Grand and ancient, not a cute small round tree. Roots are a very important broad grounded mass, trunk weight is substantial. Three quarter elevated view appropriate to the reference. Broad gouache brush masses, painted not photorealistic, not glossy 3D. Absolutely no cut-off trunk at top, no cut-off branches, no surroundings, no ground plane, no background scenery, no grass, no sky, no characters, no text. CRITICAL TECHNICAL BACKGROUND: perfectly flat solid pure saturated magenta #FF00FF outside the tree and THROUGH ALL GAPS between branches. This is a chroma key source asset. No gradients or checkerboard in the background, no cast shadow outside tree silhouette, no magenta tint on the tree. One complete tree only.

Resultat: `oak-keyed-v1.png`.

## Teknisk referens

Godots dokumentation kontrollerades för spriteytor, djupsortering och
alfakanaler: [SpriteBase3D](https://docs.godotengine.org/en/stable/classes/class_spritebase3d.html)
och [BaseMaterial3D](https://docs.godotengine.org/en/stable/classes/class_basematerial3d.html).
