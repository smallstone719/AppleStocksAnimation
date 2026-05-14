//
//  ContentView.swift
//  AppleStocksAnimation
//
//  Created by Nguyen Trong Thach on 13/5/26.
//

import SwiftUI
import Charts

struct ContentView: View {
    @State private var showSheet: Bool = true
    @State private var currentDetent: PresentationDetent = .height(150)
    var body: some View {
        NavigationStack {
            VStack {
                HeaderView()
                Spacer()
            }
            
        }
        .sheet(isPresented: $showSheet) {
            VStack(spacing: 6) {
                Spacer(minLength: 0)
            }
            .presentationDetents([.height(150), .fraction(0.4), .fraction(0.91)], selection: $currentDetent)
            .presentationBackgroundInteraction(.enabled)
            .interactiveDismissDisabled()
        }
    }
    @ViewBuilder
    func HeaderView() -> some View {
        let isHeaderDisabled: Bool = currentDetent == .fraction(0.91)
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Stocks")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text(Date.now, style: .date)
                    .font(.title3)
                    .fontWeight(.semibold)
                    .foregroundStyle(.gray)
            }
            
           Spacer(minLength: 0)
            HStack(spacing: 20) {
                Button {
                    
                } label: {
                    Image(systemName: "magnifyingglass")
                }
                Button {
                    
                } label: {
                    Image(systemName: "ellipsis")
                }
            }
            .foregroundStyle(Color.primary)
            .font(.title3)
            .padding(15)
            .background(.bar, in: .capsule)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .opacity(isHeaderDisabled ? 0 : 1)
        .padding(.horizontal, 15)
        .overlay {
            if isHeaderDisabled {
                StockAutoScrollView()
                    .transition(.opacity)
            }
        }
        .frame(height: 80)
        .animation(.spring(duration: 0.3, bounce: 0), value: isHeaderDisabled)
    }
    
    @ViewBuilder
    func StockAutoScrollView() -> some View {
        LoopingScrollView(itemWidth: 180, data: stocks) {
            stock,
            isRepeated in
            HStack(spacing: 15) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(stock.name)
                        .font(.callout)
                        .fontWeight(.semibold)
                    
                    Text(stock.price)
                        .font(.system(size: 17, weight: .bold))
                    
                    Text(stock.difference)
                        .font(.callout)
                        .fontWeight(.semibold)
                        .foregroundStyle(stock.differenceColor)
                }
                
                Chart {
                    ForEach(0..<stock.sampleGraphData.count, id: \.self) { index in
                        let point = stock.sampleGraphData[index]
                        let index = Double(index)
                        
                        LineMark(
                            x: .value("X", index),
                            y: .value("Y", point * 100)
                        )
                        .foregroundStyle(stock.differenceColor)
                        
                        AreaMark(
                            x: .value("X", index),
                            y: .value("Y", point * 100)
                        )
                        .foregroundStyle(stock.differenceColor.opacity(0.2))
                    }
                }
                .chartLegend(.hidden)
                .chartXAxis(.hidden)
                .chartYAxis(.hidden)
                .frame(height: 16)
                .padding(.horizontal, 10)
                
            }
        }
    }
    
    
}

#Preview {
    ContentView()
}
