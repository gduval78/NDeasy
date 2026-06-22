import AVFoundation
import Observation

@Observable
final class ExposureMeter: NSObject {
    enum State: Equatable {
        case idle
        case configuring
        case stabilizing
        case ready(SceneExposure)
        case failed(String)
    }

    struct SceneExposure: Equatable {
        var iso: Float
        var exposureDuration: CMTime
        var aperture: Double
        var sceneEV: Double
    }

    private(set) var state: State = .idle

    private let session = AVCaptureSession()
    private let videoOutput = AVCaptureVideoDataOutput()
    private let outputQueue = DispatchQueue(label: "NDeasy.ExposureMeter.output")
    private var device: AVCaptureDevice?
    private var stabilizationTimer: Timer?
    private var liveUpdateTimer: Timer?

    private static let stabilizationOffsetThreshold: Float = 0.05
    private static let stabilizationTimeout: TimeInterval = 4.0
    private static let liveUpdateInterval: TimeInterval = 0.3

    func start() {
        state = .configuring
        session.beginConfiguration()
        session.sessionPreset = .photo

        guard let device = AVCaptureDevice.default(for: .video),
              let input = try? AVCaptureDeviceInput(device: device) else {
            state = .failed(String(localized: "Camera unavailable"))
            session.commitConfiguration()
            return
        }

        self.device = device
        session.inputs.forEach { session.removeInput($0) }
        if session.canAddInput(input) {
            session.addInput(input)
        }

        // A live output is required for the ISP to actually stream frames and keep
        // metering/auto-exposure running — without one, iso/exposureDuration stay
        // frozen at their initial value regardless of real scene brightness.
        videoOutput.setSampleBufferDelegate(self, queue: outputQueue)
        session.outputs.forEach { session.removeOutput($0) }
        if session.canAddOutput(videoOutput) {
            session.addOutput(videoOutput)
        }

        session.commitConfiguration()

        do {
            try device.lockForConfiguration()
            if device.isExposureModeSupported(.continuousAutoExposure) {
                device.exposureMode = .continuousAutoExposure
            }
            device.unlockForConfiguration()
        } catch {
            state = .failed(String(localized: "Unable to configure exposure"))
            return
        }

        state = .stabilizing
        startSessionInBackground()
        waitForStabilization(elapsed: 0)
    }

    private func startSessionInBackground() {
        let session = self.session
        DispatchQueue.global(qos: .userInitiated).async {
            session.startRunning()
        }
    }

    func stop() {
        stabilizationTimer?.invalidate()
        liveUpdateTimer?.invalidate()
        if session.isRunning {
            session.stopRunning()
        }
        state = .idle
    }

    private func waitForStabilization(elapsed: TimeInterval) {
        let pollInterval: TimeInterval = 0.2
        stabilizationTimer = Timer.scheduledTimer(withTimeInterval: pollInterval, repeats: false) { [weak self] _ in
            guard let self, let device = self.device else { return }

            if abs(device.exposureTargetOffset) <= Self.stabilizationOffsetThreshold {
                self.readExposure(from: device)
                self.startLiveUpdates()
                return
            }

            let nextElapsed = elapsed + pollInterval
            if nextElapsed >= Self.stabilizationTimeout {
                self.readExposure(from: device)
                self.startLiveUpdates()
                return
            }

            self.waitForStabilization(elapsed: nextElapsed)
        }
    }

    /// Keeps reading the device's exposure on a timer so the result tracks the
    /// scene live as the user points the iPhone at different lighting conditions,
    /// rather than freezing on the first stabilized reading.
    private func startLiveUpdates() {
        liveUpdateTimer?.invalidate()
        liveUpdateTimer = Timer.scheduledTimer(withTimeInterval: Self.liveUpdateInterval, repeats: true) { [weak self] _ in
            guard let self, let device = self.device else { return }
            self.readExposure(from: device)
        }
    }

    private func readExposure(from device: AVCaptureDevice) {
        let iso = device.iso
        let duration = device.exposureDuration
        let aperture = Double(device.lensAperture)

        let t = duration.seconds
        guard t > 0, iso > 0 else {
            state = .failed(String(localized: "Invalid exposure reading"))
            return
        }

        let sceneEV = NDCalculator.sceneEV(aperture: aperture, exposureSeconds: t, iso: Double(iso))

        let exposure = SceneExposure(
            iso: iso,
            exposureDuration: duration,
            aperture: aperture,
            sceneEV: sceneEV
        )
        state = .ready(exposure)
    }
}

extension ExposureMeter: AVCaptureVideoDataOutputSampleBufferDelegate {
    // No frame processing needed — this output exists only to keep the capture
    // pipeline (and therefore continuous auto-exposure metering) actually running.
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {}
}
