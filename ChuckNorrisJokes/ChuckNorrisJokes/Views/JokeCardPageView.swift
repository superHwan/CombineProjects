//
//  JokeCardPageView.swift
//  ChuckNorrisJokes
//
//  Created by Sanny on 2026/4/19.
//
import SwiftUI
import CoreData

struct JokeCardPageView: View {
    @EnvironmentObject var vm: CNJViewModel
    @Environment(\.managedObjectContext) var moc
    // 视图尺寸
    @State private var viewWidth: CGFloat = 400 // 视图宽度，需额外处理
    @State private var viewSize: CGSize = .init(width: 400, height: 700)
    
    // 手势相关
    @State private var cardOffset: CGSize = .zero // 卡片偏移量
    private var dragTranslationRatio: Double { // 偏移比例
        Double(cardOffset.width / viewWidth)
    }
    private var currentAngle: Angle { // 角度
        .degrees(Double(cardOffset.width / viewWidth) * 75)
    }
    private var drag: some Gesture { // 手势
        DragGesture()
            .onChanged { value in
                self.cardOffset = value.translation
                handleBackground()
            }
            .onEnded { value in
                updateDragEndState(dragTranslationRatio)
                handle()
            }
    }
    
    // 加载新卡片相关
    @State private var isLoading: Bool = false
    @State private var symbolOpacity: Double = 0.5
    
    var body: some View {
        ZStack {
            // 卡片视图
            JokeCardView(size: viewSize)
                .background(vm.background.shadow(radius: 10))
                .rotationEffect(currentAngle)
                .offset(cardOffset)
                .gesture(drag)
                .animation(.spring(response: 0.5, dampingFraction: 0.4, blendDuration: 2), value: cardOffset) // 拖拽动效
                .opacity(isLoading ? 0 : 1)
                .offset(y: isLoading ? -viewSize.height : 0) // 从上向下出现
                .animation(.spring(response: 0.5, dampingFraction: 0.4, blendDuration: 2), value: isLoading)
                
            
            // 加载视图
            Circle()
                .trim(from: 0.3, to: 1) // 半圆
                .stroke(Color(.systemGray4), lineWidth: 2) // 半圆弧
                .rotationEffect(isLoading ? Angle(degrees: 360) : .zero)
                .padding(.horizontal, 10)
                .animation(.linear(duration: 2).repeatForever(autoreverses: false), value: isLoading)
                .opacity(isLoading ? 1 : 0)
            
            // 用户选择状态
            Image(systemName: "hand.thumbsdown")
                .font(.system(size: 100))
                .foregroundStyle(.red)
                .opacity(vm.endState == .disliked ? symbolOpacity : 0)
            
            Image(systemName: "hand.thumbsup")
                .font(.system(size: 100))
                .foregroundStyle(.green)
                .opacity(vm.endState == .liked ? symbolOpacity : 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .ignoresSafeArea()
        .onGeometryChange(for: CGSize.self) { proxy in // 获得屏幕尺寸
            proxy.size
        } action: { size in
            self.viewSize = size
            self.viewWidth = size.width
        }
    }
    
    // 更新卡片背景色
    func handleBackground() {
        vm.updateCardBackground(dragTranslationRatio)
    }
    
    // 更新拖拽结束状态
    // 能保证onEnded 与 onChanged 最后一刻的值一致，故使用相同的值，否则需要在 onEnded 处重新计算
    func updateDragEndState(_ dragTranslationRatio: Double) {
        vm.updateEndState(dragTranslationRatio)
    }
    
    func handle() {
        let endState = vm.endState
        
        switch endState {
        case .undecided:
            self.cardOffset = .zero
            vm.resetBackground()
        default:
            if endState == .liked { // 保存
                JokeEntity.save(joke: vm.joke, context: moc) // 预览时注销
            }
            // 从上向下呈现卡片：第一步，卡片移出主屏幕
            let xOffset = (endState == .liked ? 2 : -2) * viewWidth
            cardOffset = CGSize(width: cardOffset.width + xOffset, height: cardOffset.height)
            // 从上向下呈现卡片：第二步，恢复默认偏移量，通过状态变量进行y偏移
            reset()
        }
    }
    
    // 通过延时来区分阶段
    func reset() {
        Task {
            // 阶段一：获取 Joke
            try? await Task.sleep(nanoseconds: 100_000_000)
            // 显示加载视图
            isLoading = true
            symbolOpacity = 0.5
            self.cardOffset = .zero
            // 获取
            vm.fetchJoke()
            vm.resetBackground()
            
            // 阶段二：已获取到 Joke
            try? await Task.sleep(nanoseconds: 1_000_000_000) // 测试为4s
            self.isLoading = false
            symbolOpacity = 0
            vm.endState = .undecided // 重置卡片状态
        }
    }
}

#Preview {
    JokeCardPageView()
        .environment(\.managedObjectContext, CoreDataStack.preview.persistentContainer.viewContext)
        .environmentObject(CNJViewModel())
}
