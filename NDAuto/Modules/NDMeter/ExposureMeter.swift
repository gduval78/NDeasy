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
    private var device: AVCaptureDevice?
    private var stabilizationTimer: Timer?

    private static let stabilizationOffsetThreshold: Float = 0.05
    private static let stabilizationTimeout: TimeInterval = 4.0

    func start() {
        state = .configuring
        session.beginConfiguration()
        session.sessionPreset = .photo

        guard let device = AVCaptureDevice.default(for: .video),
              let input = try? AVCaptureDeviceInput(device: device) else {
            state = .failed("Camera unavailable")
            session.commitConfiguration()
            return
        }

        self.device = device
        session.inputs.forEach { session.removeInput($0) }
        if session.canAddInput(input) {
            session.addInput(input)
        }
        session.commitConfiguration()

        do {
            try device.lockForConfiguration()
            if device.isExposureModeSupported(.continuousAutoExposure) {
                device.exposureMode = .continuousAutoExposure
            }
            device.unlockForConfiguration()
        } catch {
            state = .failed("Unable to configure exposure")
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
                return
            }

            let nextElapsed = elapsed + pollInterval
            if nextElapsed >= Self.stabilizationTimeout {
                self.readExposure(from: device)
                return
            }

            self.waitForStabilization(elapsed: nextElapsed)
        }
    }

    private func readExposure(from device: AVCaptureDevice) {
        let iso = device.iso
        let duration = device.exposureDuration
        let aperture = Double(device.lensAperture)

        let t = duration.seconds
        guard t > 0, iso > 0 else {
            state = .failed("Invalid exposure reading")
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
