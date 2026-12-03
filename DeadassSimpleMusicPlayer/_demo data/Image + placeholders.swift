//
//  Image + placeholders.swift
//  DeadassSimpleMusicPlayer
//
//  Created by Ky on 2026-11-28.
//

import SwiftUI

import RectangleTools



let size = CGSize.square(512)



internal extension Image {
    /// A randomly-generated image usable as placeholder album art
    static func randomAlbumArt() -> Self {
//        Image(.placeholderArtwork20261)
        Image(size: size) { context in
            context.draw(
                Image(.placeholderArtwork20261),
                in: .init(origin: .zero, size: size),
            )
            context.blendMode = .hue
            context.fill(
                Path(CGRect(origin: .zero, size: size)),
                with: .color(.random()))
        }
    }
}



#Preview {
    VStack {
        HStack {
            Image.randomAlbumArt().resizable()
            Image.randomAlbumArt().resizable()
        }
        HStack {
            Image.randomAlbumArt().resizable()
            Image.randomAlbumArt().resizable()
        }
    }
    .aspectRatio(1, contentMode: .fit)
}
