//
//  CrescendoNewsWidgetBundle.swift
//  CrescendoNewsWidget
//
//  Created by Farwah Mehmood on 1/23/26.
//

import WidgetKit
import SwiftUI

@main
struct CrescendoNewsWidgetBundle: WidgetBundle {
    @WidgetBundleBuilder
    var body: some Widget {
        CrescendoNewsWidget()
        // Add more widgets here if needed
    }
}

