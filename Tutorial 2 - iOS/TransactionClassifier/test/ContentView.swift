//
//  ContentView.swift
//  test
//
//  Created by Dhilip on 26/07/25.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack {
            Image(systemName: "globe")
                .imageScale(.large)
                .foregroundStyle(.tint)
            Text("Hello, world!")
        }
        .padding()
        .onAppear() {
            _ = runClassifier()
        }
    }

    func runClassifier() -> String? {
        guard let classifier = try? TextClassifier(modelPath: "new_transaction_classifier") else {
            return nil
        }
        guard let result = try? classifier.classify(text: "night bar - chf 25.00") else {
            return nil
        }
        print(result)
        return result
    }
}

#Preview {
    ContentView()
}
