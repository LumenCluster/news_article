//
//  HomeWidgetBundle.swift
//  HomeWidget
//
//  Created by Farwah Mehmood on 12/24/25.
//

import WidgetKit
import SwiftUI

@main
struct HomeWidgetBundle: WidgetBundle {
    var body: some Widget {
        HomeWidget()
        HomeWidgetControl()
        HomeWidgetLiveActivity()
    }
}
