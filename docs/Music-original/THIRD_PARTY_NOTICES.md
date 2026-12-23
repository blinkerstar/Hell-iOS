# Third-party notices and credits

3105 is developed and designed by [YangJiii](https://x.com/duongduong0908). It also incorporates ideas, formats, research, or implementation foundations from the following community work.

| Project/person | Contribution acknowledged by 3105 | Upstream |
| --- | --- | --- |
| 0xjohnnydev and FilzaSlop contributors | MHA-C2 app-data discovery and sandbox-escape foundation | [FilzaSlop](https://github.com/0xjohnnydev/FilzaSlop) |
| CrazyMind90 | FilzaSlop sandbox-escape foundation | [GitHub profile](https://github.com/CrazyMind90) |
| LeminLimez and contributors | Pocket Poster, Nugget, and the `.tendies` package format | [Pocket-Poster](https://github.com/leminlimez/Pocket-Poster) |
| forcequitOS | `bad_query` research | [GitHub profile](https://github.com/forcequitOS) |
| opa334 and Dopamine contributors | Kernel-exploit research foundation | [Dopamine](https://github.com/opa334/Dopamine) |

Original portions of 3105 are distributed under GPL-3.0. Pocket-Poster also publishes a GPL-3.0 license in its upstream repository. FilzaSlop did not expose a repository license through GitHub when this notice was prepared. Review each upstream project and its current terms before redistributing derived code.

The 3105 license applies only to material for which the project owner has the right to grant that license. This file provides attribution; it does not replace upstream copyright or license notices and does not relicense third-party material.

## Native pairing additions

The pairing advertisement and relay are adapted from Locus (MIT), commit bd0c1c39509ddc76ffe2c295624df903132b556f, https://github.com/ChrisMack32/Locus. License: Vendor/idevice/LOCUS-LICENSE.
The idevice header and arm64 iPhone static library are distributed from that same pinned commit. idevice is by Jackson Coxson (MIT), https://github.com/jkcoxson/idevice. License: Vendor/idevice/LICENSE. The binary requires iOS 18 or later; source and its module map are included. No simulator library is provided.
