//
//  CardsShuffleView.swift
//  WithAnimations
//
//  Created by WithAnimations.app on 14/11/2026.
//

import SwiftUI

private struct ShuffleCard: Identifiable {
    let id = UUID()
    let color: Color
    var flipRotation: Double = 0
}

struct CardsShuffleView: View {
    @State private var cards: [ShuffleCard] = [
        ShuffleCard(color: Color(white: 0.9)),
        ShuffleCard(color: .blue),
        ShuffleCard(color: .red),
        ShuffleCard(color: Color.yellow)
    ]
    @State private var dragOffset: CGSize = .zero

    private let cardWidth: CGFloat = 320
    private let cardHeight: CGFloat = 220
    private let cornerRadius: CGFloat = 24
    private let scaleStep: CGFloat = 0.05
    private let depthSpacing: CGFloat = -16
    private let swipeThreshold: CGFloat = -60
    var body: some View {
        ZStack {
            ForEach(Array(cards.enumerated()), id: \.element.id) { index, card in
                let isTopCard = index == cards.count - 1
                let depthIndex = cards.count - 1 - index

                ShuffleCardFace(
                    color: card.color,
                    width: cardWidth,
                    height: cardHeight,
                    cornerRadius: cornerRadius
                )
                .scaleEffect(1 - CGFloat(depthIndex) * scaleStep)
                .offset(y: CGFloat(depthIndex) * depthSpacing)
                .offset(
                    x: isTopCard ? dragOffset.width : 0,
                    y: isTopCard ? dragOffset.height : 0
                )
                .rotation3DEffect(
                    .degrees(card.flipRotation),
                    axis: (x: 1, y: 0, z: 0),
                    perspective: 0.8
                )
                .zIndex(Double(index))
                .gesture(dragGesture(isTopCard: isTopCard))
            }
        }
    }

    private func dragGesture(isTopCard: Bool) -> some Gesture {
        DragGesture()
            .onChanged { value in
                guard isTopCard else { return }
                dragOffset = value.translation
            }
            .onEnded { value in
                guard isTopCard else { return }

                if value.translation.height < swipeThreshold {
                    shuffleFrontCardToBack()
                } else {
                    withAnimation(.spring(response: 0.8, dampingFraction: 0.7)) {
                        dragOffset = .zero
                    }
                }
            }
    }

    private func shuffleFrontCardToBack() {
        withAnimation(.spring(response: 0.7, dampingFraction: 0.75)) {
            let swipedCard = cards.removeLast()
            cards.insert(swipedCard, at: 0)
            dragOffset = .zero
        }
    }
}

private struct ShuffleCardFace: View {
    let color: Color
    let width: CGFloat
    let height: CGFloat
    let cornerRadius: CGFloat

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(color)
                .shadow(color: .black.opacity(0.4), radius: 10, x: 0, y: 5)

            HStack(spacing: 12) {
                Circle()
                    .fill(Color.black.opacity(0.15))
                    .frame(width: 36, height: 36)

                VStack(alignment: .leading, spacing: 8) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.black.opacity(0.15))
                        .frame(width: 100, height: 10)
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.black.opacity(0.15))
                        .frame(width: 60, height: 10)
                }
            }
            .padding(24)
        }
        .frame(width: width, height: height)
    }
}