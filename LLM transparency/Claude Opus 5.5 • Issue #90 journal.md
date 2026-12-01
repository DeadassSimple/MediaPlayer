# Claude Opus 5.5 • Issue #90 journal

## 2026-11-30 — the season and episode keys find no value

**Model:** Claude Sonnet 5.5, then Claude Opus 5.5
**Director:** Ky

### The problem

`TitleBar.Metadata.init(in:)` gets the values of `AsyncMetadataKey.season` and `AsyncMetadataKey.episode`. On `feature/1.0-UI` at `ed21b6c`, these 2 keys have an empty `identifiers` list with a `// todo` comment. Commit `39194ed` added them. `AsyncMetadata.performSearch(in:matching:)` looks for the first item that has an `identifier` in `key.identifiers`. With an empty list, no item agrees, and the search gives `nil`. Thus the title bar cannot show a season or an episode for a file.

Claude Sonnet 5.5 found the empty lists when Ky spoke about the title bar metadata. Ky then changed the model to Claude Opus 5.5. Ky told Claude Opus 5.5 to find the identifiers and to write the change. Ky selected `String` for the type of the 2 keys. Thus the keys keep `Value == String`.

### The identifiers

The iTunes metadata in an MP4 file (for example `.m4v` and `.m4a`) has 2 atoms for this:

- `tvsn`: the TV season, a 32-bit integer.
- `tves`: the TV episode, a 32-bit integer.

The [mp4v2 iTunes metadata table](https://www.github.com/sergiomb2/libmp4v2/wiki/iTunesMetadata) gives these names and types.

An `AVMetadataIdentifier` for the iTunes key space is `itsk/` and then the name of the atom. For example, `AVMetadataIdentifier.iTunesMetadataTrackNumber` is `itsk/trkn`. I got this from the [list of AVFoundation constants in darwinkit](https://github.com/progrium/darwinkit/blob/61b9e31a12fa033c8f3441e596e5237d396ed960/generate/modules/enums/macos/avfoundation), which is made from the macOS SDK. That list has no constant for `tvsn` or `tves`. Thus the change uses `.init("itsk/tvsn")` and `.init("itsk/tves")`. The code uses the same method for `.init("id3/TRCK")`.

I did not find a preset for these 2 atoms in the Apple documentation. The darwinkit list can come from a previous SDK. If a newer SDK adds a preset, the raw value is the same, and the change continues to find the atoms.

### The type of the value

The 2 atoms hold integers. A test in [Lathe](https://github.com/blaineam/Lathe/blob/31625c843805b04cbf66fedd5c24aed71b48b844/Tests/LatheMetaTests/InPlaceWriteTests.swift) reads them with `AVURLAsset(url:).load(.metadata)` and `item.load(.value)`, and casts the result to `NSNumber`. Thus I think that AVFoundation gives an `NSNumber` for these atoms. I did not examine this on an Apple device.

`RetrievalApproach.justLoadValue` uses `rawValue as? Value`. An `NSNumber` cannot cast to `String`. Thus `justLoadValue` gives `nil` for these atoms, and the log shows a warning.

I added `RetrievalApproach.numberToString` for `Value == String`. It uses `parseLoadedValue`:

- A `String` stays the same.
- An `NSNumber` becomes its `stringValue`. For example, `3` becomes `"3"`.
- All other types give `nil`. Then `performSearch(in:matching:)` writes its usual warning, with the type that it got.

The name follows the names `stringToInt`, `stringToDateComponents` and `dataToNativeImage`. Ky can change the name.

### Methods that I did not use

- `AVMetadataItem` has the async property `.stringValue`. Its documentation gives only "The value of the metadata item as a string". It does not tell if it changes a number to a string. I did not use it, because I could not make sure how it operates.
- The atom `tven` is the TV episode ID. It is a string, for example a production code. It is not the episode number. I did not add it to `episode`, because the title bar shows the value adjacent to the label `ep`.
- ID3 (for MP3 files) has no standard frame for a season or an episode. Some tag editors write a `TXXX` frame with a description. All `TXXX` frames have the same identifier, `id3/TXXX`. `performSearch(in:matching:)` only compares identifiers. Thus it cannot find the correct `TXXX` frame. I did not add an ID3 identifier.
- I found no QuickTime metadata key and no 3GP key for a season or an episode.
- A page from the FFmpeg mailing list about these atoms did not open (the site stopped the request). I did not use it.

### Checks

- I put `numberToString` into a small file with a copy of the `RetrievalApproach` enum. Swift 6.2.1 on Linux compiled it with `-swift-version 6 -strict-concurrency=complete`. The results were: `NSNumber(value: Int32(3))` gave `"3"`, `"12"` gave `"12"`, and `Data` gave `nil`.
- I did not compile the app. Linux has no AVFoundation, and I have no Xcode.
- I did not play a file with these atoms. Ky must examine the change with an `.m4v` file that has a season and an episode.
