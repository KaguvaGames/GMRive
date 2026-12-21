# Where the parts come from

All of them were downloaded on 2026-12-20. `tools/vendor.sh` fetches the sources again and checks their SHA-256.

| Part | Version | From |
|---|---|---|
| Rive runtime (C++) | tag runtime-v0.1.998 | github.com/rive-app/rive-runtime |
| HarfBuzz, Rive's copy | 08d34675 | github.com/rive-app/harfbuzz |
| SheenBidi | v2.6 | github.com/Tehreer/SheenBidi |
| Yoga, Rive's copy | rive_yoga_b40b7659aa14 | github.com/rive-app/yoga |
| zlib | v1.3.1 | github.com/madler/zlib |
| libpng | v1.6.43 | github.com/pnggroup/libpng |
| libjpeg | v9f | github.com/rive-app/libjpeg |
| libwebp | v1.4.0 | github.com/webmproject/libwebp |
| Rive's web runtime | @rive-app/webgl2-advanced 2.61.0 | registry.npmjs.org, checked with npm's own checksum |
