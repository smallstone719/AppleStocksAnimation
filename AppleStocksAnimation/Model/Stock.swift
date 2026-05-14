//
//  Stock.swift
//  AppleStocksAnimation
//
//  Created by Nguyen Trong Thach on 13/5/26.
//

import SwiftUI

struct Stock: Identifiable {
    var id: String = UUID().uuidString
    var name: String
    var price: String
    var difference: String
    var sampleGraphData: [Double]
    var differenceColor: Color {
        difference.hasPrefix("-") ? .red : .green
    }
}

let dummyGraphData: [Double] = [0.1, 0.4, 0.3, 0.8, 0.2, 0.5, 0.9, 0.1, 0.4, 0.3, 0.8, 0.2, 0.5, 0.9]

let stocks: [Stock] = [
    .init(name: "Apple", price: "$260.25", difference: "+0.88%", sampleGraphData: dummyGraphData.shuffled()),
    .init(name: "Google", price: "$332.73", difference: "+3.59%", sampleGraphData: dummyGraphData.shuffled()),
    .init(name: "Amazon", price: "$246.47", difference: "-0.37%", sampleGraphData: dummyGraphData.shuffled()),
    . init(name: "Meta", price: "$641.97", difference: "-11.095", sampleGraphData: dummyGraphData.shuffled())
]
