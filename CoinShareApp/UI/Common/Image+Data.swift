//
//  Image+Data.swift
//  CoinShareApp
//
//  Created by Ulyana Eskova on 26.04.2026.
//

import SwiftUI

extension Image {
    init?(data: Data) {
        #if canImport(UIKit)
        guard let image = UIImage(data: data) else {
            return nil
        }

        self = Image(uiImage: image)
        #elseif canImport(AppKit)
        guard let image = NSImage(data: data) else {
            return nil
        }

        self = Image(nsImage: image)
        #else
        return nil
        #endif
    }
}
