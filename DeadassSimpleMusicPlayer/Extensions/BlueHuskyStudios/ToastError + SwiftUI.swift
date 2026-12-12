//
//  ToastError + SwiftUI.swift
//  Dead-Simple Media Player
//
//  Created by Ky on 2026-07-15.
//

import SwiftUI

import Howl



public extension ToastError {
    
    /// The icon to put on the toast itself
    var icon: Image? {
        if let systemImage {
            Image(systemName: systemImage).symbolRenderingMode(.multicolor)
        }
        else {
            nil
        }
    }
}



public extension View {
    func toast(error: Binding<ToastError?>) -> some View {
        modifier(ShowToastWithItemShim(item: error) { error in
            ToastConfiguration(
                text: error.textForToast,
                duration: .importantText,
                icon: error.icon,
            )
        })
    }
}



// MARK: - Shim

/// Delete after this issue is complete: https://github.com/BlueHuskyStudios/Howl/issues/36
private struct ShowToastWithItemShim<Item: Identifiable>: ViewModifier {
    
    @Binding
    var item: Item?
    
    let transformer: Transformer
    
    
    @State
    private var showToast = false
    
    
    init(item: Binding<Item?>, transformer: @escaping Transformer) {
        self._item = item
        self.transformer = transformer
    }
    
    
    func body(content: Content) -> some View {
        content
            .toast(
                isPresented: $showToast,
                configuration: item.map { transformer($0) } ?? .placeholder,
            )
            .onChange(of: item?.id) { oldValue, newValue in
                guard oldValue != newValue else { return }
                
                // Hide whatever is currently showing, and show the new one after a cycle
                showToast = false
                if nil != newValue {
                    Task {
                        // `newValue` is the ID of the item that started this task. If `item` changed again before this task ran, the 2 IDs differ, and this task shows nothing.
                        // The newer change started its own task, which shows the newer item. If the newer change set `item` to `nil`, no task shows a toast
                        guard newValue == item?.id else { return }
                        showToast = true
                    }
                }
            }
            .onChange(of: showToast) { oldValue, newShowToast in
                guard oldValue != newShowToast else { return }
                
                if false == newShowToast {
                    self.item = nil
                }
            }
    }
    
    
    
    typealias Transformer = (Item) -> ToastConfiguration
}



private extension ToastConfiguration {
    static var placeholder: Self {
        .init(text: "errr")
    }
}



public extension View {
    func toast<Item: Identifiable>(
        item: Binding<Item?>,
        transformer: @escaping (Item) -> ToastConfiguration,
    ) -> some View {
        modifier(ShowToastWithItemShim(item: item, transformer: transformer))
    }
}
