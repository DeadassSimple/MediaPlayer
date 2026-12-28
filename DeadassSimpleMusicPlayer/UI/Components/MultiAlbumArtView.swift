//
//  MultiAlbumArtView.swift
//  DeadassSimpleMusicPlayer
//
//  Created by Ky on 2026-11-28.
//

import SwiftUI

/// Displays multiple album art images all at once. Useful for playlists and the like
struct MultiAlbumArtView: View {
    
    private let albumArts: [(image: Image, index: Int)]
    
    
    init(albumArts: [Image]) {
        self.albumArts = albumArts
            .onlyFirst(4)
            .enumerated()
            .map { (index, image) in
                (image: image, index: index)
            }
    }
    
    
    var body: some View {
        ZStack {
            ForEach(albumArts, id: \.index) { albumArt in
                AlbumArtView(image: albumArt.image, shape: .rect)
                    .materialShadow(.z4, lightFrom: .degrees(270))
                    .visualEffect { content, proxy in
                        content.offset(y: proxy.size.height * verticalOffset(forImageAt: albumArt.index))
                    }
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .clipShape(Rectangle())
    }
    
    
    /// The percentage of the vertical height to
    nonisolated var eachAlbumCumulativeVerticalOffset: CGFloat {
        1 / .init(albumArts.count)
    }
    
    
    nonisolated func verticalOffset(forImageAt index: Int) -> CGFloat {
        .init(index) * eachAlbumCumulativeVerticalOffset
    }
}



#Preview {
    MultiAlbumArtView(albumArts: (1...4).map { _ in .randomAlbumArt() })
        .frame(width: 48)
}
