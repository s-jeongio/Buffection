# Buffection credits

[Overview](README.md) · [User guide](GUIDE.md)

I designed Buffection for WoW Forever, chose its features and visual style, and tested it in game with friends.

## AI-assisted development

I used [OpenAI’s ChatGPT](https://openai.com/chatgpt/overview/) to help write and debug the Lua code, build tests, draft documentation and prepare the artwork. The [rank emblem sheet](development/hearts.png) was generated with OpenAI’s image tools. I supplied the in-game screenshots used for the [feature previews](.previews/) and the [banner](assets/banner.png).

## Fonts

Both families are bundled under the [SIL Open Font License 1.1](https://openfontlicense.org/open-font-license-official-text/). The addon includes the copyright and license notices linked below.

| Font | Original project | Bundled notice |
| --- | --- | --- |
| Cormorant Garamond Regular and Bold | [The Cormorant Project Authors](https://github.com/CatharsisFonts/Cormorant) | [Copyright 2015 and license](Buffection/Media/cormorant-garamond-OFL.txt) |
| DM Sans Regular | [The DM Sans Project Authors](https://github.com/googlefonts/dm-fonts) | [Copyright 2014 and license](Buffection/Media/dm-sans-OFL.txt) |

## Artwork and development tools

- The [interface graphics script](development/media.cjs) draws the controls, icons and achievement badges. The [rank artwork script](development/ranks.cjs) converts the emblem sheet into game textures. Both use [Node.js](https://nodejs.org/en) and [sharp](https://sharp.pixelplumbing.com/).
- The [release checker](development/check-release.py) uses [Python](https://www.python.org/) and [LuaTeX’s texlua](https://www.luatex.org/) to check the package and run simulated tests.

Players do not need to install these tools.

## World of Warcraft

World of Warcraft and Blizzard Entertainment are trademarks or registered trademarks of Blizzard Entertainment, Inc. Blizzard retains its rights in the game artwork, interface, spell icons and sounds, including game content shown in screenshots. Buffection uses the game client to display spell icons and play notification sounds.

Buffection is an independent fan project. It is not affiliated with or endorsed by Blizzard Entertainment.

[Blizzard’s UI Add-On Development Policy](https://us.forums.blizzard.com/en/wow/t/ui-add-on-development-policy/24534) · [Blizzard’s logo and trademark guidelines](https://www.blizzard.com/en-gb/legal/8bcb0794-6641-4ce3-a573-8eb243bab342/blizzard-entertainment-logo-and-trademark-guidelines)

## Scope of these credits

The font licenses apply to their respective fonts. These credits grant no additional permission to modify, redistribute or republish Buffection.
