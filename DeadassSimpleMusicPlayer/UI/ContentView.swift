//
//  ContentView.swift
//  DeadassSimpleMusicPlayer
//
//  Created by Ky on 2024-06-08.
//

import SwiftUI

import BasicMathTools
import SimpleLogging



/// The current item must be longer than this for the player controls to show the skip-time buttons. An item of this length or shorter gets the skip-track buttons.
///
/// A constant for now. Ky plans to make this a setting.
private let skipTimeMinimumDuration: TimeInterval = 10 * 60

/// How far each skip-time button moves the playhead.
///
/// A constant for now. Ky plans to make this a setting.
private let skipTimeIncrement: PlayerAction.SkipIncrement = .seconds(10)



struct ContentView: View {
    
    // MARK: External state
    
    @Environment(\.scenePhase)
    private var scenePhase
    
    @Environment(\.horizontalSizeClass)
    private var horizontalSizeClass
    
    @Environment(\.verticalSizeClass)
    private var verticalSizeClass
    
    
    // MARK: Private state
    
    /// The picture-in-picture state of the player
    @State
    private var pipStatus = Player.PipStatus.undefined
    
    @State
    private var showFileBrowser = false
    
    @State
    private var showLibrary = false
    
    /// Owns all durable playback state (the queue, modes, history, saved playlists) and its persistence
    @State
    private var session = PlayerSession()
    
    /// The newest folder import, or `nil` before the first one. Each import waits for the import before it, and then adds its entries to the queue
    @State
    private var newestFolderImport: Task<Void, Never>? = nil
    
    /// The request of the title bar for the content near it: expanded or collapsed. This view keeps the value, and gives the title bar a binding to it, so the title bar can change it.
    @State
    private var expansion: TitleBar.Expansion = .collapsed
    
    /// What the title bar shows at this time.
    ///
    /// `titleBarDisplay` gives this value, but it is `async` because it reads the metadata of the current item, and `body` cannot wait for it. Thus the tasks in `body` get the value from `titleBarDisplay` and keep it here, and the title bar shows this kept value.
    @State
    private var resolvedTitleBarDisplay: TitleBar.Display = .appIsLoading(message: "")
    
    
    // MARK: `View`
    
    var body: some View {
        NavigationStack {
            main
            
                .playerControls(configuration: controlsConfiguration) { [session] action in
                    await session.perform(action)
                }
            
                .toolbar {
                    ToolbarItemGroup {
                        Button {
                            showLibrary = true
                        } label: {
                            Label("Library", systemImage: "music.note.list")
                        }
                        .labelStyle(.titleAndIcon)
                        
                        Button {
                            showFileBrowser = true
                        } label: {
                            Label("Open", systemImage: "folder")
                        }
                        .labelStyle(.titleAndIcon)
                    }
                }
            
            
                .sheet(isPresented: $showLibrary) {
                    LibraryView(session: session)
                }
            
            
                .fileImporter(isPresented: $showFileBrowser, allowedContentTypes: .init(Playlist.defaultAllowedContentTypes)) { result in
                    switch result {
                    case .success(let openedUrl):
                        // The user can pick a 2nd folder while the 1st folder loads. These 2 rules apply:
                        //  1. The folders load at the same time, so a large folder does not delay a small folder that the user picked after it
                        //  2. The entries go into the queue in the sequence that the user picked the folders, also if a folder picked later loads first
                        //
                        // To get the 2 rules, each import is a task that waits for the import before it, but only after it loads its own folder.
                        // The tasks make a chain, and `newestFolderImport` is the last task in the chain.
                        //
                        // This uses a chain of tasks and not an actor, because an actor is reentrant: while 1 import waits at an `await`, an actor starts the next import, and then the sequence is lost (see issue #89).
                        // Loading the folders 1 at a time would keep the sequence, but would break rule 1
                        
                        // Read before the next line replaces it, so this import waits for the import before it, and not for itself
                        let previousImport = newestFolderImport
                        newestFolderImport = Task {
                            // Rule 1: this load does not wait for `previousImport`
                            let newEntries = await session.withLoadingMessage("Loading folder…") {
                                await Playlist.entries(fromUrl: openedUrl, allowRecursion: true)
                            }
                            
                            // Rule 2: the entries wait here until the import before this one is complete. Then its entries are already in the queue
                            await previousImport?.value
                            session.nowPlaying.queue.append(contentsOf: newEntries)
                            
                            // A quiet background courtesy, after the music's already going: files sharing album metadata become an album playlist
                            await session.library.autoGroupAlbums(from: newEntries)
                        }
                        
                    case .failure(let failure):
                        log(error: failure)
                    }
                }
        }
        
        
        .task {
            resolvedTitleBarDisplay = await titleBarDisplay
            await session.loadIfNeeded()
            resolvedTitleBarDisplay = await titleBarDisplay
        }
        .task(id: engine.currentItem) { // the changeable observable `id` makes SwiftUI run this every time the body is re-evaluated
            resolvedTitleBarDisplay = await titleBarDisplay
        }
        
        
        // Backgrounding is the canonical "the user might never come back" moment, so whatever's pending gets flushed here
        .onChange(of: scenePhase) { _, newPhase in
            if .active != newPhase {
                session.nowPlaying.saveSnapshotNow()
            }
        }
    }
}



