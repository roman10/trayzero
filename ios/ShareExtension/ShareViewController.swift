import UIKit
import Social
import UniformTypeIdentifiers

/// Saves text and links in the App Group for Trayzero to import on next open.
class ShareViewController: SLComposeServiceViewController {
    private var posting = false

    override func isContentValid() -> Bool { return !posting }

    override func didSelectPost() {
        guard !posting else { return }
        posting = true
        let attachments = (extensionContext?.inputItems as? [NSExtensionItem] ?? [])
            .flatMap { $0.attachments ?? [] }
        let group = DispatchGroup()
        // Providers finish in arbitrary order and on arbitrary threads. Keep
        // their source order and mutate the result array only on the main queue.
        var collected = Array<String?>(repeating: nil, count: attachments.count)
        let typed = contentText ?? ""
        var loadError: Error?

        for (index, attachment) in attachments.enumerated() {
            if attachment.hasItemConformingToTypeIdentifier(UTType.url.identifier) {
                group.enter()
                attachment.loadItem(forTypeIdentifier: UTType.url.identifier, options: nil) { value, error in
                    DispatchQueue.main.async {
                        collected[index] = (value as? URL)?.absoluteString
                        if collected[index] == nil { loadError = error ?? CocoaError(.fileReadUnknown) }
                        group.leave()
                    }
                }
            } else if attachment.hasItemConformingToTypeIdentifier(UTType.plainText.identifier) {
                group.enter()
                attachment.loadItem(forTypeIdentifier: UTType.plainText.identifier, options: nil) { value, error in
                    DispatchQueue.main.async {
                        collected[index] = value as? String
                        if collected[index] == nil { loadError = error ?? CocoaError(.fileReadUnknown) }
                        group.leave()
                    }
                }
            }
        }

        group.notify(queue: .main) { [weak self] in
            guard let self = self else { return }
            if let error = loadError {
                self.extensionContext?.cancelRequest(withError: error)
                return
            }
            let text = ([typed] + collected.compactMap { $0 })
                .filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
                .joined(separator: "\n\n")
            guard TrayzeroShared.enqueueSharedText(text) else {
                self.extensionContext?.cancelRequest(withError: CocoaError(.fileWriteUnknown))
                return
            }
            self.extensionContext?.completeRequest(returningItems: nil, completionHandler: nil)
        }
    }

    override func configurationItems() -> [Any]! { return [] }
}
