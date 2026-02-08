import SwiftUI
import SecretKit

extension View {

    func showingTradeConfirmation(isPresented: Binding<Bool>, _ secret: AnySecret, _ store: AnySecretStoreModifiable?, tradedSecret: @escaping (AnySecret?) -> ()) -> some View {
        modifier(TradeSecretConfirmationModifier(isPresented: isPresented, secret: secret, store: store, tradedSecret: tradedSecret))
    }

}

struct TradeSecretConfirmationModifier: ViewModifier {

    var isPresented: Binding<Bool>
    var secret: AnySecret
    var store: AnySecretStoreModifiable?
    var tradedSecret: (AnySecret?) -> ()
    @State var confirmedSecretName = ""
    @State private var errorText: String?

    func body(content: Content) -> some View {
        content
            .confirmationDialog(
                .tradeConfirmationTitle(secretName: secret.name),
                isPresented: isPresented,
                titleVisibility: .visible,
                actions: {
                    TextField(secret.name, text: $confirmedSecretName)
                    if let errorText {
                        Text(verbatim: errorText)
                            .errorStyle()
                    }
                    Button(.tradeConfirmationTradeButton, action: trade)
                        .disabled(confirmedSecretName != secret.name)
                    Button(.tradeConfirmationCancelButton, role: .cancel) {
                        tradedSecret(nil)
                    }
                },
                message: {
                    Text(.tradeConfirmationDescription(secretName: secret.name, confirmSecretName: secret.name))
                }
            )
            .dialogIcon(Image(systemName: "arrow.triangle.2.circlepath"))
            .onExitCommand {
                tradedSecret(nil)
            }
    }

    func trade() {
        Task {
            do {
                let newSecret = try await store!.trade(secret: secret, toAuthentication: .notRequired)
                tradedSecret(newSecret)
            } catch {
                errorText = error.localizedDescription
            }
        }
    }

}
