//
//  MountainMotif.swift
//  Plateau
//
//  Compatibility wrappers around BrandMark paths.
//

import SwiftUI

struct MountainMotif: Shape {
    func path(in rect: CGRect) -> Path {
        PlateauBrandPaths.mesa(in: rect)
    }
}

struct PlateauMark: View {
    var size: CGFloat = 28
    var color: Color = PlateauTheme.focus

    var body: some View {
        BrandMarkView(size: size, accent: color, style: .tile)
    }
}
