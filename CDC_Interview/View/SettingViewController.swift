
import UIKit
import RxSwift
import RxCocoa
import SwiftUI

typealias SettingViewController = UIHostingController<SettingView>


struct SettingView: View {
    @StateObject var viewModel: SettingViewModel = .init()
    var body: some View {
        VStack {
            Toggle(LocalizedString.Settings.supportEUR, isOn: $viewModel.supportEUR)
                .padding()
                .accessibilityLabel(LocalizedString.Settings.supportEUR)
                .accessibilityHint("Tap to toggle EUR price display")
            Spacer()
        }
        .navigationTitle(LocalizedString.NavTitle.settings)
    }
}

#Preview {
    SettingView(viewModel: .init())
}
