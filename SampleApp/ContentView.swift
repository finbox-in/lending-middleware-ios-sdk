//
//  ContentView.swift
//  SampleApp
//
//  Created by Ashutosh Jena on 20/11/23.
//

import SwiftUI
import FinBoxLending
import UIKit
import WebKit
import Combine


struct ContentView: View {
    @State var isLendingScreenShown = false
    @StateObject private var viewModel = ContentViewModel()

    var body: some View {
        NavigationStack {
            VStack {
                NavigationLink(destination: startLendingView(), isActive: $isLendingScreenShown) {
                    lendingButton
                }
            }
            .padding()
        }
    }

    var lendingButton: some View {
        Button("Start Lending") {
            isLendingScreenShown = true
        }
        .buttonStyle(.borderedProminent)
    }

    func startLendingView() -> some View {
        let _ = FinBoxLending.Builder()
            .apiKey(key: SampleConfig.value("FinBoxApiKey"))
            .customerID(id: SampleConfig.value("FinBoxCustomerID"))
            .userToken(token: SampleConfig.value("FinBoxUserToken"))
            .environment(env: SampleConfig.value("FinBoxEnvironment"))
            .build()

        return LendingView { payload in
            debugPrint("AS>> Received Status Code", payload.code ?? "empty")
            isLendingScreenShown = false
        }.navigationBarHidden(true)
    }
}

/// Reads SampleApp credentials injected from SampleApp/Config/Secrets.xcconfig via Info.plist.
private enum SampleConfig {
    static func value(_ key: String) -> String {
        let value = Bundle.main.object(forInfoDictionaryKey: key) as? String ?? ""
        assert(!value.isEmpty, "\(key) is empty. Add it to SampleApp/Config/Secrets.xcconfig (keys listed in SampleApp.xcconfig).")
        return value
    }
}

#Preview {
    ContentView()
}
