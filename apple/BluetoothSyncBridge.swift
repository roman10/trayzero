import CoreBluetooth
import Foundation
import Network

/// Bounded, full-duplex relay. CoreBluetooth streams and Network callbacks
/// are driven by the main run loop, with at most one pending chunk per side.
final class BluetoothSyncBridge: NSObject, StreamDelegate {
  private let channel: CBL2CAPChannel
  private var input: InputStream? { channel.inputStream }
  private var output: OutputStream? { channel.outputStream }
  private let upstream: NWConnection
  private let onClose: () -> Void
  private let chunkSize = 16_384
  private var sending = false
  private var receiving = false
  private var pending = Data()
  private var pendingOffset = 0
  private var ready = false
  private var closed = false
  private var lastActivity = DispatchTime.now()
  private var idleTimer: DispatchSourceTimer?

  init(channel: CBL2CAPChannel, connection: NWConnection, onClose: @escaping () -> Void) {
    self.channel = channel
    upstream = connection
    self.onClose = onClose
  }

  func start() {
    guard let input, let output else { close(); return }
    for stream in [input as Stream, output as Stream] {
      stream.delegate = self
      stream.schedule(in: .main, forMode: .common)
      stream.open()
    }
    upstream.stateUpdateHandler = { [weak self] state in
      guard let self, !self.closed else { return }
      switch state {
      case .ready:
        self.ready = true
        self.sendUpstream()
        self.receiveDownstream()
      case .failed, .cancelled:
        self.close()
      default:
        break
      }
    }
    upstream.start(queue: .main)
    let timer = DispatchSource.makeTimerSource(queue: .main)
    timer.schedule(deadline: .now() + .seconds(30), repeating: .seconds(10))
    timer.setEventHandler { [weak self] in
      guard let self, DispatchTime.now() >= self.lastActivity + .seconds(30) else { return }
      self.close()
    }
    idleTimer = timer
    timer.resume()
  }

  func stream(_ stream: Stream, handle event: Stream.Event) {
    if event.contains(.errorOccurred) || event.contains(.endEncountered) {
      close()
    } else if stream === input {
      sendUpstream()
    } else {
      flushDownstream()
    }
  }

  private func sendUpstream() {
    guard ready, !closed, !sending, let input, input.hasBytesAvailable else { return }
    var bytes = [UInt8](repeating: 0, count: chunkSize)
    let count = input.read(&bytes, maxLength: bytes.count)
    guard count > 0 else { close(); return }
    lastActivity = .now()
    sending = true
    upstream.send(content: Data(bytes.prefix(count)), completion: .contentProcessed { [weak self] error in
      guard let self else { return }
      self.sending = false
      if error != nil { self.close() } else { self.sendUpstream() }
    })
  }

  private func receiveDownstream() {
    guard ready, !closed, !receiving, pending.isEmpty else { return }
    receiving = true
    upstream.receive(minimumIncompleteLength: 1, maximumLength: chunkSize) { [weak self] data, _, ended, error in
      guard let self, !self.closed else { return }
      self.receiving = false
      if error != nil { self.close(); return }
      if let data, !data.isEmpty {
        self.pending = data
        self.pendingOffset = 0
        self.flushDownstream()
      } else if ended {
        self.close()
      } else {
        self.receiveDownstream()
      }
    }
  }

  private func flushDownstream() {
    guard let output else { close(); return }
    while !closed, !pending.isEmpty, output.hasSpaceAvailable {
      let offset = pendingOffset
      let count = pending.withUnsafeBytes { bytes in
        output.write(bytes.bindMemory(to: UInt8.self).baseAddress!.advanced(by: offset),
                     maxLength: bytes.count - offset)
      }
      if count < 0 { close(); return }
      if count == 0 { return }
      lastActivity = .now()
      pendingOffset += count
      if pendingOffset == pending.count { pending = Data(); pendingOffset = 0 }
    }
    receiveDownstream()
  }

  func close() {
    guard !closed else { return }
    closed = true
    idleTimer?.cancel()
    idleTimer = nil
    upstream.cancel()
    for stream in [input as Stream?, output as Stream?].compactMap({ $0 }) {
      stream.delegate = nil
      stream.remove(from: .main, forMode: .common)
      stream.close()
    }
    onClose()
  }
}
