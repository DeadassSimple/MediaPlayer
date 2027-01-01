//
//  TitleBar.swift
//  DeadassSimpleMusicPlayer
//
//  Created by Ky on 2026-11-14.
//


import SwiftUI
import CollectionTools
import ConcurrencyTools
import SimpleLogging



/// The title bar displays the title of the current media, and any metadata that could be found about it.
///
/// When loading or when there's no media loaded, this also handles/reflects that as appropriate
struct TitleBar: View {
    
    @Environment(\.horizontalSizeClass)
    private var horizontalSizeClass
    
    
    /// `true` iff the easter egg should be shown
    private let showEasterEgg: Bool = {
        #if DEBUG
            .random()
        #else
            3 == .random(in: 0..<100)
        #endif
    }()
    
    /// What's displayed in the title bar
    let display: Display
    
    /// The current expansion state of the title bar and the UI around it
    @Binding
    var expansion: Expansion
    
    
    init(display: Display, expansion: Binding<Expansion>) {
        self.display = display
        self._expansion = expansion
    }
    
    
    var body: some View {
        HStack {
            metadata
            expansionIndicator
        }
        .geometryGroup()
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background()
        .frame(maxWidth: .infinity, idealHeight: 0, alignment: .leading)
        .padding(.horizontal)
//        .border(.blue)
        
        
        .onTapGesture {
            withAnimation {
                expansion.toggle()
            }
        }
    }
    
    
    
    /// What kind of content the title bar is displaying
    enum Display {
        
        /// The title bar only displays a loading message
        case appIsLoading(message: LocalizedStringKey)
        
        /// The title bar indicates that no media is currently loaded
        case noMedia
        
        /// The title bar is showing information about the currently-loaded media file
        case loaded(metadata: Metadata)
    }
    
    
    
    /// The title bar can request that content nearby it expand or collapse. This is how that state is represented
    enum Expansion {
        
        /// The nearby content is collapsed (can be gone, minimised, etc.)
        case collapsed
        
        /// The nearby content is expanded (can be previewed, fullscreen, etc.)
        case expanded
    }
}



extension TitleBar.Expansion {
    mutating func toggle() {
        switch self {
        case .collapsed: self = .expanded
        case .expanded:  self = .collapsed
        }
    }
}



// MARK: - Utilities

private extension TitleBar {
    
    var layout: Layout {
        switch horizontalSizeClass {
        case .compact, .none:
            return .narrow
            
        case .regular: fallthrough
        @unknown default:
            return .wide
        }
    }
    
    
    
    enum Layout {
        case wide
        case narrow
    }
}



// MARK: - Metadata

private extension TitleBar {
    
    /// The title of the loaded item. While something loads, this view shows `loadingMessage` and not the title.
    @ViewBuilder
    var _rawTitle: some View {
        switch display {
        case .appIsLoading(message: let loadingMessage):
            HStack {
                ProgressView()
                Text(loadingMessage)
                    .foregroundStyle(.secondary)
                easterEgg
            }
            
        case .noMedia:
            HStack {
                Text("Pick something to play :3")
                easterEgg
            }
            
        case .loaded(metadata: let metadata):
            if let title = metadata.title {
                Text(verbatim: title)
                    .fontWeight(.medium)
            }
            else {
                Text(verbatim: metadata.filename)
            }
        }
    }
    
    
    /// All displayed metadata aside from the title of the current item
    @ViewBuilder
    var _rawFurtherMetadata: some View {
        switch display {
        case .appIsLoading(message: _),
                .noMedia:
            EmptyView()
            
        case .loaded(metadata: let metadata):
            switch horizontalSizeClass {
            case .compact, .none:
                HStack {
                    _unstructuredFurtherMetadata(metadata)
                }
                
            case .regular:
                VStack(alignment: .leading) {
                    _unstructuredFurtherMetadata(metadata)
                }
                
            @unknown default:
                HStack {
                    _unstructuredFurtherMetadata(metadata)
                }
            }
        }
    }
    
    
    func _unstructuredFurtherMetadata(_ metadata: TitleBar.Metadata) -> some View {
        ForEach(metadata.allSecondary) { labelledMetadatum in
            smallMetadatum(label: labelledMetadatum.label, value: labelledMetadatum.value)
                .lineLimit(1)
        }
    }
    
    
    /// One piece of metadata rendered smaller than the title. For example: the creator, or track/episode number
    func smallMetadatum(label: LocalizedStringKey, value: String) -> Text {
        switch display {
        case .appIsLoading(message: _),
                .noMedia:
            Text("") // will never realistically be shown
            
        case .loaded(metadata: _):
            Text("\(Text(label)) \(Text(verbatim: value).bold())")
                .fontWeight(.medium)
        }
    }
    
    
    @ViewBuilder
    private var easterEgg: some View {
        if showEasterEgg {
            _easterEggImage
                .aspectRatio(contentMode: .fit)
                .fixedSize()
        }
    }
    
    
    private var _easterEggImage: Image {
        Image(.Nyk.nyk24P)
            .resizable()
    }
    
    
    /// The title and the artist of the loaded item
    var title: some View {
        HStack {
            _rawTitle
                .font(.largeTitle.weight(.medium))
                .foregroundStyle(.primary) // not strictly necessary, but I wanted to explicitly call out the relationship to the next Text down
                .multilineTextAlignment(.leading)
                .lineLimit(3)
                .fixedSize(horizontal: false, vertical: true)
//                .border(.red)
            
            Spacer(minLength: 0)
//                .layoutPriority(-1)
        }
    }
    
    
    var furtherMetadata: some View {
        _rawFurtherMetadata
            .font(.body)
            .foregroundStyle(.secondary)
            .multilineTextAlignment(.leading)
    }
    
    
    @ViewBuilder
    var metadata: some View {
        switch horizontalSizeClass {
        case .compact, .none:
            VStack(alignment: .leading, spacing: 0) {
                title
                furtherMetadata
            }
            
        case .regular:
            HStack(alignment: .top, spacing: 0) {
                title
                Spacer()
                furtherMetadata
            }
            
        @unknown default:
            VStack(alignment: .leading, spacing: 0) {
                title
                furtherMetadata
            }
        }
    }
    
    
    @ViewBuilder
    var expansionIndicator: some View {
        Image(systemName: expansionIndicatorImageSystemName)
            .fontWeight(.heavy)
            .foregroundStyle(.accent)
            
//            .transition(.opacity.animation(.linear(duration: 0)))
//            .transition(.opacity.animation(.bouncy))
//            .transition(.symbolEffect.animation(.bouncy))
    }
    
    
    var expansionIndicatorImageSystemName: String {
        switch expansion {
        case .collapsed:
            switch horizontalSizeClass {
            case .compact, .none:
                "chevron.down"
            case .regular:
                "arrow.down.backward.and.arrow.up.forward.rectangle"
            @unknown default:
                "chevron.down"
            }
            
        case .expanded:
            switch horizontalSizeClass {
            case .compact, .none:
                "chevron.up"
            case .regular:
                "inset.filled.righthalf.lefthalf.rectangle"
            @unknown default:
                "chevron.up"
            }
        }
    }
}