private extension ContentView {
    var main: some View {
        VStack {
            playerView
            
            TitleBar(display: resolvedTitleBarDisplay, expansion: $expansion)
        }
        .background(Color(.secondarySystemBackground))
        .background(ignoresSafeAreaEdges: .all)
    }
}



// MARK: - Player view

private extension ContentView {
    
    /// The engine of `session`
    @inline(__always)
    var engine: PlaybackEngine {
        session.engine
    }
    
    
    /// The media itself: the video, or the cover art for audio
    var playerView: some View {
        Player(player: engine.player, artwork: engine.artwork, pipStatus: $pipStatus)
            .aspectRatio(16/9, contentMode: .fit)
            .frame(maxWidth: .infinity)
            .layoutPriority(2)
//            .ignoresSafeArea(.container, edges: useFullscreenUi ? .top : [])
    }
    
    
    /// Tells the title bar what to display
    ///
    /// This could include the title of the current media, any metadata that could be found about it, whether media is currently loading, or whether there's no media at all.
    var titleBarDisplay: TitleBar.Display {
        get async {
            if let loadingMessage = session.loadingMessage {
                return .appIsLoading(message: LocalizedStringKey(loadingMessage))
            }
            else if let currentItem = engine.currentItem {
                return .loaded(metadata: await TitleBar.Metadata(in: currentItem))
            }
            else {
                return .noMedia
            }
        }
    }
}



// MARK: - Player controls

private extension ContentView {
    
    /// What the player controls show. This value shows the state of the engine of `session`. Thus the controls agree with the player also when the change comes from outside the app, for example a pause from Control Center.
    var controlsConfiguration: PlayerControlsConfiguration {
        PlayerControlsConfiguration(
            updateFrequency: session.engine.updateFrequency,
            isPlaying: session.engine.isPlaying,
            currentTrackPosition: session.engine.currentTrackPosition,
            backForwardKind: backForwardKind)
    }
    
    
    /// Which back/forward buttons the player controls show for the current item: the skip-time buttons when the item is longer than `skipTimeMinimumDuration`, and the skip-track buttons when it is not.
    ///
    /// `nil` while the engine does not know the duration of the current item. The player controls then show no back/forward buttons.
    var backForwardKind: PlayerControlsConfiguration.BackForwardKind? {
        guard let duration = session.engine.duration else {
            return nil
        }
        
        if skipTimeMinimumDuration < duration {
            return .skipTime(forwardIncrement: skipTimeIncrement, backwardIncrement: skipTimeIncrement)
        }
        else {
            return .skipTrack
        }
    }
}



#Preview {
    ContentView()
}
