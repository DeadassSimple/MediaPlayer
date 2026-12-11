//
//  AlbumArtView.swift
//  DeadassSimpleMusicPlayer
//
//  Created by Ky on 2026-11-28.
//

import SwiftUI



/// Display the artwork of some media
///
/// This was intended for use in individual listings, such as a playlist item, a history item, or an album in the library
struct AlbumArtView<AlbumArtShape: Shape>: View {
    
    let image: Image
    let shape: AlbumArtShape
    
    
    var body: some View {
        image
            .resizable()
            .aspectRatio(contentMode: .fit)
            .clipShape(shape)
    }
}



#Preview {
    AlbumArtView(image: .randomAlbumArt(), shape: .rect)
}
