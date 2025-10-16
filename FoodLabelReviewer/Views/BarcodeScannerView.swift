//
//  BarcodeScannerView.swift
//  FoodLabelReviewer
//
//  Created by Adi Jadhav on 10/15/25.
//

import SwiftUI
import AVFoundation

struct BarcodeScannerView: UIViewControllerRepresentable {
    @Binding var scannedCode: String
    @Binding var isScanning: Bool
    let onCodeScanned: (String) -> Void
    
    func makeUIViewController(context: Context) -> ScannerViewController {
        let scanner = ScannerViewController()
        scanner.delegate = context.coordinator
        return scanner
    }
    
    func updateUIViewController(_ uiViewController: ScannerViewController, context: Context) {
        if isScanning {
            uiViewController.startScanning()
        } else {
            uiViewController.stopScanning()
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, ScannerDelegate {
        let parent: BarcodeScannerView
        
        init(_ parent: BarcodeScannerView) {
            self.parent = parent
        }
        
        func didScanCode(_ code: String) {
            parent.scannedCode = code
            parent.onCodeScanned(code)
        }
    }
}

protocol ScannerDelegate: AnyObject {
    func didScanCode(_ code: String)
}

class ScannerViewController: UIViewController {
    weak var delegate: ScannerDelegate?
    private var captureSession: AVCaptureSession!
    private var previewLayer: AVCaptureVideoPreviewLayer!
    private var isScanning = false
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupCamera()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if isScanning {
            startScanning()
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        stopScanning()
    }
    
    func startScanning() {
        isScanning = true
        if captureSession?.isRunning == false {
            DispatchQueue.global(qos: .background).async {
                self.captureSession?.startRunning()
            }
        }
    }
    
    func stopScanning() {
        isScanning = false
        if captureSession?.isRunning == true {
            DispatchQueue.global(qos: .background).async {
                self.captureSession?.stopRunning()
            }
        }
    }
    
    private func setupCamera() {
        captureSession = AVCaptureSession()
        
        guard let videoCaptureDevice = AVCaptureDevice.default(for: .video) else { return }
        let videoInput: AVCaptureDeviceInput
        
        do {
            videoInput = try AVCaptureDeviceInput(device: videoCaptureDevice)
        } catch {
            return
        }
        
        if captureSession.canAddInput(videoInput) {
            captureSession.addInput(videoInput)
        } else {
            return
        }
        
        let metadataOutput = AVCaptureMetadataOutput()
        
        if captureSession.canAddOutput(metadataOutput) {
            captureSession.addOutput(metadataOutput)
            
            metadataOutput.setMetadataObjectsDelegate(self, queue: DispatchQueue.main)
            metadataOutput.metadataObjectTypes = [.ean8, .ean13, .pdf417, .qr, .code128, .code39, .code93, .code39Mod43, .dataMatrix, .upce, .aztec, .interleaved2of5, .itf14]
        } else {
            return
        }
        
        previewLayer = AVCaptureVideoPreviewLayer(session: captureSession)
        previewLayer.frame = view.layer.bounds
        previewLayer.videoGravity = .resizeAspectFill
        view.layer.addSublayer(previewLayer)
        
        // Add scanning overlay
        addScanningOverlay()
    }
    
    private func addScanningOverlay() {
        let overlayView = UIView()
        overlayView.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        overlayView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(overlayView)
        
        NSLayoutConstraint.activate([
            overlayView.topAnchor.constraint(equalTo: view.topAnchor),
            overlayView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            overlayView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            overlayView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        
        // Create scanning frame
        let scanningFrame = UIView()
        scanningFrame.backgroundColor = UIColor.clear
        scanningFrame.layer.borderColor = UIColor.white.cgColor
        scanningFrame.layer.borderWidth = 2
        scanningFrame.layer.cornerRadius = 10
        scanningFrame.translatesAutoresizingMaskIntoConstraints = false
        overlayView.addSubview(scanningFrame)
        
        NSLayoutConstraint.activate([
            scanningFrame.centerXAnchor.constraint(equalTo: overlayView.centerXAnchor),
            scanningFrame.centerYAnchor.constraint(equalTo: overlayView.centerYAnchor),
            scanningFrame.widthAnchor.constraint(equalToConstant: 250),
            scanningFrame.heightAnchor.constraint(equalToConstant: 150)
        ])
        
        // Add corner indicators
        addCornerIndicators(to: scanningFrame)
        
        // Add instruction label
        let instructionLabel = UILabel()
        instructionLabel.text = "Position barcode within the frame"
        instructionLabel.textColor = .white
        instructionLabel.textAlignment = .center
        instructionLabel.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        instructionLabel.translatesAutoresizingMaskIntoConstraints = false
        overlayView.addSubview(instructionLabel)
        
        NSLayoutConstraint.activate([
            instructionLabel.topAnchor.constraint(equalTo: scanningFrame.bottomAnchor, constant: 20),
            instructionLabel.leadingAnchor.constraint(equalTo: overlayView.leadingAnchor, constant: 20),
            instructionLabel.trailingAnchor.constraint(equalTo: overlayView.trailingAnchor, constant: -20)
        ])
    }
    
    private func addCornerIndicators(to frame: UIView) {
        let cornerLength: CGFloat = 20
        let cornerWidth: CGFloat = 3
        
        // Top-left corner
        let topLeft = createCornerIndicator(length: cornerLength, width: cornerWidth)
        frame.addSubview(topLeft)
        NSLayoutConstraint.activate([
            topLeft.topAnchor.constraint(equalTo: frame.topAnchor),
            topLeft.leadingAnchor.constraint(equalTo: frame.leadingAnchor)
        ])
        
        // Top-right corner
        let topRight = createCornerIndicator(length: cornerLength, width: cornerWidth)
        topRight.transform = CGAffineTransform(rotationAngle: .pi / 2)
        frame.addSubview(topRight)
        NSLayoutConstraint.activate([
            topRight.topAnchor.constraint(equalTo: frame.topAnchor),
            topRight.trailingAnchor.constraint(equalTo: frame.trailingAnchor)
        ])
        
        // Bottom-left corner
        let bottomLeft = createCornerIndicator(length: cornerLength, width: cornerWidth)
        bottomLeft.transform = CGAffineTransform(rotationAngle: -.pi / 2)
        frame.addSubview(bottomLeft)
        NSLayoutConstraint.activate([
            bottomLeft.bottomAnchor.constraint(equalTo: frame.bottomAnchor),
            bottomLeft.leadingAnchor.constraint(equalTo: frame.leadingAnchor)
        ])
        
        // Bottom-right corner
        let bottomRight = createCornerIndicator(length: cornerLength, width: cornerWidth)
        bottomRight.transform = CGAffineTransform(rotationAngle: .pi)
        frame.addSubview(bottomRight)
        NSLayoutConstraint.activate([
            bottomRight.bottomAnchor.constraint(equalTo: frame.bottomAnchor),
            bottomRight.trailingAnchor.constraint(equalTo: frame.trailingAnchor)
        ])
    }
    
    private func createCornerIndicator(length: CGFloat, width: CGFloat) -> UIView {
        let view = UIView()
        view.backgroundColor = .white
        view.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            view.widthAnchor.constraint(equalToConstant: length),
            view.heightAnchor.constraint(equalToConstant: width)
        ])
        
        return view
    }
}

extension ScannerViewController: AVCaptureMetadataOutputObjectsDelegate {
    func metadataOutput(_ output: AVCaptureMetadataOutput, didOutput metadataObjects: [AVMetadataObject], from connection: AVCaptureConnection) {
        if let metadataObject = metadataObjects.first {
            guard let readableObject = metadataObject as? AVMetadataMachineReadableCodeObject else { return }
            guard let stringValue = readableObject.stringValue else { return }
            
            AudioServicesPlaySystemSound(SystemSoundID(kSystemSoundID_Vibrate))
            delegate?.didScanCode(stringValue)
        }
    }
}
