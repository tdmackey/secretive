import SwiftUI
import SecretKit

struct SecretListItemView: View {
    
    @State var store: AnySecretStore
    var secret: AnySecret
    
    @State var isDeleting: Bool = false
    @State var isRenaming: Bool = false
    @State var isTrading: Bool = false

    var deletedSecret: (AnySecret) -> Void
    var renamedSecret: (AnySecret) -> Void
    var tradedSecret: (AnySecret?) -> Void
    
    var body: some View {
        NavigationLink(value: secret) {
            if secret.authenticationRequirement.required {
                HStack {
                    Text(secret.name)
                    Spacer()
                    Image(systemName: "lock")
                }
            } else {
                Text(secret.name)
            }
        }
        .sheet(isPresented: $isRenaming, onDismiss: {
            renamedSecret(secret)
        }, content: {
            if let modifiable = store as? AnySecretStoreModifiable {
                EditSecretView(store: modifiable, secret: secret)
            }
        })
        .showingDeleteConfirmation(isPresented: $isDeleting, secret, store as? AnySecretStoreModifiable) { deleted in
            if deleted {
                deletedSecret(secret)
            }
        }
        .showingTradeConfirmation(isPresented: $isTrading, secret, store as? AnySecretStoreModifiable) { newSecret in
            tradedSecret(newSecret)
        }
        .contextMenu {
            if store is AnySecretStoreModifiable {
                Button(action: { isRenaming = true }) {
                    Image(systemName: "pencil")
                    Text(.secretListEditButton)
                }
                if secret.authenticationRequirement.required {
                    Button(action: { isTrading = true }) {
                        Image(systemName: "arrow.triangle.2.circlepath")
                        Text(.secretListTradeToNotifyOnlyButton)
                    }
                }
                Button(action: { isDeleting = true }) {
                    Image(systemName: "trash")
                    Text(.secretListDeleteButton)
                }
            }
        }
    }
}
