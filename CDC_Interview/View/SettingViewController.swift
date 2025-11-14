
import UIKit
import RxSwift
import RxCocoa
import SwiftUI

typealias SettingViewController = UIHostingController<SettingView>


struct SettingView: View {
    @StateObject var viewModel: SettingViewModel = .init()
    var body: some View {
        VStack {
            Toggle("Support EUR", isOn: $viewModel.supportEUR)
                .padding()
            Spacer()
        }
        .navigationTitle("Settings")
    }
}

#Preview {
    SettingView(viewModel: .init())
}
