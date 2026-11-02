# audacityrpc
Discord RPC for Audacity

## Requirements
``Audacity 3.x (64-bit on Windows)``

``Discord``

## Installation (Windows)
1. Download ``mod-discordrpc.dll`` from [Releases](https://github.com/davidcralph/audacityrpc/releases)
2. Copy it to ``C:\Program Files\Audacity\modules``
3. Open Audacity and set ``mod-discordrpc`` to **Enabled** in **Edit > Preferences > Modules**
4. Restart Audacity and check your Discord status!

## Installation (Linux and macOS)
1. Download ``audacityrpc-<os>-<arch>`` from [Releases](https://github.com/davidcralph/audacityrpc/releases)
2. ``chmod +x audacityrpc-<os>-<arch>``
3. ``xattr -d com.apple.quarantine audacityrpc-<os>-<arch>`` (macOS only)
4. ``./audacityrpc-<os>-<arch>``
5. Open Audacity and check your Discord status!

*Don't want your project name showing? Set the ``AUDACITY_RPC_HIDE_TITLE`` environment variable to ``1``.*

## Building
**Windows** (needs [Nim](https://nim-lang.org) and MinGW-w64 ``gcc``)
1. ``cd win``
2. ``nimble install -d``
3. ``nimble dll``

**Linux and macOS** (needs [Bun](https://bun.sh))
1. ``cd nix``
2. ``bun install``
3. ``bun run build``

## Screenshot
<img src='screenshot.png'>

## Credits
Thanks to [FireController1847](https://github.com/FireController1847/photoshop-rich-presence) for making an Adobe Photoshop rich presence utility which I used for reference.

## License
[MIT](https://github.com/davidcralph/audacityrpc)