internal extension TitleBar {
    /// All the metadata that a title bar can display
    struct Metadata {
        let filename: String
        let title: String?
        
        let season: String?
        let episode: String?
        let track: String?
        let album: String?
        let creator: String?
        
        var allSecondary: [LabelledMetadatum] {
            [
                // Show:
                (label: "season",   value: season),
                (label: "ep",       value: episode),
                
                // Movie:
                // <none yet>
                
                // Music:
                (label: "track",    value: track),
                (label: albumLabel, value: album),
                
                // General:
                (label: "by",       value: creator),
            ]
                .compactMap { (label: LocalizedStringKey, value: String?) in
                    if let value {
                        return LabelledMetadatum(label: label, value: value)
                    }
                    else {
                        return nil
                    }
                }
        }
        
        
        /// Displayed before the album metadata.
        ///
        /// When the album has any other metadata (track, creator, ...), this is "from", like
        /// > **Eggs**
        /// > by: Mayhem from It's Murder
        ///
        /// > **Aammoorree**
        /// > track 11 from Mouth Dreams
        ///
        /// When no other album metadata is present, this is "album:"
        /// > **track6.mp3**
        /// > album: My Album
        private var albumLabel: LocalizedStringKey {
            nil == creator
            && nil == track
                ? "album:"
                : "from"
        }
    }
    
    
    
    /// One metadatum and its label to show in the UI
    struct LabelledMetadatum: Identifiable {
        
        var id: String { "\(label):\(value)" }
        
        /// The label to display in th UI, labelling ``value``
        let label: LocalizedStringKey
        
        /// The metadatum value to display in the UI, labelled by ``label``
        let value: String
    }
}



internal extension TitleBar.Metadata {
    init(in item: MediaItem) async {
        let filename = item
            .autoAccessSecurityScopedResourceUrl
            .deletingPathExtension()
            .lastPathComponent
            .nonEmptyOrNil
        ?? NSLocalizedString("Untitled", comment: "") // Would prefer to not use `NS` but I can't find a more modern API so......
        
        async let title =   try? item.metadata?.get(.title)
        async let season =  try? item.metadata?.get(.season)
        async let episode = try? item.metadata?.get(.episode)
        async let track =   try? item.metadata?.get(.trackNumber)
        async let album =   try? item.metadata?.get(.album)
        async let creator = try? item.metadata?.get(.creator)
        
        self.init(
            filename: filename,
            title: await title,
            
            
            season: await season,
            episode: await episode,
            
            track: await track?.description,
            album: await album,
            
            creator: await creator,
        )
    }
}



#Preview("No media") {
    TitleBar(
        display: .noMedia,
        expansion: .constant(.collapsed),
    )
}



#Preview("Loading") {
    TitleBar(
        display: .appIsLoading(message: "Test loading message..."),
        expansion: .constant(.collapsed),
    )
}



#Preview("Song loaded", traits: .sizeThatFitsLayout) {
    
    @Previewable
    @State
    var expansion: TitleBar.Expansion = .collapsed
    
    VStack {
        Spacer()
        TitleBar(
            display: .loaded(metadata: .init(
                filename: "Foobar.wav",
                title: "Foo Bar",
                season: nil,
                episode: nil,
                track: "67",
                album: "Peer Pressure",
                creator: "Groucho, Harpo, Chico, Zeppo",
            )),
            expansion: $expansion,
        )
        
        Spacer()
        switch expansion {
        case .collapsed:
            Text("collapsed")
                .font(.caption)
            
        case .expanded:
            Text("expanded")
                .font(.title)
                .padding(.vertical, 100)
        }
        Spacer()
    }
    .background(.green)
}
