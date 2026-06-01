import SwiftUI
import Lottie

struct ViewStateView: View {
    let state: ViewState
    let emptyAnimationName: String
    let emptyTitle: String
    let emptySubtitle: String
    let retryAction: (() -> Void)?

    init(
        state: ViewState,
        emptyAnimationName: String = "empty",
        emptyTitle: String = "Пусто",
        emptySubtitle: String = "Добавьте первую запись",
        retryAction: (() -> Void)? = nil
    ) {
        self.state = state
        self.emptyAnimationName = emptyAnimationName
        self.emptyTitle = emptyTitle
        self.emptySubtitle = emptySubtitle
        self.retryAction = retryAction
    }

    var body: some View {
        switch state {
        case .loading:
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .empty:
            VStack(spacing: 16) {
                LottieView(animation: .named(emptyAnimationName))
                    .playing(loopMode: .loop)
                    .frame(width: 200, height: 200)
                Text(emptyTitle)
                    .font(.headline)
                    .foregroundStyle(.secondary)
                Text(emptySubtitle)
                    .font(.subheadline)
                    .foregroundStyle(.tertiary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding()
        case .error(let message):
            VStack(spacing: 16) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 48))
                    .foregroundStyle(.orange)
                Text("Ошибка")
                    .font(.headline)
                Text(message)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                if let retry = retryAction {
                    Button("Повторить", action: retry)
                        .buttonStyle(.borderedProminent)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding()
        case .content:
            EmptyView()
        }
    }
}
