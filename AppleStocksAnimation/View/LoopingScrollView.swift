//
//  LoopingScrollView.swift
//  AppleStocksAnimation
//
//  Created by Nguyen Trong Thach on 13/5/26.
//

import SwiftUI
internal import Combine

/// View cuộn vô tận (looping) theo chiều ngang
/// Data: kiểu collection có thể truy cập ngẫu nhiên (mảng, v.v.)
/// Content: kiểu View để hiển thị mỗi item
struct LoopingScrollView<Data: RandomAccessCollection, Content: View>: View
    where Data.Element: Identifiable {
    
    // MARK: - Tham số đầu vào
    var spacing: CGFloat = 10          // Khoảng cách giữa các item
    var scrollingSpeed: CGFloat = 0.7 // Min = 0 | Max = 1
    var itemWidth: CGFloat             // Chiều rộng mỗi item
    var data: Data                     // Dữ liệu nguồn
    
    /// Closure tạo View cho từng item
    /// - item: phần tử dữ liệu cần hiển thị
    /// - isRepeated: item này có phải bản lặp không (hiện chưa dùng)
    @ViewBuilder var content: (_ item: Data.Element, _ isRepeated: Bool) -> Content
    
    // MARK: - State nội bộ
    @State private var scrollPosition: ScrollPosition = .init()  // Vị trí scroll hiện tại
    @State private var containerWidth: CGFloat = 0               // Chiều rộng khung chứa (màn hình)
    @State private var currentOffset: CGFloat = 0               // Offset scroll hiện tại
    @State private var repeatingCount: Int = 0                   // Số item cần lặp thêm để lấp đầy màn hình

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: spacing) {
                
                // MARK: Khối 1 - Các item gốc
                HStack(spacing: spacing) {
                    ForEach(data) { item in
                        content(item, false)
                            .frame(width: itemWidth)
                    }
                }
                
                // MARK: Khối 2 - Các item lặp lại
                // Nối tiếp sau item gốc để tạo ảo giác cuộn vô tận
                HStack(spacing: spacing) {
                    ForEach(0...repeatingCount, id: \.self) { index in
                        // Tính index thực trong data gốc bằng phép chia lấy dư
                        let actualIndex = index % data.count
                        // Chuyển sang Index kiểu của collection
                        let itemIndex = data.index(data.startIndex, offsetBy: actualIndex)
                        content(data[itemIndex], false)
                            .frame(width: itemWidth)
                    }
                }
            }
        }
        .scrollPosition($scrollPosition)
        .scrollIndicators(.hidden)
        // MARK: - Tính số item cần lặp khi kích thước container thay đổi
        .onScrollGeometryChange(for: CGFloat.self) {
            $0.containerSize.width  // Theo dõi chiều rộng khung chứa
        } action: { oldValue, newValue in
            let containerWidth = newValue
            let safeValue: Int = 1  // Thêm 1 item dự phòng để tránh khoảng trắng
            
            // Tính số item vừa đủ lấp đầy màn hình
            let neededCount = (containerWidth / (itemWidth + spacing)).rounded()
            self.repeatingCount = Int(neededCount) + safeValue
            self.containerWidth = containerWidth
        }
        
        // MARK: - Xử lý reset vị trí scroll để tạo vòng lặp vô tận
        .onScrollGeometryChange(for: CGFloat.self) {
            // Theo dõi offset thực tế (bao gồm cả contentInsets)
            $0.contentOffset.x + $0.contentInsets.leading
        } action: { oldValue, newValue in
            currentOffset = newValue
            guard repeatingCount > 0 else { return }
            
            // Tính tổng chiều rộng của một vòng data gốc (bao gồm spacing)
            let contentWidth  = CGFloat(data.count) * itemWidth
            let contentSpacing = CGFloat(data.count) * spacing
            let totalContentWidth = contentWidth + contentSpacing
            
            // Khi scroll vượt qua hết item gốc → tính lượng cần nhảy ngược lại
            // resetOffset < 0 nghĩa là đã cuộn sang vùng item lặp
            let resetOffset = min(totalContentWidth - newValue, 0)
            
            if resetOffset < 0 || newValue < 0 {
                // Nhảy ngược về vị trí tương ứng trong item gốc
                // giữ nguyên velocity để animation không bị giật
                var transaction = Transaction()
                transaction.scrollPositionUpdatePreservesVelocity = true
                withTransaction(transaction) {
                    if newValue < 0 {
                        /// Scroll vô tận bên trái
                        scrollPosition.scrollTo(x: totalContentWidth)
                    } else {
                        /// Scroll vô tận bên phải
                        scrollPosition.scrollTo(x: resetOffset)
                    }
                }
            }
        }
        .onReceive(Timer.publish(every: 0.01, on: .main, in: .default).autoconnect()) { _ in
            scrollPosition.scrollTo(x: currentOffset + scrollingSpeed)
        }
    }
}

#Preview {
    ContentView()
}
