//
//  crescendowigetBundle.swift
//  crescendowiget
//
//  Created by Farwah Mehmood on 1/21/26.
//

import WidgetKit
import SwiftUI

@main
struct crescendowigetBundle: WidgetBundle {
    var body: some Widget {
        crescendowiget()

        if #available(iOSApplicationExtension 18.0, *) {
            crescendowigetControl()
        }
    }
}

