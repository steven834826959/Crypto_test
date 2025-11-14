//
//  CryptoDetailView.swift
//  CDC_Interview
//
//  Created by Steven on 2025/11/13.
//

import SwiftUI

struct CryptoDetailView: View {
    let priceItem: CryptoPriceModel
    private let formatter: CryptoFormatter = CryptoFormatter.shared
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Text(priceItem.name)
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .padding(.top, 24)
                    .accessibilityAddTraits(.isHeader) // make this as header title

                VStack(spacing: 16) {
                    priceRow(
                        title: LocalizedString.Price.usd,
                        value: formatter.format(value: priceItem.usd)
                    )

                    if let eur = priceItem.eur {
                        priceRow(
                            title: LocalizedString.Price.eur,
                            value: formatter.format(value: eur)
                        )
                    }
                }
                .padding()
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 32)
        }
        .navigationTitle(priceItem.name)
        .navigationBarTitleDisplayMode(.inline)
    }
    
    // single row view
    private func priceRow(title: String, value: String) -> some View {
        HStack {
            Text(LocalizedString.Detail.priceLabel(title))
                .font(.headline)
            Spacer()
            Text(value)
                .font(.body)
                .foregroundColor(.primary)
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title) price: \(value)")
    }
}
