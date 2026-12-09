# Pixel-art checklist

Answer each with a score 0 to 10 and one concrete note (what you saw, where). The keys are the ones of the critic's
`pixelArt` object.

- `readability`: is the silhouette clear at 1x on the real background? Does it stand out by value?
- `outlines`: one policy, coloured or selective, 1 pixel wide, no doubled corners?
- `clusters`: no single stray pixels, no jaggies on curves, curves in even steps?
- `ramps`: 3 to 5 steps per material, hue-shifted, each step visible, one shared palette?
- `banding`: no stripes that follow the border, shade follows the form?
- `shading`: one light direction, no pillow shading?
- `dithering`: only on large surfaces, one pattern, never on small or moving sprites?
- `antialiasing`: hard alpha edges, manual AA only where it helps?
- `animation`: key poses, holds, sensible frame counts, a clean loop, steady baseline, no sliding at fractional positions?

Engine checks: `assets.check_art` (pixelArt.edges, pixelArt.colours, palette.offShare, outline.*, value.*),
`image.pixel.cleanup` (orphans, doubles, jaggies), `assets.contact_sheet` at 1x, `assets.preview_sheet` (loop seam).
