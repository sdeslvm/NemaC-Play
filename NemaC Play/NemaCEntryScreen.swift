import Foundation
import SwiftUI

struct NemaCEntryScreen: View {
    @StateObject private var loader: NemaCWebLoader

    init(loader: NemaCWebLoader) {
        _loader = StateObject(wrappedValue: loader)
    }

    var body: some View {
        ZStack {
            NemaCWebViewBox(loader: loader)
                .opacity(loader.state == .finished ? 1 : 0.5)
            switch loader.state {
            case .progressing(let percent):
                NemaCProgressIndicator(value: percent)
            case .failure(let err):
                NemaCErrorIndicator(err: err)  // err теперь String
            case .noConnection:
                NemaCOfflineIndicator()
            default:
                EmptyView()
            }
        }
    }
}

private struct NemaCProgressIndicator: View {
    let value: Double
    var body: some View {
        GeometryReader { geo in
            NemaCLoadingOverlay(progress: value)
                .frame(width: geo.size.width, height: geo.size.height)
                .background(Color.black)
        }
    }
}

private struct NemaCErrorIndicator: View {
    let err: String  // было Error, стало String
    var body: some View {
        Text("Ошибка: \(err)").foregroundColor(.red)
    }
}

private struct NemaCOfflineIndicator: View {
    var body: some View {
        Text("Нет соединения").foregroundColor(.gray)
    }
}
